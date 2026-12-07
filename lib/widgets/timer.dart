// A countdown timer and buttons for a session.
//
// Time-stamp: <Thursday 2026-03-12 13:26:16 +1100 Graham Williams>
//
/// Copyright (C) 2024-2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0
//
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program.  If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams

library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:circular_countdown_timer/circular_countdown_timer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solidpod/solidpod.dart';
import 'package:solidui/solidui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:innerpod/constants/audio.dart';
import 'package:innerpod/constants/colours.dart';
import 'package:innerpod/constants/spacing.dart';
import 'package:innerpod/utils/ding_dong.dart';
import 'package:innerpod/utils/local_session_store.dart';
import 'package:innerpod/utils/log_message.dart';
import 'package:innerpod/utils/pod_session.dart';
import 'package:innerpod/utils/session_logic.dart';
import 'package:innerpod/widgets/app_button.dart';
import 'package:innerpod/widgets/app_circular_countdown_timer.dart';
import 'package:innerpod/widgets/premium_text_field.dart';

// timer_session.dart is a part file — it shares this library's imports.
part 'timer_session.dart';

/// Default session length (20 minutes, matching the worldwide default).

const defaultSessionSeconds = 20 * 60;

/// A countdown timer widget with buttons for the home page.

class Timer extends StatefulWidget {
  /// Optional callback invoked after a session is successfully saved to
  /// the Pod. Use this to trigger a History refresh in the parent.
  const Timer({super.key, this.onSessionSaved});

  final VoidCallback? onSessionSaved;

  @override
  TimerState createState() => TimerState();
}

/// The timer state. Session/audio/sleep logic lives in timer_session.dart
/// via an extension on TimerState.

class TimerState extends State<Timer> {
  ////////////////////////////////////////////////////////////////////////
  // STATE
  ////////////////////////////////////////////////////////////////////////

  var _isGuided = false;
  var _isPaused = false;
  var _duration = defaultSessionSeconds;
  DateTime? _startTime;
  String _sessionType = 'none';

  ////////////////////////////////////////////////////////////////////////
  // CONSTANTS
  ////////////////////////////////////////////////////////////////////////

  final _controller = CountDownController();

  // GlobalKey ensures CircularCountDownTimer's state survives layout
  // switches (portrait ↔ landscape) in OrientationBuilder.
  final _countdownKey = GlobalKey();

