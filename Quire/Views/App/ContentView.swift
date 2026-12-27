import SwiftUI

struct ContentView: View {
  @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
  @StateObject private var appState = AppState()
  @State private var showSplash = true

  var body: some View {
    Group {
      if showSplash {
        SplashScreen { showSplash = false }
      } else if hasCompletedOnboarding {
        MainShellView()
          .environmentObject(appState)
      } else {
        OnboardingView { hasCompletedOnboarding = true }
      }
    }
    .frame(minWidth: 1050, minHeight: 680)
    .preferredColorScheme(.light)
  }
}

struct QuireAppPreview: PreviewProvider {
  static var previews: some View { ContentView() }
}
