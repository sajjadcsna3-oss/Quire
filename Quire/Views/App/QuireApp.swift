import AppKit
import FirebaseCore
import SwiftUI

@main
struct QuireApp: App {
  init() {
    FirebaseApp.configure()
    if let icon = NSImage(named: "QuireDockIcon") {
      NSApplication.shared.applicationIconImage = icon
    }
  }

  var body: some Scene {
    WindowGroup("Quire") { ContentView() }
      .windowStyle(.hiddenTitleBar)
      .defaultSize(width: 1240, height: 790)
  }
}
