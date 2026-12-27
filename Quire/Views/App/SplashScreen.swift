import SwiftUI

struct SplashScreen: View {
  let onContinue: () -> Void
  @State private var progress: Double = 0.62
  @State private var didContinue = false

  var body: some View {
    GeometryReader { proxy in
      ZStack {
        Image("QuireSplash")
              .resizable()
              .scaledToFill()
              .frame(width: proxy.size.width, height: proxy.size.height)
              .clipped()
        VStack(spacing: 13) {
          Image("QuireDocumentIcon")
            .resizable()
            .scaledToFit()
            .frame(width: 116, height: 116)
            .padding(11)
            .background(Color.purple.opacity(0.13), in: RoundedRectangle(cornerRadius: 29))
            .overlay(
              RoundedRectangle(cornerRadius: 26)
                .stroke(.white.opacity(0.28), lineWidth: 1.3)
                .padding(10)
            )
            .shadow(color: .purple.opacity(0.35), radius: 26)
          Text("Quire")
                .font(.system(size: 34, weight: .bold))
                .tracking(-1)
                .foregroundStyle(.white)
          Text("Opening your library…")
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.58))
          GeometryReader { geometry in
            ZStack(alignment: .leading) {
              Capsule()
                .fill(Color.white.opacity(0.12))
              Capsule()
                .fill(Color(red: 0.52, green: 0.1, blue: 1.05))
                .frame(width: geometry.size.width * progress)
            }
          }
          .frame(width: 145, height: 2)
          .padding(.top, 13)
        }
        .position(x: proxy.size.width / 2, y: proxy.size.height / 2)

      }
      .contentShape(Rectangle())
      .onTapGesture { continueOnce() }
      .task {
        withAnimation(.easeInOut(duration: 1.5)) { progress = 1 }
        try? await Task.sleep(for: .seconds(1.6))
        continueOnce()
      }
    }
    .ignoresSafeArea()
    .preferredColorScheme(.dark)
  }

  private func continueOnce() {
    guard !didContinue else { return }
    didContinue = true
    onContinue()
  }
}

struct SplashScreenPreview: PreviewProvider {
  static var previews: some View { SplashScreen(onContinue: {})
      .frame(width: 1240, height: 790) }
}
