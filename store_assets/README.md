# ByeByeJob — store & branding assets

Everything needed to brand the app and build the App Store / Google Play
listings. Self-contained in this folder; no design tool required.

```
store_assets/
├── README.md               ← you are here
├── BRAND.md                ← palette, type, the mark, tone of voice, a11y
├── screenshot_specs.md     ← the screenshot set: runs, screens, states, headlines
├── branding/
│   ├── make_branding.py    generates every SVG below from one set of constants
│   ├── render.sh           rasterises the SVGs to PNG (headless Chrome + sips)
│   ├── icon_master.svg/.png        1024²  opaque app icon (iOS + legacy Android)
│   ├── icon_foreground.svg/.png    1024²  Android adaptive foreground + monochrome
│   ├── splash_logo.svg/.png         768²  launch-screen logo, inverted for light ground
│   ├── launch_image{,@2x,@3x}.png         iOS LaunchImage, 96 pt
│   ├── feature_graphic.svg/.png 1024×500  Google Play feature graphic
│   ├── play_icon_512.png            512²  Play listing icon
│   └── icon_preview_256.png / _48.png     previews, incl. a legibility check
└── screenshots/
    ├── screens.js          the set: slugs, headlines, capture runs, required states
    ├── frame.html          renders one frame from ?screen=&platform=
    ├── screenshot.css/.js  the frame design system
    ├── index.html          live gallery with a platform switcher
    ├── render.sh           headless-Chrome batch renderer → out/
    ├── raw/{ios,android}/  ← drop the real captures here
    └── out/                ← rendered store PNGs
```

**This release replaces the icon and the feature graphic that are currently on
the live Play listing.** The inventory of what was there, and why it goes, is
in `BRAND.md` under *What was here before, and what changed*. The retired
sources (`assets/icons/app_icon_source.png`, `assets/marketing/`) have been
deleted — the icon was also being bundled into the APK at 686 KB despite being
referenced by nothing.

---

## 1. Changing the artwork

All the geometry is constants at the top of `branding/make_branding.py` — the
shield's width, corners and taper, and the step's two heights, riser position
and gap. Edit those, never the emitted SVG (it is overwritten).

```bash
python3 store_assets/branding/make_branding.py   # constants → SVG
store_assets/branding/render.sh                  # SVG → PNG
```

The script prints the mark's bounding box, its max radius and the two computed
mask coverages, which is the fastest way to see whether a geometry change has
pushed something outside a round launcher mask.

`icon_preview_48.png` exists to check the mark still reads at launcher size. It
is downscaled from the 1024 master with `sips`, because headless Chrome honours
an SVG's intrinsic size and would crop rather than scale.

---

## 2. App icon (wired into both platforms)

`pubspec.yaml` holds the `flutter_launcher_icons` config. After changing the
art, regenerate from the project root:

```bash
dart run flutter_launcher_icons
```

- **iOS icon:** opaque, alpha stripped — the App Store rejects icons with alpha.
- **Android:** legacy mipmaps, plus an adaptive icon whose background plate is
  `#1E3A5F`, so whatever a launcher mask cuts away is still the navy plate, plus
  a monochrome layer for Android 13+ themed icons.
- `flutter_launcher_icons` wraps the foreground in a 16% inset, which is why
  `icon_foreground.svg` is drawn to a **computed** coverage
  (`coverage_for_round_mask`) rather than a hand-picked one. This mark's
  farthest-from-centre point is a top corner of the shield, not the tip and not
  a bounding-box corner — span over max radius is 1.48, where the usual rules of
  thumb assume roughly 2.

### One thing we undo on purpose — re-check after any regeneration

**`flutter_launcher_icons` 0.14.4 corrupts a build setting.** It overwrites the
*project-level* `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`
in `ios/Runner.xcodeproj/project.pbxproj` with the string `AppIcon`. That is a
package bug — `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` is already set
correctly on the target. **It recurred on this app** (both build
configurations) and was reverted to `YES`.

This is not a git repo yet, so **copy `ios/Runner.xcodeproj/project.pbxproj`
somewhere safe before running the generator**, then diff and restore. It
reapplies itself every single time.

`flutter_launcher_icons` also **owns `android/app/src/main/res/values/colors.xml`**
— it creates and rewrites it for `ic_launcher_background`. That is why the
launch-screen colour lives in its own `values/window_background.xml`; Android
merges every XML file in a `values` folder, so it survives regeneration.

`flutter_native_splash` is **not** used here. The launch screens are hand-wired
(below), which avoids that package's habit of reindenting the whole of
`Info.plist` and rewriting `LaunchScreen.storyboard` from its own template.

---

## 3. Launch screens

`#F5F7FA` — the app's own scaffold colour — in **light and dark, on both
platforms**. ByeByeJob has no dark theme, so there is nothing for a dark launch
screen to hand over to; the stock templates flashed black on a dark-mode phone
and then loaded a near-white app.

| Platform | File | What it sets |
|---|---|---|
| Android, all APIs | `res/values/window_background.xml` | `@color/launch_background` — the one definition |
| Android, API < 31 | `res/drawable{,-v21}/launch_background.xml` | The splash drawable |
| Android, all | `res/values{,-night,-v31,-night-v31}/styles.xml` | `NormalTheme`'s window background, so nothing shows between splash and first frame |
| Android 12+ | `res/values{-v31,-night-v31}/styles.xml` | `windowSplashScreenBackground`; the icon on it is the adaptive launcher icon, which is already the mark on its plate |
| iOS | `Base.lproj/LaunchScreen.storyboard` | Background colour as a literal, so it does not follow the device appearance |
| iOS | `Assets.xcassets/LaunchImage.imageset` | The inverted mark at 96 pt, from `branding/launch_image*.png` |

---

## 4. Store screenshots

See **`screenshot_specs.md`** for the two capture runs, the six screens, the
exact state each capture needs, and the headline copy. In short:

```bash
# 1. capture into raw/<ios|android>/
flutter run --dart-define=SCREENSHOT_MODE=true
flutter run --dart-define=SCREENSHOT_MODE=true --dart-define=SCREENSHOT_LOCKED=true

# 2. frame
cd store_assets/screenshots && ./render.sh
```

The frames render before any captures exist — a missing raw draws a branded
"CAPTURE MISSING" card naming the screen, the state it needs and the exact
defines that produce it. Open `index.html` to review the whole set and sign off
the copy first.

---

## 5. Feature graphic (Google Play)

`branding/feature_graphic.png` is the finished **1024 × 500**. Edit the
`feature_graphic()` function in `make_branding.py` and re-run the two commands
in §1. Play crops this on some surfaces, so nothing load-bearing sits in the
outer ~100 px on either side.

---

## 6. Listing checklist

- [x] App icon, both platforms (replaces the live Play icon)
- [x] Adaptive icon + Android 13 monochrome layer
- [x] Launch screens, both platforms, light *and* dark
- [x] Play feature graphic 1024 × 500
- [x] Play listing icon 512²
- [x] Screenshot specs, copy and frame system
- [x] All 18 frames rendered
- [ ] iPhone 6.9" captures — `screenshots/raw/ios/` (stage 7)
- [ ] iPhone 6.7" captures — same raws, re-rendered
- [ ] Play phone captures — `screenshots/raw/android/` (stage 7)
- [ ] iPad set — only if stage 6 confirms iPad support
