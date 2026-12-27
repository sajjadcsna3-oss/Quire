import SwiftUI

struct OnboardingView: View {
  let onFinish: () -> Void
  @State private var step = 0
  private let slides: [OnboardingSlide] = [
    .init(
      title: "Welcome to\nQuire",
      subtitle: "A calmer way to read, mark up and convert PDFs on your Mac.",
      bullets: [
        "Native, fast, made for Apple silicon", "Opens every PDF you have", "Works offline",
      ], icon: "bolt.fill"),
    .init(
      title: "Read & edit,\nbeautifully",
      subtitle: "Highlight, sign, edit text and reorder pages without leaving the page.",
      bullets: [
        "Four modes: Read, Annotate, Pages", "Signatures that sync across Macs",
        "Undo anything with ⌘Z",
      ], icon: "book.closed.fill"),
    .init(
      title: "Convert anything",
      subtitle: "PDF to Word, Excel, PowerPoint and images — in batches, with layout intact.",
      bullets: ["Tables stay tables", "Scans become searchable text", "Merge, split and compress"],
      icon: "arrow.left.arrow.right"),
    .init(
      title: "Ask your\ndocuments",
      subtitle: "Summaries, key dates and answers that cite the exact page.",
      bullets: [
        "Every answer links to its source", "Extract amounts and deadlines",
        "Works across your whole library",
      ], icon: "sparkles"),
    .init(
      title: "Private by\ndesign",
      subtitle: "Your files never leave your Mac. Intelligence runs on-device first.",
      bullets: ["No account required", "Cloud models are opt-in", "No training on your files"],
      icon: "lock.fill"),
  ]
  var body: some View {
    HStack(spacing: 0) {
      OnboardingArtwork(step: step)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .topLeading) {
        if step != 0 && step != 3 && step != 4 {
          HStack(spacing: 9) {
            BrandMark(size: 26)
            Text("Quire")
                  .font(.system(size: 14, weight: .bold))
                  .foregroundStyle(.white)
          }
          .padding(24)
        }
      }
      VStack(alignment: .leading, spacing: 0) {
        HStack {
          Text("STEP  \(step + 1) OF 5").font(
            .system(size: 9, weight: .medium, design: .monospaced))
          .tracking(1.3)
          .foregroundStyle(Color.quireMuted)
          Spacer()
          Button("Skip") { onFinish()
          }
        .font(.system(size: 11))
        .foregroundStyle(Color.quireMuted)
        .buttonStyle(QuireButtonStyle())
        }
        Spacer()
        Text(slides[step].title)
              .font(.system(size: 48, weight: .bold))
              .tracking(-2)
              .lineSpacing(-2)
              .foregroundStyle(Color.quireInk)
        Text(slides[step].subtitle)
              .font(.system(size: 16))
              .lineSpacing(5)
              .foregroundStyle(Color.quireMuted)
              .padding(.top, 16)
        VStack(alignment: .leading, spacing: 12){
          ForEach(Array(slides[step].bullets.enumerated()), id: \.offset) { index, bullet in
            HStack(spacing: 12) {
              if step == 1 {
                Image(
                  ["OnboardingFeatureRead", "OnboardingFeatureSign", "OnboardingFeatureUndo"][index]
                )
                .resizable()
                .scaledToFit()
                .frame(width: 31, height: 31)
              } else {
                QuireIcon(
                  symbol: index == 0
                    ? slides[step].icon : index == 1 ? "doc.text.fill" : "checkmark.shield.fill"
                )
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(index == 2 ? Color.green : Color.quirePurple)
                .frame(width: 31, height: 31)
                .background((index == 2 ? Color.green : Color.quirePurple)
                    .opacity(0.10),in: RoundedRectangle(cornerRadius: 9))
              }
        Text(bullet)
            .font(.system(size: 12))
            }
          }
        }
        .padding(.top, 24)
        Spacer()
        HStack {
          HStack(spacing: 5) {
            ForEach(0..<5) { index in
              Capsule()
            .fill(index == step ? Color.quirePurple : Color.quireLine)
            .frame(width: index == step ? 18 : 6, height: 6)
            }
          }
          Spacer()
          if step > 0 { Button("Back") { step -= 1 }
              .buttonStyle(.bordered)
              .padding(.trailing, 4) }
          PrimaryButton(title: step == 4 ? "Get Started" : "Continue") {
            if step == 4 { onFinish() } else { step += 1 }
          }
        }
      }
      .padding(.horizontal, 64)
      .padding(.vertical, 48)
      .frame(maxWidth: .infinity)
      .background(Color.quireCanvas)
    }
    .frame(minWidth: 1000, minHeight: 690)
  }
}

struct OnboardingSlide {
  let title: String
  let subtitle: String
  let bullets: [String]
  let icon: String
}

struct OnboardingPreview: PreviewProvider {
  static var previews: some View { OnboardingView(onFinish: {})
      .frame(width: 1240, height: 790) }
}
