> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS-Wearable Index](https://github.com/Explore-In-HMOS-Wearable/hmos-index).

# How to Build Security Buttons

The `how-to-build-security-buttons-on-watch` codelab demonstrates how to use HarmonyOS security components on wearables.
A watch-friendly ArkUI sample for `PasteButton` temporary pasteboard authorization and secure clipboard access.
The app combines demo clipboard writing, secure paste callbacks, pasteboard text reading,
security component styling attributes, light and dark resource colors, and compact Swiper pages with ArcList scrolling for round watch screens.

# Preview
<div>
  <img src="screenshots/1_watch_smart.png" width="24%" />
  <img src="screenshots/2_watch_smart.png" width="24%" />
  <img src="screenshots/3_watch_smart.png" width="24%" />
  <img src="screenshots/4_watch_smart.png" width="24%" />
</div>

# Use Cases
- **Secure paste authorization**: request temporary pasteboard access only after the user taps `PasteButton`.
- **Paste callback handling**: process `PasteButtonOnClickResult` and optional `BusinessError` details from the callback.
- **Permission behavior logging**: show that direct pasteboard permission can be denied while `PasteButton` still grants user-tap authorization.
- **Clipboard demo setup**: write sample text to the system pasteboard so the watch demo can be tested quickly.
- **Primary paste flow**: read primary text from `SystemPasteboard` after a successful security component authorization.
- **Security component styling**: demonstrate icon size, layout direction, font attributes, colors, border, radius, padding, spacing, width, and height.
- **Button variants**: show primary, icon-only, text-only, and bordered horizontal `PasteButton` styles validated on a real watch.
- **Test logging**: mirror important permission, copy, paste, and error events to hilog and a compact in-app log page.
- **Resource-based UI**: keep user-facing strings and color values in resource files for cleaner ArkTS and easier localization.
- **Round watch UI**: use compact Swiper pages and ArcList scrolling on paste and log screens that fit wearable displays.
- **Test status**: track permission, copy, paste, and disabled-state checks in a compact status page.

# Tech Stack
- **Languages**: ArkTS / ArkUI
- **Frameworks**: HarmonyOS SDK 6.0.1(21)
- **Tools**: DevEco Studio, Hvigor
- **Libraries**:
  - `@kit.BasicServicesKit` (PasteButton callback errors, pasteboard access)
  - `@kit.ArkUI` (PasteButton, ArcList, Swiper, Scroll, Button, TextInput, Text, Toggle, Column, Row, Stack)
  - `@kit.AbilityKit` (UIAbility, lifecycle)
  - `@kit.PerformanceAnalysisKit` (hilog)

# Directory Structure
```
entry/src/main/
|---ets/
|   |---entryability/
|   |   |---EntryAbility.ets          # Loads the main page and configures app color mode
|   |---entrybackupability/
|   |   |---EntryBackupAbility.ets
|   |---pages/
|       |---Index.ets                 # Compact Swiper UI, PasteButton callbacks, pasteboard binding, and logs
|---resources/
|   |---base/
|   |   |---element/
|   |   |   |---color.json            # Light theme colors used by the PasteButton sample
|   |   |   |---float.json
|   |   |   |---string.json           # UI labels, placeholders, and status messages
|   |   |---media/
|   |   |---profile/
|   |---dark/
|       |---element/
|           |---color.json            # Dark theme colors used by the PasteButton sample
|---module.json5                      # Wearable module configuration
```

# Constraints and Restrictions
## Supported Devices
- Huawei Watch 5
- Wearable devices with pasteboard and ArkUI security component support
- `PasteButton` requires a foreground user tap to grant temporary pasteboard authorization

## Work Conditions
- The app must be in the foreground when testing `PasteButton`.
- The user must tap the `PasteButton`; pasteboard authorization is not granted by background code.
- The clipboard must contain primary text before the paste result can pass.
- The emulator or device must support ArkUI security components and pasteboard APIs.
- Direct `READ_PASTEBOARD` permission can be denied on the watch; the codelab validates the security component authorization path instead.

## Manual Test Flow
- Open **Paste Lab**, enter text, and tap **Copy**.
- Tap **Paste** below the copy control; the result field should show the copied text.
- Swipe to **Button Styles** and confirm the copied/pasted text is still visible.
- Tap the icon-only, text-only, and bordered variants; each should authorize and paste.
- Swipe to **Test Status** to confirm the test checkpoints.
- Swipe to **Test Log** to review permission, copy, paste, and failure events.

# License
How to Build Security Buttons is distributed under the terms of the MIT License.
See the [LICENSE](LICENSE) for more information.