  final _player = AudioPlayer();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  ////////////////////////////////////////////////////////////////////////
  // LIFECYCLE
  ////////////////////////////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _player.dispose();
    super.dispose();
  }

  ////////////////////////////////////////////////////////////////////////
  // SETTINGS
  ////////////////////////////////////////////////////////////////////////

  /// Loads saved settings and restores any active session from this process.
  /// Must live in [TimerState] (not the extension) because it calls [setState].

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    final duration = prefs.getInt('timer_duration') ?? defaultSessionSeconds;
    final isGuided = prefs.getBool('is_guided') ?? false;

    if (_SessionSnapshot.isActive) {
      final startTime = _SessionSnapshot.startTime!;
      final elapsed = DateTime.now().difference(startTime).inSeconds;
      final remaining = _SessionSnapshot.duration - elapsed;

      if (remaining > 0) {
        setState(() {
          _duration = _SessionSnapshot.duration;
          _isGuided = _SessionSnapshot.isGuided;
          _sessionType = _SessionSnapshot.sessionType;
          _startTime = startTime;
          _isPaused = false;
        });
        _stopSleep();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _controller.restart(duration: remaining);
            }
          });
        });
        return;
      } else {
        _SessionSnapshot.clear();
      }
    }

    setState(() {
      _duration = duration;
      _isGuided = isGuided;
    });
  }

  ////////////////////////////////////////////////////////////////////////
  // BUILD
  ////////////////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ////////////////////////////////////
    // APP BUTTONS
    ////////////////////////////////////

    final startButton = AppButton(
      title: 'Start',
      tooltip: '''

**Start**

Tap here to begin a session of silence for ${(_duration / 60).round()}
minutes, beginning and ending with three chimes. The progress circle
indicates an active session.

'''
          .trim(),
      onPressed: () {
        logMessage('Start Session');
        if (mounted) {
          _reset(stopPlayer: true);
          dingDong(_player);
          _controller.restart(duration: _duration);
          _stopSleep();
          setState(() {
            _sessionType = 'bell';
            _startTime = DateTime.now();
          });
          _saveSessionPrefs();
        }
      },
      fontWeight: FontWeight.bold,
      backgroundColor: startBackgroundColor,
      textColor:
          _sessionType == 'bell' ? Theme.of(context).colorScheme.primary : null,
    );

    final pauseResumeButton = AppButton(
      title: _isPaused ? 'Resume' : 'Pause',
      tooltip: _isPaused
          ? '''

**Resume**

Tap here to Resume the timer and the audio from where they were paused.

'''
              .trim()
          : '''

**Pause**

Tap here to Pause the timer and the audio. They can be resumed with a press
of the Resume button.

'''
              .trim(),
      onPressed: () {
        setState(() {
          if (_isPaused) {
            _controller.resume();
            _player.resume();
            _stopSleep();
            _isPaused = false;
          } else {
            _controller.pause();
            _player.pause();
            _allowSleep();
            _isPaused = true;
          }
        });
      },
      // 20261003 gjw White in light mode, so Pause stays distinct on the sand
      // of the buttons panel, where its light grey all but disappeared. Dark
      // mode keeps the grey, which AppButton darkens to stand out there.

      backgroundColor: isDark ? pauseBackgroundColor : appBackgroundColor,
    );

    final introButton = AppButton(
      title: 'Intro',
      tooltip: '''

**Intro**

Tap here to play a short introduction for a session.  After the introduction a
${(_duration / 60).round()} minute session of silence will begin and end with
three dings. The progress circle indicates an active session.

'''
          .trim(),
      onPressed: () {
        setState(() => _sessionType = 'intro');
        _intro();
      },
      fontWeight: FontWeight.bold,
      backgroundColor: introBackgroundColor,
      textColor: _sessionType == 'intro'
          ? Theme.of(context).colorScheme.primary
          : null,
    );

    final guidedButton = AppButton(
      title: 'Guided',
      tooltip: '''

**Guided**

Tap here to play a ${10 + (_duration / 60).round()} minute guided session.
The session begins with instructions for meditation from John Main.
Introductory music is followed by three chimes and a ${(_duration / 60).round()}
minute silent session which is then finished with another three chimes. The
progress circle indicates an active session.  The
audio may take a little time to download for the Web version.

'''
          .trim(),
      onPressed: () {
        setState(() => _sessionType = 'guided');
        _guided();
      },
      fontWeight: FontWeight.bold,
      backgroundColor: guidedBackgroundColor,
      textColor: _sessionType == 'guided'
          ? Theme.of(context).colorScheme.primary
          : null,
    );

    ////////////////////////////////////
    // DURATION SLIDER
    ////////////////////////////////////

    final Widget durationSlider = Column(
      spacing: 8.0,
      children: [
        Slider(
          value: (_duration / 60).toDouble(),
          min: 1,
          max: 30,
          divisions: 29,
          label: (_duration / 60).toInt().toString(),
          onChanged: (double value) {
            setState(() {
              _duration = (value * 60).toInt();
              _controller.restart(duration: (_duration / 60).toInt());
              _controller.pause();
              _player.stop();
              _allowSleep();
            });
            _saveSettings();
          },
        ),
      ],
    );

    Widget timerDisplay([double size = 250]) => AppCircularCountDownTimer(
          size: size,
          duration: _duration,
          controller: _controller,
          onComplete: () async {
            await _complete();
            if (mounted) setState(_reset);
          },
          timerKey: _countdownKey,
        );

    // 20261003 gjw The buttons panel takes the theme's sand in both modes. It
    // was white in light mode, against a near-white page, so it barely stood
    // out and the session area looked washed out. Dark mode already used the
    // theme colour and looked right.

    // 20261004 gjw The slider and text fields stretch to whatever width the
    // panel is given, so in a very wide window the panel filled half the
    // screen. Cap it a little wider than the two rows of buttons at their
    // natural width; it stays centred in its half of the window.

    final buttonsMatrix = Container(
      constraints: const BoxConstraints(maxWidth: 440),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: isDark
              ? cs.outlineVariant.withValues(alpha: 0.3)
              : cs.surfaceContainerHighest,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Select duration (1-30 minutes)',
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
            ),
          ),
          durationSlider,
          // 20260913 gjw Flexible so a pair of buttons narrows to fit a panel
          // too small for their natural 170 width — in landscape the panel is
          // only half the window — rather than overflowing it. With space to
          // spare each button still takes its full width.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: introButton),
              const SizedBox(width: widthSpacer),
              Flexible(child: startButton),
            ],
          ),
          const SizedBox(height: heightSpacer),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: guidedButton),
              const SizedBox(width: widthSpacer),
              Flexible(child: pauseResumeButton),
            ],
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                PremiumTextField(
                  controller: _titleController,
                  labelText: 'Title',
                  hintText: 'Enter session title (optional)',
                  icon: Icons.label_outline,
                ),
                const SizedBox(height: 12),
                PremiumTextField(
                  controller: _descriptionController,
                  labelText: 'Description',
                  hintText: 'Enter session description (optional)',
                  icon: Icons.notes,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return OrientationBuilder(
      builder: (context, orientation) {
        if (orientation == Orientation.portrait) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 2 * heightSpacer),
                  timerDisplay(),
                  const SizedBox(height: 2 * heightSpacer),

                  // 20261004 gjw Center fills the width, so the column spans
                  // the window rather than shrinking to the capped panel and
                  // sitting at the left, and the panel and timer centre in it.

                  Center(child: buttonsMatrix),
                ],
              ),
            ),
          );
        } else {
          // 20260913 gjw The row is given the viewport height as a minimum so
          // that CrossAxisAlignment.center centres the timer and the buttons
          // top-to-bottom in the window, rather than against each other at the
          // top of an unbounded scroll view. It still scrolls once the buttons
          // need more height than the window has.

          // 20261017 gjw Only the buttons scroll. On a phone in landscape the
          // buttons are taller than the window, so a timer centred against
          // them sat below the fold and its time was cut off. The timer now
          // stays put, centred in the window, shrunk to fit its height.

          return LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Center(
                      child: timerDisplay(
                        (constraints.maxHeight - 40).clamp(120, 250),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2 * widthSpacer),
                  Expanded(
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: buttonsMatrix),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}
