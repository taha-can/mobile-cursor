//
//  WebView.swift
//  CursorMobile
//
//  WebView wrapper for displaying the Cursor website
//

import SwiftUI
import WebKit

// MARK: - WebView Configuration

/// Configuration options for the WebView
///
/// Use this struct to customize the WebView behavior and appearance.
///
/// ## Example
/// ```swift
/// let config = WebViewConfiguration(
///     url: URL(string: "https://cursor.com")!,
///     allowsBackForwardGestures: true,
///     allowsInlineMediaPlayback: true
/// )
/// ```
struct WebViewConfiguration {
    /// The URL to load in the WebView
    let url: URL
    
    /// Whether to allow swipe gestures for back/forward navigation
    var allowsBackForwardGestures: Bool = true
    
    /// Whether to allow inline media playback
    var allowsInlineMediaPlayback: Bool = true
    
    /// Whether to allow JavaScript
    var javaScriptEnabled: Bool = true
    
    /// Custom user agent string (nil uses default)
    var customUserAgent: String? = nil
}

// MARK: - WebView Coordinator

/// Coordinator class that handles WebView delegate methods
///
/// This class acts as the delegate for WKWebView, handling navigation events,
/// JavaScript messages, and other WebView callbacks.
///
/// ## Responsibilities
/// - Handle navigation decisions
/// - Track page load progress
/// - Manage JavaScript bridge communication
/// - Handle authentication challenges
///
class WebViewCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
    var parent: WebView
    
    /// Initialize the coordinator with a parent WebView
    /// - Parameter parent: The parent WebView struct
    init(_ parent: WebView) {
        self.parent = parent
    }
    
    // MARK: - WKNavigationDelegate
    
    /// Called when the web view starts loading a page
    /// - Parameters:
    ///   - webView: The web view that started loading
    ///   - navigation: The navigation object
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        parent.isLoading = true
    }
    
    /// Called when the web view finishes loading a page
    /// - Parameters:
    ///   - webView: The web view that finished loading
    ///   - navigation: The navigation object
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        parent.isLoading = false
        parent.canGoBack = webView.canGoBack
        parent.canGoForward = webView.canGoForward
        parent.currentURL = webView.url
        
        // Inject CSS to improve mobile experience
        let mobileOptimizationCSS = """
        var style = document.createElement('style');
        style.innerHTML = `
            body {
                -webkit-text-size-adjust: 100%;
            }
            ::-webkit-scrollbar {
                display: none;
            }
        `;
        document.head.appendChild(style);
        """
        webView.evaluateJavaScript(mobileOptimizationCSS, completionHandler: nil)
    }
    
    /// Called when the web view fails to load a page
    /// - Parameters:
    ///   - webView: The web view that failed loading
    ///   - navigation: The navigation object
    ///   - error: The error that occurred
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        parent.isLoading = false
        parent.loadError = error
    }
    
    /// Called when navigation fails during provisional loading
    /// - Parameters:
    ///   - webView: The web view
    ///   - navigation: The navigation object
    ///   - error: The error that occurred
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        parent.isLoading = false
        parent.loadError = error
    }
    
    /// Decides whether to allow or cancel a navigation
    /// - Parameters:
    ///   - webView: The web view requesting navigation
    ///   - navigationAction: Information about the navigation
    ///   - decisionHandler: Callback to allow or cancel
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // Handle external links (open in Safari)
        if let url = navigationAction.request.url {
            // Allow navigation within cursor.com domain
            if url.host?.contains("cursor") == true || 
               url.host?.contains("github") == true ||
               url.scheme == "about" {
                decisionHandler(.allow)
                return
            }
            
            // For OAuth and authentication flows, allow in-app
            if url.host?.contains("google") == true ||
               url.host?.contains("auth") == true ||
               url.host?.contains("login") == true {
                decisionHandler(.allow)
                return
            }
            
            // Open other external links in Safari
            if navigationAction.navigationType == .linkActivated {
                if url.scheme == "http" || url.scheme == "https" {
                    UIApplication.shared.open(url)
                    decisionHandler(.cancel)
                    return
                }
            }
        }
        
        decisionHandler(.allow)
    }
    
    // MARK: - WKUIDelegate
    
    /// Handles JavaScript alert dialogs
    /// - Parameters:
    ///   - webView: The web view
    ///   - message: The alert message
    ///   - frame: The frame information
    ///   - completionHandler: Callback when dismissed
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        // In a real app, you'd show a native alert here
        completionHandler()
    }
    
    /// Handles JavaScript confirm dialogs
    /// - Parameters:
    ///   - webView: The web view
    ///   - message: The confirm message
    ///   - frame: The frame information
    ///   - completionHandler: Callback with user's choice
    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        completionHandler(true)
    }
    
    /// Creates a new web view for popups
    /// - Parameters:
    ///   - webView: The current web view
    ///   - configuration: Configuration for new web view
    ///   - navigationAction: The navigation action
    ///   - windowFeatures: Window features
    /// - Returns: New web view or nil
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        // Handle popups by loading in current webview
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}

