# MemoPad

iOS 17+ portfolio sample demonstrating **SwiftUI**, **MVVM**, **CryptoKit** (AES-GCM), **Keychain**, **WidgetKit**, **App Intents**, and **App Groups**.

## Features

- **Encryption** — AES-GCM with a 256-bit key stored in the Keychain (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`). Encrypt/decrypt from a simple SwiftUI form.
- **Widgets** — Home screen (small) and lock screen (accessory rectangular) with mic affordance and “Tap to record” using `StartRecordingIntent`.
- **Deep linking** — Custom URL scheme `memopad://record` opens the app; last “recording” timestamp is stored in the shared App Group for the widget to display.
- **Architecture** — Strict MVVM: views bind to a `@MainActor` view model; `CryptoServiceProtocol` is injected for testing (`MockCryptoService` included).

## Requirements

- Xcode 15+ (recommended: latest stable)
- iOS **17.0** deployment target
- Apple Developer account for **device** builds (App Groups + signing)

## Quick start

1. Clone the repository:

   ```bash
   git clone https://github.com/Raniya123/MemoPad.git
   cd MemoPad
   ```

2. Generate the Xcode project (if you edited `project.yml` or cloned without `MemoPad.xcodeproj`):

   ```bash
   brew install xcodegen   # once
   xcodegen generate
   ```

3. Open **`MemoPad.xcodeproj`**, select the **MemoPad** scheme, choose a simulator or device, and run (**⌘R**).

4. In Xcode, set your **Team** on both targets (**MemoPad** and **MemoPadWidget**).

5. Under **Signing & Capabilities**, confirm **App Groups** includes:

   `group.com.memopad.shared`

   The same group must exist for your App IDs in the [Apple Developer portal](https://developer.apple.com/account) (or change the identifier consistently in entitlements and `SharedStore.swift`).

## Project structure

```
MemoPad/
├── App/
│   └── MemoPadApp.swift
├── Features/
│   └── Encryption/
│       ├── EncryptionViewModel.swift
│       └── EncryptionView.swift
├── Services/
│   └── CryptoService.swift
├── Intents/
│   └── StartRecordingIntent.swift
├── MemoPadWidget/
│   ├── MemoPadWidget.swift
│   ├── MemoPadWidgetView.swift
│   └── MemoPadWidgetBundle.swift
├── SharedStore.swift
├── MemoPad/                 # App Info.plist & entitlements
├── MemoPadWidget/           # Widget Info.plist & entitlements
├── project.yml              # XcodeGen specification
└── MemoPad.xcodeproj
```

## Bundle identifiers

| Target        | Bundle ID |
|---------------|-----------|
| App           | `com.memopad.MemoPad` |
| Widget        | `com.memopad.MemoPad.MemoPadWidget` |

Replace with your own prefix before shipping to production.

## Widget target note

The widget extension defines the Swift compilation condition **`WIDGET_EXTENSION`** so shared `StartRecordingIntent` can use `UIApplication.shared.open` in the app and App Group handoff in the extension (widgets cannot use `UIApplication`).

## Building from the command line

```bash
xcodebuild -scheme MemoPad -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Use an available simulator name from `xcrun simctl list devices`.

## License

No license is specified by default. Add a `LICENSE` file if you are open-sourcing or redistributing this code.

## Author

[Raniya123](https://github.com/Raniya123) — MemoPad repository: [https://github.com/Raniya123/MemoPad](https://github.com/Raniya123/MemoPad)
