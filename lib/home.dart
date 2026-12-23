// A privacy-first meditation timer.
//
// Time-stamp: <Friday 2026-10-09 10:16:48 +1100 Graham Williams>
//
// Copyright (C) 2024-2025, Togaware Pty Ltd
//
// Licensed under the GNU General Public License, Version 3 (the "License");
//
// License: https://opensource.org/license/gpl-3-0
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

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solidpod/solidpod.dart' show getWebId;
import 'package:solidui/solidui.dart';

import 'package:innerpod/constants/app.dart';
import 'package:innerpod/utils/pod_login_record.dart';
import 'package:innerpod/utils/pod_session.dart';
import 'package:innerpod/widgets/bell_dialog.dart';
import 'package:innerpod/widgets/history.dart';
import 'package:innerpod/widgets/instructions.dart';
import 'package:innerpod/widgets/timer.dart';

/// The primary widget for the app.

class InnerPod extends StatelessWidget {
  /// The theme notifier for toggling dark/light mode.

  /// The primary app widget.

  const InnerPod({super.key, this.skipLogin = true});

  /// Whether to go straight into the app at start-up, rather than show the
  /// login page. A saved session that can be restored goes straight in
  /// either way.
  ///
  /// 20261223 gjw True only on a device that has never been logged in to a
  /// Pod from InnerPod. Once one has, a session that cannot be restored
  /// stops at the login page, whose close button goes on to the timer
  /// without the Pod. See PodLoginRecord.

  final bool skipLogin;

  @override
  Widget build(BuildContext context) {
    return SolidLogin(
      title: 'Silence and Stillness',
      skipLogin: skipLogin,
      image: const AssetImage('assets/images/app_image.jpg'),
      logo: const AssetImage('assets/images/app_icon.png'),

      // 20261223 gjw solidui 2.2.0 no longer draws CONTINUE, so its style
      // is gone. The login page's close button goes into the app without a
      // Pod instead, as podOptional defaults to true.

      infoButtonStyle: const InfoButtonStyle(
        tooltip: '''

**Support**

Browse to the InnerPod home page for help and information about the app.

''',
      ),
      // loginButtonStyle: LoginButtonStyle(visible: true),
      // registerButtonStyle: RegisterButtonStyle(visible: false),
      // infoButtonStyle: InfoButtonStyle(visible: true),
      link: 'https://github.com/gjwgit/innerpod/blob/dev/README.md',
      clientId: 'https://gjwgit.github.io/innerpod/client-profile.jsonld',
      // On web the redirect must be same-origin as where the app is served,
      // otherwise redirect.html's BroadcastChannel cannot hand the auth
      // response back and login hangs on the spinner. solidpod's
      // pickRedirectUri simply takes the first https:// entry (it does not
      // match on origin), so we derive the web entry from Uri.base.origin:
      // the deployed https host in production, and http://localhost:4400
      // under `flutter run -d chrome --web-port=4400`.
      redirectUris: kIsWeb
          ? ['${Uri.base.origin}/redirect.html']
          : const [
              'com.togaware.innerpod://redirect',
              'http://localhost:4400/redirect.html',
            ],
      child: const Home(),
    );
  }
}

/// A widget for the actuall app's main home page.

class Home extends StatefulWidget {
  /// The theme notifier for toggling dark/light mode.

  /// Constructor for the home screen.

  const Home({super.key});

  @override
  HomeState createState() => HomeState();
}

///

class HomeState extends State<Home> {
  String? _webId;

  // Persistent key ensures TimerState survives orientation changes and
  // SolidScaffold rebuilds — Flutter reuses the existing element rather
  // than creating a new one.
  final _timerKey = GlobalKey();

  // Incremented after each successful session save so the History widget
  // knows to reload without needing a full app restart.
  final _sessionVersion = ValueNotifier<int>(0);

  // Tracks which page is selected — drives the IndexedStack in bodyOverride
  // so all pages stay permanently mounted (preserving TimerState).
  int _selectedIndex = 0;

  final String _changelogUrl =
      'https://github.com/gjwgit/innerpod/blob/dev/CHANGELOG.md';

  // Helper function to load the user's WebID. The app version is loaded by
  // SolidScaffold itself from the versionConfig.

