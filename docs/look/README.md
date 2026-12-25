# Coo's look (Dec 2026)

Coo follows My Wallet's look, at the owner's request: **Puffy tiles** (see My Wallet's
`docs/puffy-tiles/README.md`) with Nestiy green for actions, and **Nestiy as Bramble**, the apps'
mascot (a dusty-lavender pygmy hedgehog, always called "Nestiy" where a name is shown). The bird
family (Coo, Bo, Pip) is gone.

- Colours and tiles: `lib/theme.dart` (`CooPalette`, `Puffy.tile/inset/pill/gloss`, `PuffyRim`).
  Page `#FAFAFA` / `#141A18`; green for buttons, the chosen tab and pills; orange
  (`CooColors.warning`) for late or overdue.
- Coo keeps its earlier colourfulness (owner, 25 Dec 2026): the panels behind Nestiy are Coo's pastels,
  one per stage (`stageTint`: pink, peach, sun, teal, cream, lilac) and per Vault section
  (`CategoryMeta.tint`); the stage strip's icons have their own colours (`stageColor`); breast feeds
  are coral and bottles teal. `Puffy.tile(tint:)` / `Puffy.inset(color:)` take a pastel.
- Tab bar: `lib/widgets/tab_bar.dart` (My Wallet's floating pill with the sliding highlight).
- Nestiy: `lib/widgets/nestiy.dart` (`NestiyImage`, `NestiyPose`), pictures in `assets/nestiy/`:
  the approved poses from the WebSite repo's `brand/bramble/png/`, trimmed of empty margins and
  saved at 640 px. Add a pose by copying another approved picture; never redraw the character.
- Coo's own poses (website v284, approved by the owner in Admin > Mascot, 25 Dec 2026), each stage with
  its prop (`stagePose`): planning coo-heart, pregnancy coo-egg, baby coo-bottle, toddler coo-blocks,
  preschool coo-crayon, school coo-schoolbag; Vault: health coo-checkup, vaccines coo-sticker, growth
  coo-ruler, milestones celebrate, documents coo-folder. New poses are drawn the way My Wallet's were:
  the WebSite chat adds them to nestiy.com Admin > Mascot, the owner draws and approves them with
  Gemini, then `python3 deploy/tools/mascot_export.py OUT` (WebSite repo) exports them
  (`OUT/masters/coo-*.png`; Coo's copies here are trimmed and saved at 640 px).
- The official Nestiy logo stays on the welcome screen, sign-in and splash.
- Screens for reviews: `COO_CAPTURE=<dir> flutter test test/capture_test.dart` (light and dark).
  `coo-compare-light.png` / `coo-compare-dark.png` here: before and after.
- `masters/coo-*.png`: the 10 approved Coo poses at 1024 px, background cut away. coo-blocks was cut
  again here (its own background was a shaded magenta with a floor shadow, and the website tool left a hole
  under the tummy). The WebSite chat copies these into `brand/bramble/`.
