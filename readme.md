# Cursor Mobile

A native iOS application that provides mobile access to [Cursor](https://cursor.com) - The AI Code Editor.

## Overview

This repository contains **CursorMobile**, a Swift/SwiftUI iOS application that wraps the Cursor web interface in a native WebView, providing a seamless mobile experience for accessing Cursor's AI-powered coding features on iPhone and iPad.

## Quick Start

1. Open `CursorMobile/CursorMobile.xcodeproj` in Xcode 15+
2. Select your target device or simulator
3. Build and run (⌘ + R)

## Documentation

- [README](CursorMobile/README.md) - Project overview and setup instructions
- [API Documentation](CursorMobile/DOCUMENTATION.md) - Comprehensive API reference

## Project Structure

```
CursorMobile/
├── CursorMobile.xcodeproj/     # Xcode project
├── CursorMobile/               # Source code
│   ├── CursorMobileApp.swift   # App entry point
│   ├── ContentView.swift       # Main UI
│   ├── WebView.swift           # WKWebView wrapper
│   ├── Info.plist              # Configuration
│   ├── LaunchScreen.storyboard # Launch screen
│   └── Assets.xcassets/        # Assets
├── README.md                   # Detailed readme
├── DOCUMENTATION.md            # API documentation
└── LICENSE                     # MIT License
```

## Features

- 🌐 Full Cursor web access
- 🧭 Native navigation controls
- 📤 Share sheet integration
- 🌙 Dark mode by default
- 📱 iPhone & iPad support

## Requirements

- iOS 15.0+
- Xcode 15.0+
- Swift 5.0+

## License

MIT License - see [LICENSE](CursorMobile/LICENSE)
