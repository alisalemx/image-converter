# AGENTS.md — ImageConverter

**Visibility:** the GitHub repo `alisalemx/image-converter` is public, so anyone can read its files, commit messages, and history.

Compact guide for agents working in this repo.

## Project

- **Type**: macOS SwiftUI app (single-target Xcode project, no SPM / CocoaPods / Carthage).
- **Platform**: macOS 13.0+, Swift 5.0.
- **No tests** — there are no test targets.

## Build

```bash
xcodebuild -scheme ImageConverter -project ImageConverter.xcodeproj
```

Open `ImageConverter.xcodeproj` in Xcode to run / preview.

## Architecture

- **Entry point**: `ImageConverter/ImageConverterApp.swift` (`@main`).
- **UI**: SwiftUI in `ContentView.swift` + `DropZoneView.swift`.
- **Conversion engine**: `ImageConverter/ImageConverter.swift` uses `ImageIO` / `CoreGraphics` (`CGImageSource`, `CGImageDestination`) to convert HEIC/HEIF → JPEG/PNG.
- **Settings**: `ConversionSettings.swift` defines `OutputFormat` and `ConversionResult`.

## Security / Sandbox

- App Sandbox is enabled.
- Entitlement: `com.apple.security.files.user-selected.read-write` (`ImageConverter.entitlements`).
- The app can only read/write files the user explicitly selects via the picker or drops onto the drop zone.

## Conventions

- No generated code, no migrations, no CI scripts.
- Keep HEIC-specific logic (`isHEICFile`, `UTType.heic`) centralized in `ImageConverter.swift`.
- Quality slider applies only to JPEG; PNG forces quality to 1.0 (handled in `ContentView`).
