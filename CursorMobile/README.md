# Cursor Mobile

A native iOS application that provides mobile access to [Cursor](https://cursor.com) - The AI Code Editor. This app wraps the Cursor web interface in a native WebView, providing a seamless mobile experience.

![iOS 15.0+](https://img.shields.io/badge/iOS-15.0+-blue.svg)
![Swift 5.0](https://img.shields.io/badge/Swift-5.0-orange.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-3.0-green.svg)
![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)

## Features

- 🌐 **Full Cursor Web Access** - Access all Cursor features through the mobile interface
- 🧭 **Native Navigation Controls** - Back, forward, home, refresh, and share buttons
- 🔄 **Pull-to-Refresh** - Swipe down to reload the current page
- 📤 **Share Integration** - Share URLs via the native iOS share sheet
- 🌙 **Dark Mode** - Native dark theme matching Cursor's design
- 🔐 **Secure Authentication** - Supports OAuth login flows (Google, GitHub)
- 📱 **Universal App** - Works on iPhone and iPad
- ⚡ **Fast Loading** - Optimized WebView with loading indicators
- 🔗 **Smart Link Handling** - External links open in Safari

## Requirements

- iOS 15.0 or later
- Xcode 15.0 or later
- Swift 5.0 or later
- Active internet connection

## Installation

### Using Xcode

1. Clone the repository:
   ```bash
   git clone https://github.com/your-repo/CursorMobile.git
   cd CursorMobile
   ```

2. Open the project in Xcode:
   ```bash
   open CursorMobile.xcodeproj
   ```

3. Select your target device or simulator

4. Build and run (⌘ + R)

### Manual Installation

1. Download or clone this repository
2. Open `CursorMobile.xcodeproj` in Xcode
3. Update the bundle identifier and signing team in project settings
4. Build and deploy to your device

## Project Structure

```
CursorMobile/
├── CursorMobile.xcodeproj/     # Xcode project file
│   └── project.pbxproj
└── CursorMobile/               # Source files
    ├── CursorMobileApp.swift   # App entry point
    ├── ContentView.swift       # Main UI with navigation
    ├── WebView.swift           # WKWebView wrapper
    ├── Info.plist              # App configuration
    ├── LaunchScreen.storyboard # Launch screen
    └── Assets.xcassets/        # App icons and colors
        ├── AccentColor.colorset/
        └── AppIcon.appiconset/
```

## Architecture

The app follows a clean SwiftUI architecture:

```
┌─────────────────────────────────────────────┐
│              CursorMobileApp                │
│            (App Entry Point)                │
└─────────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────┐
│               ContentView                   │
│     ┌─────────────────────────────────┐     │
│     │           WebView               │     │
│     │    (WKWebView Wrapper)          │     │
│     └─────────────────────────────────┘     │
│     ┌─────────────────────────────────┐     │
│     │        NavigationBar            │     │
│     │  [◀] [▶] [🏠] [↻] [↗]          │     │
│     └─────────────────────────────────┘     │
└─────────────────────────────────────────────┘
```

## API Documentation

### CursorMobileApp

The main app entry point using SwiftUI's `@main` attribute.

```swift
@main
struct CursorMobileApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
```

### WebView

A SwiftUI `UIViewRepresentable` wrapper for `WKWebView`.

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `url` | `URL` | The URL to load in the WebView |
| `isLoading` | `Binding<Bool>` | Tracks loading state |
| `canGoBack` | `Binding<Bool>` | Whether back navigation is available |
| `canGoForward` | `Binding<Bool>` | Whether forward navigation is available |
| `currentURL` | `Binding<URL?>` | The current displayed URL |
| `loadError` | `Binding<Error?>` | Any load error that occurred |
| `webViewRef` | `Binding<WKWebView?>?` | Reference to the underlying WKWebView |

#### Usage

```swift
@State private var isLoading = false
@State private var canGoBack = false
@State private var canGoForward = false
@State private var currentURL: URL?
@State private var loadError: Error?
@State private var webView: WKWebView?

WebView(
    url: URL(string: "https://cursor.com")!,
    isLoading: $isLoading,
    canGoBack: $canGoBack,
    canGoForward: $canGoForward,
    currentURL: $currentURL,
    loadError: $loadError,
    webViewRef: $webView
)
```

### WebViewCoordinator

Handles `WKNavigationDelegate` and `WKUIDelegate` callbacks.

#### Methods

| Method | Description |
|--------|-------------|
| `webView(_:didStartProvisionalNavigation:)` | Called when loading starts |
| `webView(_:didFinish:)` | Called when loading completes |
| `webView(_:didFail:withError:)` | Called on navigation failure |
| `webView(_:decidePolicyFor:decisionHandler:)` | Handles navigation decisions |

### WKWebView Extensions

Extension methods for common WebView operations:

```swift
// Reload the current page
webView.reloadPage()

// Navigate back in history
webView.navigateBack()

// Navigate forward in history
webView.navigateForward()

// Load a new URL
webView.loadURL(URL(string: "https://cursor.com/settings")!)

// Clear all website data
await webView.clearAllData()
```

### ContentView

The main content view containing the WebView and navigation controls.

#### Components

| Component | Description |
|-----------|-------------|
| `LoadingOverlay` | Displays during page loads |
| `ErrorView` | Shows error state with retry button |
| `NavigationBar` | Browser-like navigation controls |
| `ShareSheet` | Native iOS share sheet |

### AppConstants

Application-wide constants:

```swift
enum AppConstants {
    static let cursorURL = URL(string: "https://cursor.com")!
    static let dashboardURL = URL(string: "https://cursor.com/dashboard")!
    static let settingsURL = URL(string: "https://cursor.com/settings")!
    static let pricingURL = URL(string: "https://cursor.com/pricing")!
}
```

### NavigationBar

Custom navigation bar component.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `canGoBack` | `Bool` | Enable/disable back button |
| `canGoForward` | `Bool` | Enable/disable forward button |
| `onBack` | `() -> Void` | Back button action |
| `onForward` | `() -> Void` | Forward button action |
| `onRefresh` | `() -> Void` | Refresh button action |
| `onShare` | `() -> Void` | Share button action |
| `onHome` | `() -> Void` | Home button action |

#### Usage

```swift
NavigationBar(
    canGoBack: canGoBack,
    canGoForward: canGoForward,
    onBack: { webView?.goBack() },
    onForward: { webView?.goForward() },
    onRefresh: { webView?.reload() },
    onShare: { showShareSheet = true },
    onHome: { webView?.loadURL(AppConstants.cursorURL) }
)
```

### ShareSheet

UIKit share sheet wrapped for SwiftUI.

```swift
ShareSheet(items: [URL(string: "https://cursor.com")!])
```

## Configuration

### Info.plist Settings

| Key | Value | Description |
|-----|-------|-------------|
| `NSAllowsArbitraryLoadsInWebContent` | `true` | Enable web content loading |
| `UIUserInterfaceStyle` | `Dark` | Default dark theme |
| `UISupportedInterfaceOrientations` | All | Support all orientations |

### Customization

#### Change Default URL

Edit `AppConstants` in `ContentView.swift`:

```swift
enum AppConstants {
    static let cursorURL = URL(string: "https://your-custom-url.com")!
}
```

#### Modify Navigation Bar

The `NavigationBar` view can be customized with different icons and actions:

```swift
NavigationBar(
    canGoBack: canGoBack,
    canGoForward: canGoForward,
    onBack: { /* custom action */ },
    onForward: { /* custom action */ },
    onRefresh: { /* custom action */ },
    onShare: { /* custom action */ },
    onHome: { /* custom action */ }
)
```

## Security Considerations

- App Transport Security (ATS) is configured to allow web content while maintaining security
- OAuth authentication flows are handled securely within the WebView
- External links are opened in Safari for added security
- No sensitive data is stored locally beyond standard WebView cookies

## Troubleshooting

### Common Issues

**App shows blank screen**
- Check your internet connection
- Verify cursor.com is accessible
- Try pulling down to refresh

**Login not working**
- Ensure pop-ups aren't being blocked
- Clear WebView data and try again
- Check if OAuth provider is accessible

**Page loads slowly**
- Check network connection quality
- The initial load may take longer due to content size

### Debug Mode

In development builds, WebView inspection is enabled:

```swift
#if DEBUG
if #available(iOS 16.4, *) {
    webView.isInspectable = true
}
#endif
```

Connect Safari on your Mac to inspect the WebView.

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Cursor](https://cursor.com) - The AI Code Editor
- Apple's SwiftUI and WebKit frameworks

## Support

For issues and feature requests, please open an issue on GitHub.

---

**Note:** This is an unofficial mobile wrapper for Cursor. For official Cursor support, visit [cursor.com](https://cursor.com).
