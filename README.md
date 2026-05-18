# ImageConverter

A lightweight macOS utility for converting HEIC/HEIF images to JPEG or PNG.

## Features

- Drag-and-drop interface with drop zone
- Choose output folder via file picker
- Select between JPEG or PNG output format
- Adjustable JPEG quality (0–100%)
- Batch conversion of multiple files
- Duplicate handling with auto-renaming

## Requirements

- macOS 13.0+
- Xcode 15.0+ (for building)

## Build

```bash
xcodebuild -scheme ImageConverter -project ImageConverter.xcodeproj
```

Or open `ImageConverter.xcodeproj` in Xcode and run.

## Architecture

- **Entry**: `ImageConverter/ImageConverterApp.swift`
- **UI**: SwiftUI — `ContentView.swift`, `DropZoneView.swift`
- **Conversion**: `ImageConverter.swift` using `ImageIO` / `CoreGraphics`

## License

MIT
