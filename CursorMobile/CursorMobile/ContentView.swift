//
//  ContentView.swift
//  CursorMobile
//
//  Main content view containing the WebView and navigation controls
//

import SwiftUI
import WebKit

// MARK: - Constants

/// App-wide constants and configuration
///
/// Use these constants to configure the app behavior.
///
/// ## Example
/// ```swift
/// let url = AppConstants.cursorURL
/// ```
enum AppConstants {
    /// The main Cursor website URL
    static let cursorURL = URL(string: "https://cursor.com")!
    
    /// The Cursor dashboard URL
    static let dashboardURL = URL(string: "https://cursor.com/dashboard")!
    
    /// The Cursor settings URL  
    static let settingsURL = URL(string: "https://cursor.com/settings")!
    
    /// The Cursor pricing URL
    static let pricingURL = URL(string: "https://cursor.com/pricing")!
}

// MARK: - Loading Overlay

/// A loading overlay view that displays during page loads
///
/// Shows a progress indicator and loading message while content is loading.
///
/// ## Example
/// ```swift
/// if isLoading {
///     LoadingOverlay()
/// }
/// ```
struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                
                Text("Loading...")
                    .font(.subheadline)
                    .foregroundColor(.white)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray5).opacity(0.9))
            )
        }
    }
}

// MARK: - Error View

/// An error view displayed when page loading fails
///
/// Shows the error message and provides a retry button.
///
/// ## Example
/// ```swift
/// ErrorView(error: loadError) {
///     webView?.reload()
/// }
/// ```
struct ErrorView: View {
    /// The error that occurred
    let error: Error
    
    /// Action to retry loading
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Failed to Load")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(error.localizedDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: retryAction) {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
}

// MARK: - Navigation Bar

/// Custom navigation bar with back, forward, and action buttons
///
/// Provides browser-like navigation controls for the WebView.
///
/// ## Example
/// ```swift
/// NavigationBar(
///     canGoBack: canGoBack,
///     canGoForward: canGoForward,
///     onBack: { webView?.goBack() },
///     onForward: { webView?.goForward() },
///     onRefresh: { webView?.reload() },
///     onShare: { showShareSheet = true },
///     onHome: { webView?.loadURL(AppConstants.cursorURL) }
/// )
/// ```
struct NavigationBar: View {
    /// Whether back navigation is available
    let canGoBack: Bool
    
    /// Whether forward navigation is available
    let canGoForward: Bool
    
    /// Action for back button
    let onBack: () -> Void
    
    /// Action for forward button
    let onForward: () -> Void
    
    /// Action for refresh button
    let onRefresh: () -> Void
    
    /// Action for share button
    let onShare: () -> Void
    
    /// Action for home button
    let onHome: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            // Back button
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .disabled(!canGoBack)
            .opacity(canGoBack ? 1 : 0.3)
            
            // Forward button
            Button(action: onForward) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .disabled(!canGoForward)
            .opacity(canGoForward ? 1 : 0.3)
            
            // Home button
            Button(action: onHome) {
                Image(systemName: "house")
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            // Refresh button
            Button(action: onRefresh) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            // Share button
            Button(action: onShare) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(height: 44)
        .background(Color(.systemBackground))
    }
}

// MARK: - Content View

/// The main content view of the Cursor Mobile app
///
/// This view contains the WebView displaying the Cursor website,
/// along with navigation controls and loading/error states.
///
/// ## Features
/// - Full-screen WebView for Cursor website
/// - Bottom navigation bar with browser controls
/// - Loading overlay during page loads
/// - Error view with retry functionality
/// - Share sheet integration
/// - Pull-to-refresh support
///
/// ## Usage
/// ```swift
/// ContentView()
/// ```
struct ContentView: View {
    
    // MARK: - State Properties
    
    /// Whether the WebView is currently loading
    @State private var isLoading = true
    
    /// Whether back navigation is available
    @State private var canGoBack = false
    
    /// Whether forward navigation is available
    @State private var canGoForward = false
    
    /// The current URL being displayed
    @State private var currentURL: URL?
    
    /// Any error that occurred during loading
    @State private var loadError: Error?
    
    /// Reference to the underlying WKWebView
    @State private var webView: WKWebView?
    
    /// Whether to show the share sheet
    @State private var showShareSheet = false
    
    /// Whether to show the settings menu
    @State private var showSettings = false
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Status bar background
            Color(.systemBackground)
                .frame(height: 0)
            
            // Main content
            ZStack {
                // WebView
                WebView(
                    url: AppConstants.cursorURL,
                    isLoading: $isLoading,
                    canGoBack: $canGoBack,
                    canGoForward: $canGoForward,
                    currentURL: $currentURL,
                    loadError: $loadError,
                    webViewRef: $webView
                )
                .ignoresSafeArea(edges: .bottom)
                
                // Loading overlay
                if isLoading && loadError == nil {
                    LoadingOverlay()
                        .transition(.opacity)
                }
                
                // Error view
                if let error = loadError {
                    ErrorView(error: error) {
                        loadError = nil
                        webView?.reload()
                    }
                    .background(Color(.systemBackground))
                }
            }
            
            // Divider
            Divider()
            
            // Navigation bar
            NavigationBar(
                canGoBack: canGoBack,
                canGoForward: canGoForward,
                onBack: { webView?.goBack() },
                onForward: { webView?.goForward() },
                onRefresh: { webView?.reload() },
                onShare: { showShareSheet = true },
                onHome: { 
                    loadError = nil
                    webView?.load(URLRequest(url: AppConstants.cursorURL)) 
                }
            )
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = currentURL ?? AppConstants.cursorURL {
                ShareSheet(items: [url])
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isLoading)
        .animation(.easeInOut(duration: 0.2), value: loadError != nil)
    }
}

// MARK: - Share Sheet

/// A UIKit share sheet wrapped for SwiftUI
///
/// Displays the native iOS share sheet for sharing content.
///
/// ## Usage
/// ```swift
/// ShareSheet(items: [URL(string: "https://cursor.com")!])
/// ```
struct ShareSheet: UIViewControllerRepresentable {
    /// Items to share
    let items: [Any]
    
    /// Activities to exclude from the share sheet
    var excludedActivityTypes: [UIActivity.ActivityType]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        controller.excludedActivityTypes = excludedActivityTypes
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
