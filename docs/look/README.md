# Coo's look (Dec 2026)

Coo follows My Wallet's look, at the owner's request: **Puffy tiles** (see My Wallet's
`docs/puffy-tiles/README.md`) with Nestiy green for actions, and **Nestiy as Bramble**, the apps'
mascot (a dusty-lavender pygmy hedgehog, always called "Nestiy" where a name is shown). The bird
family (Coo, Bo, Pip) is gone.

- Colours and tiles: `lib/theme.dart` (`CooPalette`, `Puffy.tile/inset/pill/gloss`, `PuffyRim`).
  Page `#FAFAFA` / `#141A18`; inner panels neutral; green for buttons, the chosen tab and pills;
  orange (`CooColors.warning`) for late or overdue.
- Tab bar: `lib/widgets/tab_bar.dart` (My Wallet's floating pill with the sliding highlight).
- Nestiy: `lib/widgets/nestiy.dart` (`NestiyImage`, `NestiyPose`), pictures in `assets/nestiy/`:
  the approved poses from the WebSite repo's `brand/bramble/png/`, trimmed of empty margins and
  saved at 640 px. Add a pose by copying another approved picture; never redraw the character.
- Each stage's pose: `stagePose` in `lib/widgets/art.dart`. Poses with a prop for each stage (an
  egg, a bottle, toys, a school bag) are still to be drawn with Gemini and approved by the owner.
- The official Nestiy logo stays on the welcome screen, sign-in and splash.
- Screens for reviews: `COO_CAPTURE=<dir> flutter test test/capture_test.dart` (light and dark).
  `coo-compare-light.png` / `coo-compare-dark.png` here: before and after.