// MARK: - WebView

/// A SwiftUI wrapper for WKWebView that displays the Cursor website
///
/// This component provides a full-featured web view with navigation controls,
/// loading indicators, and error handling.
///
/// ## Usage
/// ```swift
/// @State private var isLoading = false
/// @State private var canGoBack = false
/// @State private var canGoForward = false
/// @State private var currentURL: URL?
/// @State private var loadError: Error?
///
/// WebView(
///     url: URL(string: "https://cursor.com")!,
///     isLoading: $isLoading,
///     canGoBack: $canGoBack,
///     canGoForward: $canGoForward,
///     currentURL: $currentURL,
///     loadError: $loadError
/// )
/// ```
///
/// ## Features
/// - Automatic mobile viewport optimization
/// - Swipe gestures for back/forward navigation
/// - JavaScript support
/// - Cookie persistence
/// - Pull-to-refresh support
///
struct WebView: UIViewRepresentable {
    
    /// The URL to load
    let url: URL
    
    /// Binding to track loading state
    @Binding var isLoading: Bool
    
    /// Binding to track if can navigate back
    @Binding var canGoBack: Bool
    
    /// Binding to track if can navigate forward
    @Binding var canGoForward: Bool
    
    /// Binding to track current URL
    @Binding var currentURL: URL?
    
    /// Binding to track load errors
    @Binding var loadError: Error?
    
    /// Reference to the webview for external control
    var webViewRef: Binding<WKWebView?>?
    
    /// Creates the WKWebView instance
    /// - Parameter context: The context containing the coordinator
    /// - Returns: Configured WKWebView
    func makeUIView(context: Context) -> WKWebView {
        // Configure web view preferences
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true
        
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences = preferences
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        // Enable data persistence
        configuration.websiteDataStore = .default()
        
        // Create web view
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.bounces = true
        
        // Set custom user agent for better compatibility
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CursorMobile/1.0 Mobile/15E148 Safari/604.1"
        
        // Enable inspection for debugging (remove in production)
        #if DEBUG
        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        }
        #endif
        
        // Store reference
        DispatchQueue.main.async {
            webViewRef?.wrappedValue = webView
        }
        
        // Load the URL
        let request = URLRequest(url: url)
        webView.load(request)
        
        return webView
    }
    
    /// Updates the WKWebView when SwiftUI state changes
    /// - Parameters:
    ///   - webView: The WKWebView to update
    ///   - context: The context containing the coordinator
    func updateUIView(_ webView: WKWebView, context: Context) {
        // Update webview reference
        DispatchQueue.main.async {
            webViewRef?.wrappedValue = webView
        }
    }
    
    /// Creates the coordinator for handling delegate methods
    /// - Returns: The WebViewCoordinator instance
    func makeCoordinator() -> WebViewCoordinator {
        WebViewCoordinator(self)
    }
}

// MARK: - WebView Actions

/// Extension providing navigation actions for WebView
extension WKWebView {
    
    /// Reloads the current page
    ///
    /// ## Example
    /// ```swift
    /// webView.reloadPage()
    /// ```
    func reloadPage() {
        self.reload()
    }
    
    /// Navigates back in history
    ///
    /// ## Example
    /// ```swift
    /// if webView.canGoBack {
    ///     webView.navigateBack()
    /// }
    /// ```
    func navigateBack() {
        if self.canGoBack {
            self.goBack()
        }
    }
    
    /// Navigates forward in history
    ///
    /// ## Example
    /// ```swift
    /// if webView.canGoForward {
    ///     webView.navigateForward()
    /// }
    /// ```
    func navigateForward() {
        if self.canGoForward {
            self.goForward()
        }
    }
    
    /// Loads a new URL
    /// - Parameter url: The URL to load
    ///
    /// ## Example
    /// ```swift
    /// webView.loadURL(URL(string: "https://cursor.com/settings")!)
    /// ```
    func loadURL(_ url: URL) {
        let request = URLRequest(url: url)
        self.load(request)
    }
    
    /// Clears all website data (cookies, cache, etc.)
    ///
    /// ## Example
    /// ```swift
    /// await webView.clearAllData()
    /// ```
    @MainActor
    func clearAllData() async {
        let dataStore = WKWebsiteDataStore.default()
        let dataTypes = WKWebsiteDataStore.allWebsiteDataTypes()
        let date = Date(timeIntervalSince1970: 0)
        await dataStore.removeData(ofTypes: dataTypes, modifiedSince: date)
    }
}
