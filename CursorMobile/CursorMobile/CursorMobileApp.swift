//
//  CursorMobileApp.swift
//  CursorMobile
//
//  A mobile wrapper app for Cursor - The AI Code Editor
//

import SwiftUI

/// Main entry point for the Cursor Mobile application
///
/// This app provides a native iOS wrapper around the Cursor web interface,
/// allowing users to access Cursor's AI-powered coding features on their mobile devices.
///
/// ## Features
/// - Full access to Cursor web interface
/// - Native iOS navigation controls
/// - Pull-to-refresh functionality
/// - Share sheet integration
/// - Dark mode support
///
/// ## Requirements
/// - iOS 15.0+
/// - Internet connection
///
@main
struct CursorMobileApp: App {
    
    /// The app's scene configuration
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark) // Cursor uses dark theme by default
        }
    }
}
