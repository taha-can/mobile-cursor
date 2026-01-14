# Cursor Mobile - Comprehensive API Documentation

This document provides detailed documentation for all public APIs, functions, and components in the Cursor Mobile iOS application.

## Table of Contents

1. [Overview](#overview)
2. [App Entry Point](#app-entry-point)
3. [WebView Component](#webview-component)
4. [Content View](#content-view)
5. [UI Components](#ui-components)
6. [Constants & Configuration](#constants--configuration)
7. [Extensions](#extensions)
8. [Usage Examples](#usage-examples)

---

## Overview

Cursor Mobile is a SwiftUI-based iOS application that wraps the Cursor web interface in a native WKWebView. The architecture follows Apple's recommended patterns for integrating UIKit components (WKWebView) with SwiftUI.

### Architecture Diagram

```
┌────────────────────────────────────────────────────────────┐
│                    CursorMobileApp                         │
│                    (@main entry point)                     │
└────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌────────────────────────────────────────────────────────────┐
│                      ContentView                           │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                     ZStack                            │  │
│  │  ┌────────────────────────────────────────────────┐  │  │
│  │  │              WebView                            │  │  │
│  │  │         (UIViewRepresentable)                   │  │  │
│  │  │              ┌──────────────┐                   │  │  │
│  │  │              │  WKWebView   │                   │  │  │
│  │  │              └──────────────┘                   │  │  │
│  │  │              ┌──────────────┐                   │  │  │
│  │  │              │ Coordinator  │                   │  │  │
│  │  │              └──────────────┘                   │  │  │
│  │  └────────────────────────────────────────────────┘  │  │
│  │  ┌────────────────────────────────────────────────┐  │  │
│  │  │          LoadingOverlay (conditional)          │  │  │
│  │  └────────────────────────────────────────────────┘  │  │
│  │  ┌────────────────────────────────────────────────┐  │  │
│  │  │           ErrorView (conditional)              │  │  │
│  │  └────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                  NavigationBar                        │  │
│  │     [Back] [Forward] [Home] [Refresh] [Share]        │  │
│  └──────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────┘
```

---

## App Entry Point

### `CursorMobileApp`

The main entry point for the application, marked with the `@main` attribute.

**File:** `CursorMobileApp.swift`

```swift
@main
struct CursorMobileApp: App
```

#### Description

This struct conforms to the `App` protocol and serves as the application's entry point. It configures the main window group with the root `ContentView` and sets the preferred color scheme to dark mode.

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `body` | `some Scene` | The app's scene configuration |

#### Example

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

---

## WebView Component

### `WebViewConfiguration`

Configuration options for customizing WebView behavior.

**File:** `WebView.swift`

```swift
struct WebViewConfiguration
```

#### Properties

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `url` | `URL` | Required | The URL to load |
| `allowsBackForwardGestures` | `Bool` | `true` | Enable swipe navigation |
| `allowsInlineMediaPlayback` | `Bool` | `true` | Allow inline media |
| `javaScriptEnabled` | `Bool` | `true` | Enable JavaScript |
| `customUserAgent` | `String?` | `nil` | Custom user agent |

#### Example

```swift
let config = WebViewConfiguration(
    url: URL(string: "https://cursor.com")!,
    allowsBackForwardGestures: true,
    allowsInlineMediaPlayback: true
)
```

---

### `WebView`

A SwiftUI `UIViewRepresentable` that wraps `WKWebView`.

```swift
struct WebView: UIViewRepresentable
```

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `url` | `URL` | The URL to load |
| `isLoading` | `Binding<Bool>` | Loading state binding |
| `canGoBack` | `Binding<Bool>` | Back navigation availability |
| `canGoForward` | `Binding<Bool>` | Forward navigation availability |
| `currentURL` | `Binding<URL?>` | Current displayed URL |
| `loadError` | `Binding<Error?>` | Load error if any |
| `webViewRef` | `Binding<WKWebView?>?` | Reference to WKWebView |

#### Methods

##### `makeUIView(context:)`

Creates and configures the `WKWebView` instance.

```swift
func makeUIView(context: Context) -> WKWebView
```

**Parameters:**
- `context`: The context containing the coordinator

**Returns:** A configured `WKWebView` instance

**Configuration Details:**
- Enables JavaScript
- Allows inline media playback
- Uses default data store for persistence
- Enables back/forward swipe gestures
- Sets custom mobile user agent
- Enables inspection in DEBUG builds (iOS 16.4+)

##### `updateUIView(_:context:)`

Updates the WebView when SwiftUI state changes.

```swift
func updateUIView(_ webView: WKWebView, context: Context)
```

##### `makeCoordinator()`

Creates the coordinator for handling delegate methods.

```swift
func makeCoordinator() -> WebViewCoordinator
```

#### Complete Usage Example

```swift
struct MyView: View {
    @State private var isLoading = false
    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var currentURL: URL?
    @State private var loadError: Error?
    @State private var webView: WKWebView?
    
    var body: some View {
        VStack {
            WebView(
                url: URL(string: "https://cursor.com")!,
                isLoading: $isLoading,
                canGoBack: $canGoBack,
                canGoForward: $canGoForward,
                currentURL: $currentURL,
                loadError: $loadError,
                webViewRef: $webView
            )
            
            // Navigation controls
            HStack {
                Button("Back") { webView?.goBack() }
                    .disabled(!canGoBack)
                Button("Forward") { webView?.goForward() }
                    .disabled(!canGoForward)
                Button("Reload") { webView?.reload() }
            }
        }
    }
}
```

---

### `WebViewCoordinator`

Coordinator class handling `WKNavigationDelegate` and `WKUIDelegate`.

```swift
class WebViewCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate
```

#### Initialization

```swift
init(_ parent: WebView)
```

#### WKNavigationDelegate Methods

##### `webView(_:didStartProvisionalNavigation:)`

Called when navigation begins.

```swift
func webView(_ webView: WKWebView, 
             didStartProvisionalNavigation navigation: WKNavigation!)
```

**Behavior:** Sets `isLoading` to `true`

##### `webView(_:didFinish:)`

Called when navigation completes successfully.

```swift
func webView(_ webView: WKWebView, 
             didFinish navigation: WKNavigation!)
```

**Behavior:**
- Sets `isLoading` to `false`
- Updates `canGoBack` and `canGoForward`
- Updates `currentURL`
- Injects mobile optimization CSS

##### `webView(_:didFail:withError:)`

Called when navigation fails.

```swift
func webView(_ webView: WKWebView, 
             didFail navigation: WKNavigation!, 
             withError error: Error)
```

**Behavior:** Sets `isLoading` to `false`, stores error in `loadError`

##### `webView(_:decidePolicyFor:decisionHandler:)`

Decides navigation policy for URLs.

```swift
func webView(_ webView: WKWebView,
             decidePolicyFor navigationAction: WKNavigationAction,
             decisionHandler: @escaping (WKNavigationActionPolicy) -> Void)
```

**Navigation Policy:**
- Allows: cursor.com, github.com, OAuth providers
- Opens externally: Other http/https links
- Blocks: Unsupported schemes

#### WKUIDelegate Methods

##### `webView(_:createWebViewWith:for:windowFeatures:)`

Handles popup windows by loading in current WebView.

```swift
func webView(_ webView: WKWebView,
             createWebViewWith configuration: WKWebViewConfiguration,
             for navigationAction: WKNavigationAction,
             windowFeatures: WKWindowFeatures) -> WKWebView?
```

---

## Content View

### `ContentView`

The main content view containing WebView and navigation.

**File:** `ContentView.swift`

```swift
struct ContentView: View
```

#### State Properties

| Property | Type | Description |
|----------|------|-------------|
| `isLoading` | `Bool` | Loading state |
| `canGoBack` | `Bool` | Back navigation available |
| `canGoForward` | `Bool` | Forward navigation available |
| `currentURL` | `URL?` | Current URL |
| `loadError` | `Error?` | Load error |
| `webView` | `WKWebView?` | WebView reference |
| `showShareSheet` | `Bool` | Share sheet visibility |
| `showSettings` | `Bool` | Settings visibility |

#### Body Structure

```swift
var body: some View {
    VStack(spacing: 0) {
        // Status bar area
        Color(.systemBackground).frame(height: 0)
        
        // Main content ZStack
        ZStack {
            WebView(...)           // Main web view
            LoadingOverlay()       // Conditional loading
            ErrorView(...)         // Conditional error
        }
        
        Divider()
        
        NavigationBar(...)         // Bottom navigation
    }
    .sheet(isPresented: $showShareSheet) {
        ShareSheet(items: [...])
    }
}
```

---

## UI Components

### `LoadingOverlay`

A loading indicator overlay displayed during page loads.

```swift
struct LoadingOverlay: View
```

#### Visual Elements
- Semi-transparent black background
- Circular progress indicator (white, 1.5x scale)
- "Loading..." text label
- Rounded rectangle container

#### Example

```swift
if isLoading {
    LoadingOverlay()
        .transition(.opacity)
}
```

---

### `ErrorView`

An error display with retry functionality.

```swift
struct ErrorView: View
```

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `error` | `Error` | The error to display |
| `retryAction` | `() -> Void` | Retry button action |

#### Visual Elements
- WiFi exclamation icon
- "Failed to Load" title
- Error description
- "Try Again" button

#### Example

```swift
ErrorView(error: loadError) {
    loadError = nil
    webView?.reload()
}
```

---

### `NavigationBar`

Bottom navigation bar with browser controls.

```swift
struct NavigationBar: View
```

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `canGoBack` | `Bool` | Enable back button |
| `canGoForward` | `Bool` | Enable forward button |
| `onBack` | `() -> Void` | Back action |
| `onForward` | `() -> Void` | Forward action |
| `onRefresh` | `() -> Void` | Refresh action |
| `onShare` | `() -> Void` | Share action |
| `onHome` | `() -> Void` | Home action |

#### Buttons

| Button | Icon | Function |
|--------|------|----------|
| Back | `chevron.left` | Navigate back |
| Forward | `chevron.right` | Navigate forward |
| Home | `house` | Go to home URL |
| Refresh | `arrow.clockwise` | Reload page |
| Share | `square.and.arrow.up` | Open share sheet |

#### Example

```swift
NavigationBar(
    canGoBack: canGoBack,
    canGoForward: canGoForward,
    onBack: { webView?.goBack() },
    onForward: { webView?.goForward() },
    onRefresh: { webView?.reload() },
    onShare: { showShareSheet = true },
    onHome: { webView?.load(URLRequest(url: AppConstants.cursorURL)) }
)
```

---

### `ShareSheet`

Native iOS share sheet wrapper.

```swift
struct ShareSheet: UIViewControllerRepresentable
```

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `items` | `[Any]` | Items to share |
| `excludedActivityTypes` | `[UIActivity.ActivityType]?` | Excluded activities |

#### Example

```swift
.sheet(isPresented: $showShareSheet) {
    ShareSheet(items: [currentURL ?? AppConstants.cursorURL])
}
```

---

## Constants & Configuration

### `AppConstants`

Application-wide URL constants.

```swift
enum AppConstants {
    static let cursorURL = URL(string: "https://cursor.com")!
    static let dashboardURL = URL(string: "https://cursor.com/dashboard")!
    static let settingsURL = URL(string: "https://cursor.com/settings")!
    static let pricingURL = URL(string: "https://cursor.com/pricing")!
}
```

#### Usage

```swift
// Navigate to home
webView?.load(URLRequest(url: AppConstants.cursorURL))

// Navigate to dashboard
webView?.loadURL(AppConstants.dashboardURL)
```

---

## Extensions

### WKWebView Extensions

Convenience methods for common WebView operations.

**File:** `WebView.swift`

#### `reloadPage()`

Reloads the current page.

```swift
func reloadPage()
```

**Example:**
```swift
webView.reloadPage()
```

#### `navigateBack()`

Navigates back in history if possible.

```swift
func navigateBack()
```

**Example:**
```swift
if webView.canGoBack {
    webView.navigateBack()
}
```

#### `navigateForward()`

Navigates forward in history if possible.

```swift
func navigateForward()
```

**Example:**
```swift
if webView.canGoForward {
    webView.navigateForward()
}
```

#### `loadURL(_:)`

Loads a new URL.

```swift
func loadURL(_ url: URL)
```

**Parameters:**
- `url`: The URL to load

**Example:**
```swift
webView.loadURL(URL(string: "https://cursor.com/settings")!)
```

#### `clearAllData()`

Clears all website data (cookies, cache, etc.).

```swift
@MainActor
func clearAllData() async
```

**Example:**
```swift
Task {
    await webView.clearAllData()
}
```

---

## Usage Examples

### Basic App Setup

```swift
import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### Custom WebView Implementation

```swift
struct CustomWebView: View {
    @State private var isLoading = false
    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var currentURL: URL?
    @State private var loadError: Error?
    @State private var webView: WKWebView?
    
    var body: some View {
        ZStack {
            WebView(
                url: URL(string: "https://cursor.com")!,
                isLoading: $isLoading,
                canGoBack: $canGoBack,
                canGoForward: $canGoForward,
                currentURL: $currentURL,
                loadError: $loadError,
                webViewRef: $webView
            )
            
            if isLoading {
                ProgressView()
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                Button(action: { webView?.goBack() }) {
                    Image(systemName: "chevron.left")
                }
                .disabled(!canGoBack)
                
                Button(action: { webView?.goForward() }) {
                    Image(systemName: "chevron.right")
                }
                .disabled(!canGoForward)
                
                Spacer()
                
                Button(action: { webView?.reload() }) {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
    }
}
```

### Handling Navigation Events

```swift
class CustomCoordinator: WebViewCoordinator {
    override func webView(_ webView: WKWebView, 
                         didFinish navigation: WKNavigation!) {
        super.webView(webView, didFinish: navigation)
        
        // Custom handling after page loads
        print("Page loaded: \(webView.url?.absoluteString ?? "unknown")")
        
        // Inject custom JavaScript
        let script = "console.log('Page loaded in Cursor Mobile!');"
        webView.evaluateJavaScript(script, completionHandler: nil)
    }
}
```

### Implementing Pull-to-Refresh

```swift
struct RefreshableWebView: View {
    @State private var webView: WKWebView?
    // ... other state properties
    
    var body: some View {
        WebView(...)
            .onAppear {
                // Configure pull-to-refresh
                let refreshControl = UIRefreshControl()
                refreshControl.addTarget(
                    self,
                    action: #selector(handleRefresh(_:)),
                    for: .valueChanged
                )
                webView?.scrollView.refreshControl = refreshControl
            }
    }
    
    @objc func handleRefresh(_ sender: UIRefreshControl) {
        webView?.reload()
        sender.endRefreshing()
    }
}
```

---

## Error Handling

### Common Errors

| Error | Cause | Solution |
|-------|-------|----------|
| `NSURLErrorNotConnectedToInternet` | No network | Check connection, retry |
| `NSURLErrorTimedOut` | Request timeout | Retry or check server |
| `NSURLErrorCannotFindHost` | DNS failure | Check URL, connection |

### Error Handling Pattern

```swift
if let error = loadError {
    switch (error as NSError).code {
    case NSURLErrorNotConnectedToInternet:
        // Show offline message
        Text("You're offline")
    case NSURLErrorTimedOut:
        // Show timeout message
        Text("Request timed out")
    default:
        // Show generic error
        ErrorView(error: error) {
            webView?.reload()
        }
    }
}
```

---

## Best Practices

1. **Always handle loading states** - Show loading indicators during navigation
2. **Implement error recovery** - Provide retry functionality
3. **Respect user preferences** - Support system color scheme
4. **Handle external links** - Open non-app URLs in Safari
5. **Persist authentication** - Use default data store for cookies
6. **Optimize for mobile** - Inject viewport meta tags if needed

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2026-01-14 | Initial release |

---

*This documentation is auto-generated from source code comments and maintained alongside the codebase.*
