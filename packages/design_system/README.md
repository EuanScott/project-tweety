# design_system

`design_system` is the local Flutter package that holds the theme and the
shared adaptive controls for Project Tweety. Today, Project Tweety and the
[component gallery](example/README.md) are the only apps that use it. The
package does not depend on Project Tweety, so another app can use it later
without copying code.

## What the package holds

- the `ThemeData` for light and dark mode
- the colour and surface tokens
- the typography
- the theme settings for Material components
- the brand definitions
- the adaptive controls, which choose between Material and Cupertino
- the branded controls, whose look a third party sets

## What the package does not hold

- app-specific widgets
- routes and navigation flows
- feature BLoCs
- data or domain code
- business rules

## Public API

[`lib/design_system.dart`](lib/design_system.dart) is the full list of exports.
Read that file for the current names. The exports fall into these groups:

- **Theme.** `DesignSystemTheme.light(...)` and `DesignSystemTheme.dark(...)`,
  `DesignBrand` and `DesignBrands`, the bottom-sheet theme, and the
  status-colour and text-theme extensions.
- **Adaptive controls**, in `src/adaptive/`. These include buttons, text and
  picker fields, switches, list sections and tiles, dialogs, loading and
  refresh indicators, and the page and pane layout helpers.
- **Branded controls**, in `src/branded/`. `AppGoogleSignInButton` is the
  official "Sign in with Google" button.

## Usage

Add the package as a local path dependency in the app:

```yaml
dependencies:
  design_system:
    path: packages/design_system
```

Then use it in `MaterialApp`:

```dart
import 'package:design_system/design_system.dart';

MaterialApp(
  theme: DesignSystemTheme.light(
    brand: DesignBrands.fjord,
  ),
  darkTheme: DesignSystemTheme.dark(
    brand: DesignBrands.fjord,
  ),
)
```

## Branding

Every brand uses the same theme code. Only the brand tokens differ. So two
apps with different brands get the same layout and behaviour, and a person can
still tell them apart.

The package has one brand for each theme colour:

- `DesignBrands.fjord` (the default)
- `DesignBrands.fynbos`
- `DesignBrands.kalahari`
- `DesignBrands.lyng`
- `DesignBrands.whin`
- `DesignBrands.douro`
- `DesignBrands.cuillin`

`DesignBrands.all` lists every brand. Its order means nothing. The status
colours, the error colours, the outline, and the text on surfaces are the same
in every brand.

## Add a brand

1. Create a new `DesignBrand` in `lib/src/theme/design_brands.dart`.
2. Give it the required brand tokens. `primary`, `onPrimary`, `secondary` and
   `onSecondary` each have a light and a dark value, so each theme can pass the
   contrast tests. If a brand needs no change between themes, give both the
   same value. `error` and `onError` also have a light and a dark value. A deep
   red does not have enough contrast on a dark page, so dark mode uses a light
   red with dark text. `errorContainer` and `onErrorContainer` set the colours
   of inline error messages in each theme.
3. Add the brand to `DesignBrands.all`, so the contrast tests cover it.
4. Pass the brand to `DesignSystemTheme.light(...)` and
   `DesignSystemTheme.dark(...)`.

## Branded controls

A branded control looks the same on Material and Cupertino, because a third
party sets its look. `AppGoogleSignInButton` follows Google's branding
guidelines: the colours, Google Sans Medium 14/20, and a 1 px border. Its 12 px
corner radius, 16 px side padding, and 48 px height match `AppButton`. The
guidelines allow this rectangular shape. Only the press feedback and the gap
after the mark (10 px on Android, 12 px on iOS) follow the platform.

The "G" mark in `assets/google/` comes unchanged from Google's sign-in asset
kit (<https://developers.google.com/identity/branding-guidelines>). The kit
draws the mark with effects that Flutter cannot render from SVG. So the asset
is the kit's PNG renders, at 1x to 4x. The transparency comes from a comparison
of the kit's light-tile and dark-tile renders of the same mark. Do not redraw
or recolour the mark.

## Package structure

```text
lib/
  design_system.dart
  src/adaptive/
    app_button.dart, app_text_field.dart, ... (one control per file)
  src/branded/
    app_google_sign_in_button.dart
  src/theme/
    design_brand.dart
    design_brands.dart
    design_color_schemes.dart
    design_system_theme.dart
    components/
    extensions/
```

## What could move here next

The package holds the theme and the adaptive controls. These are the next
candidates:

- spacing and radius tokens
- shared widgets that more than one app needs
- a common way to handle icons and assets

Add something only when it is presentation code that more than one app can
use. Code that is shared but not presentation code does not belong here.

The [component gallery](example/README.md) shows every adaptive control on
Material and Cupertino side by side.