  Future<void> _loadAppInfo() async {
    final webId = await getWebId();
    if (mounted) setState(() => _webId = webId);

    // 20261223 gjw Home is built afresh after every login, so it is where a
    // login is noticed and recorded. No dialog for an expired session any
    // more: start-up stops at the login page instead.

    if (await hasPodSession()) await PodLoginRecord.note();
  }

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
    // Restore the last selected menu index that solidui saved, so the
    // IndexedStack starts on the same page solidui remembers.
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getInt('solidui_last_menu_index');
      if (saved != null && saved > 0 && saved < 3 && mounted) {
        setState(() => _selectedIndex = saved);
      }
    });
  }

  @override
  void dispose() {
    _sessionVersion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final dateStr = DateFormat('dd MMMM yyyy').format(DateTime.now());

    // 20261116 gjw No showLogin/showLogout: false. They once hid the app bar
    // login buttons, which solidui now leaves out whenever the profile menu
    // is on, and only hid Login and Logout from the profile menu.

    return SolidScaffold(
      appBar: SolidAppBarConfig(
        title: appName,
        actions: [
          SolidAppBarAction(
            icon: Icons.notifications_active_outlined,
            tooltip: '**Session Bell**\n\nChoose which bell sounds the '
                'beginning and end of a session. Each can be previewed '
                'before choosing.',
            onPressed: () => showBellDialog(context),
          ),
        ],
        // 20261002 gjw Always supply the versionConfig. SolidScaffold loads the
        // version only if it is present when the scaffold is first built, so
        // passing null until our own version lookup finished meant the
        // version never appeared.

        versionConfig: SolidVersionConfig(changelogUrl: _changelogUrl),
      ),
      themeToggle: const SolidThemeToggleConfig(enabled: true),
      statusBar: SolidStatusBarConfig(
        serverInfo: _webId != null ? SolidServerInfo.fromWebId(_webId!) : null,
        loginStatus: SolidLoginStatus(
          webId: _webId,
        ),
        securityKeyStatus: const SolidSecurityKeyStatus(
          title: 'InnerPod Security Keys',
        ),
      ),
      aboutConfig: SolidAboutConfig(
        // applicationName: appName,
        applicationName: appTitle.replaceAll(' - ', '\n'),
        applicationIcon: Image.asset(
          'assets/images/app_icon.png',
          width: 64,
          height: 64,
        ),
        applicationLegalese: '© 2024-2026 Togaware Pty Ltd',
        text: '''
Inner Pod can be used to time any fixed time session, optionally storing a
log of your sessions to a secure and private data store. The app is commonly
used for contemplative or silent meditation as is the tradition in many
cultures and religions. The progress circle provides a visual cue that the
session is active.

**OnLine** [https://innerpod.solidcommunity.au](https://innerpod.solidcommunity.au)

**GitHub** [https://github.com/gjwgit/innerpod](https://github.com/gjwgit/innerpod)

**Author** [Graham Williams](https://togaware.com/graham.williams.html)
''',
      ),
      menu: const [
        SolidMenuItem(
          title: 'Session',
          icon: Icons.timer_outlined,
          tooltip: '**Session**\n\nTimer and session controls.',
          // Non-null child required so solidui's isActionOnly check
          // does not swallow the tap. The actual content is in bodyOverride.
          child: SizedBox.shrink(),
        ),
        SolidMenuItem(
          title: 'Text',
          icon: Icons.menu_book_outlined,
          tooltip: '**Text**\n\nGuide, prayers and wisdom.',
          child: SizedBox.shrink(),
        ),
        SolidMenuItem(
          title: 'History',
          icon: Icons.history_outlined,
          tooltip: '**History**\n\nPast sessions logged to your Pod.',
          child: SizedBox.shrink(),
        ),
      ],
      onMenuSelected: (i) => setState(() => _selectedIndex = i),
      // bodyOverride with IndexedStack keeps all three pages permanently
      // mounted so TimerState is never disposed when switching tabs.
      // Menu items must have non-null children (above) so solidui's
      // isActionOnly check doesn't swallow the tap.
      bodyOverride: IndexedStack(
        index: _selectedIndex,
        children: [
          Timer(
            key: _timerKey,
            onSessionSaved: () => _sessionVersion.value++,
          ),
          const Instructions(),
          History(sessionVersion: _sessionVersion),
        ],
      ),
    );
  }
}
