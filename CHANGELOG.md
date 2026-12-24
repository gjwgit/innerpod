# InnerPod Change Log

Noted here are the high level changes for the app.  Each update
includes a short user-oriented description, version number, date, and
developer.

See the [Install
Guide](https://gjwgit.github.io/innerpod/INSTALL.html) for
installation instructions on any platform.

Contributions are welcome. Visit
[github](https://github.com/gjwgit/innerpod) to submit an issue or, even
better, fork the repository yourself, update the code, and submit a
Pull Request. Coding documentation is
[available](https://solidcommunity.au/docs/innerpod/).

We make this project available for free so if you appreciate the app
then please show some ❤️ and tap on the star at
[GitHub](https://github.com/gjwgit/innerpod) to support our work.

This app is implemented by [Graham
Williams](https://togaware.com/Graham.Williams.html).

## 2.3 Migrate to using Copier for Templates

+ Pod login record now kept by solidui 2.3 [2.3.11 20261224 gjw]
+ Start into app if no Pod, else Login page if timed out [2.3.10 20261223 gjw]
+ Drop deprecated CONTINUE style for solidui 2.2.0 [2.3.9 20261223 gjw]
+ Android adaptive icon: flame on deep plum [2.3.8 20261223 gjw]
+ README: log in from the Profile menu at the top right [2.3.7 20261213 gjw]
+ Migrate to material_ui with solidui 2.0.2 [2.3.6 20261208 gjw]
+ Login and Logout in the profile menu [2.3.5 20261116 gjw]
+ Narrower expired Pod login popup [2.3.4 20261115 gjw]
+ Note an expired Pod login and save to device [2.3.3 20261115 gjw]
+ Rebuild for snap library updates [2.3.2 20261113 gjw]
+ Install Guide store links, no aab or ipa downloads [2.3.1 20261031 gjw]
+ Move to copier [2.3.0 20261030 gjw]

## 2.2 Review and consolidate

+ Reorder bells, rename Original to Bright, Small Bowl default [2.2.1 20261024 gjw]
+ Review documentation and update to clarify storage [2.2.0 20261019 gjw]

## 2.1 Skip Login by default

+ Bump solidui 1.5.10 side menu on phone in landscape [2.1.19 20261017 gjw]
+ Keep the timer in view on a phone in landscape [2.1.18 20261017 gjw]
+ Keep the security key after a Session Expired login [2.1.17 20261013 gjw]
+ Bump solidui 1.5.4 [2.1.16 20261011 gjw]
+ Update solidui 1.5.3 for snapstore [2.1.15 20261011 gjw]
+ Really remove LOGIN on startup [2.1.14 20261009 gjw]
+ Update to solidui 1.5.0 to skip login flash [2.1.12 20261009 gjw]
+ Add make snapstore to publish to the Snap Store [2.1.11 20261008 gjw]
+ Clean up titles and updated README [2.1.10 20261008 gjw]
+ Update to solidui 1.4.5 to avoid login flash [2.1.9 20261008 gjw]
+ Restore app icon single teardrop no side dots [2.1.8 20261006 gjw]
+ Timer bar stands out more from its ring in light mode [2.1.7 20261005 gjw]
+ History heatmap shows as many weeks as fit the width [2.1.6 20261004 gjw]
+ Update solidui 1.4.3 to indicate if logged in [2.1.5 20261004 gjw]
+ Session panel stands out, sized and centred, solidui 1.4.1 [2.1.4 20261004 gjw]
+ Cloud icon to save a local session to Pod, tidier tooltips [2.1.3 20261003 gjw]
+ Make the timer circle clearer in light mode [2.1.2 20261003 gjw]
+ Ensure version string tin toolbar [2.1.1 20261002 gjw]
+ Update to solidui 1.4.0 with skip Login [2.1.0 20261002 gjw]

## 2.0 New and more secure key handling

+ Update to solidui 1.1.3 [2.0.17 20260924 gjw]
+ Date-stamp comments at the start rather than the end [2.0.16 20260914 gjw]
+ Update to solidpod 1.0.22 and solidui 1.0.41 [2.0.15 20260914 gjw]
+ Remember the window size between sessions [2.0.14 20260913 gjw]
+ Centre the timer in a wide window [2.0.13 20260913 gjw]
+ Apple updates. Refactor history code [2.0.12 20260913 tonypioneer]
+ Two brighter bells: Small Bowl and Cup [2.0.11 20260913 gjw]
+ Update templates, android, file picker [2.0.10 20260912 gjw]
+ Louder session bells starting without delay [2.0.9 20260828 gjw]
+ Reduce background noise in the guided audio [2.0.8 20260827 gjw]
+ Smoother end and better quality guided audio [2.0.7 20260827 gjw]
+ Choice of session bell [2.0.6 20260827 gjw]
+ New app icon and Gradle 9.3.1/Kotlin 2.4.0 [2.0.5 20260826 gjw]
+ Update snap for release of libcurl3t64-gnutls [2.0.4 20260823 gjw]
+ Update oidc for web/chrome [2.0.3 20260710 gjw]
+ Update solidui/solidpod dependencies [2.0.2 20260703 gjw]
+ Add export/import backup [2.0.1 20260614 gjw]
+ Move the the latest solidui/solidpod/solidauth [2.0.0 20260613 gjw]

## 1.8 Fine Tuning

+ Support offline logging [1.8.26 20260608 gjw]
+ Add visual history [1.8.25 20260608 gjw]
+ Updated solidui menus to bottom [1.8.24 20260606 gjw]
+ Allow editing date/time [1.8.23 20260603 gjw]
+ Bug fix to reset timer at session end [1.8.22 20260410 gjw]
+ Lint and HISTORY messaging fixes [1.8.21 20260410 gjw]
+ Fix button logic indicating session type [1.8.20 20260410 gjw]
+ Retain timer on rotating app [1.8.19 20260409 gjw]
+ Remove logout from app bar [1.8.18 20260409 gjw]
+ Add status bar and app info [1.8.17 20260409 gjw]
+ Migrate to SolidScaffold [1.8.16 20260409 gjw]
+ Save theme between instances with solidui 0.3.12 [1.8.15 20260409 gjw]
+ Add dark/light mode [1.8.14 20260408 gjw]
+ Fix missing version widget instance [1.8.13 20260408 gjw]
+ Remove bottom navigation on landscape [1.8.12 20260312 gjw]
+ Landscape timer at top. Gets chopped on phone [1.8.11 20260312 gjw]
+ Move to a slider for selection of duration [1.8.10 20260312 gjw]
+ Colour the selected button [1.8.9 20260312 amogh]
+ Prompt for security key when required [1.8.8 20260312 amogh]
+ Add a delete all history [1.8.7 20260312 amogh]
+ Add INTERENET permission for Android [1.8.6 20260302 gjw]
+ Volume of Tibetan bell to 0.7 and duration to 9s [1.8.5 20260302 gjw]
+ Updated choice of colour for the spin [1.8.4 20260227 gjw]
+ Ensure duration labels are visible [1.8.3 20260226 gjw]
+ Improved colour scheme [1.8.2 20260226 gjw]
+ Dong at half volume. Start timer with bells. [1.8.1 20260226 gjw]

## 1.7 Save Sessions and Update UI

+ Review and Incorporate outsanding PRs [1.8.0 20260226 gjw]
+ Bug fix - timer was resetting to default [1.7.13 20260223 amogh]
+ Default title is the session type [1.7.12 20260223 amogh]
+ Implement PAUSE/RESUME [1.7.11 20260223 amogh]
+ Fine tune colours [1.7.10 20260220 gjw]
+ Redesign and modernise [1.7.9 20260219 amogh]
+ Add title/description and support edit and delete [1.7.8 20260219 amogh]
+ Maintain timer countdown when navigating tabs [1.7.7 20260217]
+ Implement private logging of sessions [1.7.7 20260213 amogh]
+ Fix final audio not playing on Ubuntu with Zoom [1.7.7 20260217]
+ Review and set up installers [1.7.6 20251213 gjw]
+ Package for snap release [1.7.5 20251004 gjw]
+ For GUIDED concat audio then include in app [1.7.4 20250218 gjw]
+ Review audio. Add 5 minutes option. [1.7.3 20241114 gjw]
+ Updated Tibetan bell from freesound.org [1.7.2 20241101 gjw]
+ Use markdown for About with active url links [1.7.1 20241101 gjw]

## 1.6 Fine Tuning

+ Move to mp3 rather than ogg for wider OS support [1.7.0 20241025 gjw]
+ Quotes -> Wisdom [1.6.4 20241024 gjw]
+ Update installers [1.6.3 20241023 gjw]
+ Testing [1.6.2 20241023 gjw]
+ Review audio, quieten the bell. [1.6.1 20241023 gjw]

## 1.5 UX Updates

+ Improved tooltip style. [1.5.10]
+ Remove REST and RESUME - plan for them with PAUSE. [1.5.9]
+ Re-arrange buttons and colour code for reference. [1.5.8]
+ Scroll the timer page and improve layout [1.5.7]
+ Split GUIDED into: instructions, intro music, outro music [1.5.6]
+ Refactor code [1.5.5]
+ Move to DelayedTooltips. [1.5.4]
+ Add tooltips. Add version to topbar. [1.5.3]
+ Configure for linux install and update install instructions [1.5.2]
+ Add quotes [1.5.1]

## 1.4 Basic Funcationality

+ Add session length chooser [1.4.3]
+ Add Text page [1.4.2]
+ Restructure code [1.4.1]
+ Plain timer instead of neon countdown time [1.4.0]
+ Restore SolidLogin() in prep for saving session data.
+ Update audio to AI generated.
+ Skip SolidLogin for now.
+ The package solid has been renamed to solidpod.
+ Add GUIDED and RESET buttons.
+ Refine choice of colours.
+ Fine tuning
+ Add audio pause and resume.
+ Add SolidLogin() functionality.
+ This is a usable first release.
+ Add Intro to introduce how to meditate.
+ Rename buttons: Intro, Start, Pause, Resume.
+ Add Start and Stop buttons.
+ Do not start on app load.
+ Improve colour choices.
+ Basic working countdown timer.
