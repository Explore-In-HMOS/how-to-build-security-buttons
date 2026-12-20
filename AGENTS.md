# How to Build Security Buttons

HarmonyOS smart watch codelab for the `PasteButton` security component. The user types demo text and copies it to the system pasteboard, then taps a `PasteButton`; on `PasteButtonOnClickResult.SUCCESS` the app gets a short-lived read authorization and shows the pasteboard's primary text. A `Swiper` holds four pages: the paste flow (with an enable toggle), a gallery of `PasteButton` styles (icon only, text only, bordered), a test status checklist and a log page. The app also requests `READ_PASTEBOARD` directly to show that this path can be denied while `PasteButton` still works. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model, single page (`pages/Index`) |
| SDK | HarmonyOS 5.1.1(19), target and compatible (`build-profile.json5`); hvigor model 5.1.1 |
| Kits | ArkUI (`PasteButton`, `ArcList`, `Swiper`), Basic Services Kit (`pasteboard`), Ability Kit (`abilityAccessCtrl`), Performance Analysis Kit (`hilog`) |
| Permissions | `ohos.permission.READ_PASTEBOARD`, requested at start and from the log page; it is a restricted permission and is expected to be denied for a normal app |
| Bundle | `com.hmosdemos.wearable.how_to_build_security_buttons` |
| Tested on | Huawei Watch 5 (README) |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | Everything: `seedPasteboard` (write), `handlePasteClick` (check result, `getData`, `getPrimaryText`), `requestPasteboardPermission`, the four `Swiper` pages, `logTest` (last 6 entries, mirrored to `hilog` tag `PasteButtonDemo`) |
| `entry/src/main/ets/entryability/EntryAbility.ets` | Loads `pages/Index`, color mode follows the system |
| `entry/src/main/resources/base/element/string.json` | Labels and status messages |
| `entry/src/main/resources/base/element/color.json`, `dark/element/color.json` | Light and dark colors for every button variant |

## How PasteButton works here

- Authorization only comes from a foreground user tap on a visible `PasteButton`; always check `result` before reading the pasteboard.
- The code comment in `AttributeGallery` records that vertical layout and absolute positioning returned authorization failures on the emulator; keep the buttons fully visible, unobstructed and of normal size.
- The pasteboard needs primary text before a paste can pass; use Copy first.

## Build and run

1. Open the repository root in DevEco Studio 5.1.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch or the emulator. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable). Manual test flow: Copy, Paste, swipe to the styles, status and log pages.

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- User-visible strings and colors stay in resource files.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
