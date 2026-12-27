import SwiftUI

struct OnboardingArtwork: View {
  let step: Int
  var body: some View {
    ZStack {
      LinearGradient(colors: palettes[step], startPoint: .topLeading, endPoint: .bottomTrailing)
      RadialGradient(
        colors: [Color(red: 0.49, green: 0.69, blue: 1)
        .opacity(step == 0 ? 0.85 : 0.3), .clear],
        center: .bottomTrailing, startRadius: 15, endRadius: 520)
      if step == 0 {
        Image("Onboardinghalf")
        .resizable()
        .scaledToFill()
      } else if step == 1 {
        editArt
      } else if step == 2 {
        convertArt
      } else if step == 3 {
        Image("OnboardingAskBackground")
        .resizable()
        .scaledToFill()
      } else {
        Image("OnboardingPrivacy")
        .resizable()
        .scaledToFill()
      }
    }
    .clipped()
  }
  private var palettes: [[Color]] {
    [
      [
        .black, Color(red: 0.03, green: 0.04, blue: 0.17),
        Color(red: 0.05, green: 0.24, blue: 0.48),
      ], [Color.purple, Color(red: 0.14, green: 0.03, blue: 0.23), .black],
      [
        Color(red: 0.12, green: 0.02, blue: 0.09), .black,
        Color(red: 0.12, green: 0.02, blue: 0.34),
      ],
      [
        Color(red: 0.05, green: 0.03, blue: 0.2), Color(red: 0.02, green: 0.30, blue: 0.40),
        Color(red: 0.04, green: 0.02, blue: 0.15),
      ],
      [
        Color(red: 0.02, green: 0.02, blue: 0.14), Color(red: 0.05, green: 0.44, blue: 0.47),
        Color(red: 0.08, green: 0.02, blue: 0.17),
      ],
    ]
  }
  private var welcomeArt: some View {
    GeometryReader { proxy in
      let w = proxy.size.width
      ZStack {
        RoundedRectangle(cornerRadius: 16)
              .fill(.white)
              .frame(width: w * 0.72, height: 205)
              .overlay(
          docLines(color: .green)
        )
        .rotationEffect(.degrees(13))
        .offset(x: w * 0.11, y: 74)
        RoundedRectangle(cornerRadius: 16)
        .fill(.white).frame(width: w * 0.72, height: 205).overlay(
          docLines(color: .blue)
        ).rotationEffect(.degrees(-14)).offset(x: -w * 0.12, y: 77)
        VStack(alignment: .leading, spacing: 10) {
          Text("LEASE AGREEMENT").font(.system(size: 8, weight: .bold)).tracking(1).foregroundStyle(
            Color.quireMuted)
          RoundedRectangle(cornerRadius: 3).fill(Color.quireInk).frame(width: 128, height: 8)
          ForEach(0..<3) { _ in
            RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 5)
          }
          RoundedRectangle(cornerRadius: 3).fill(Color.yellow.opacity(0.65)).frame(height: 5)
          RoundedRectangle(cornerRadius: 3).fill(Color.yellow.opacity(0.65)).frame(
            width: 90, height: 5)
        }.padding(17).frame(width: 205, height: 265, alignment: .topLeading).background(
          .white, in: RoundedRectangle(cornerRadius: 16)
        ).shadow(color: .black.opacity(0.22), radius: 22, y: 12).offset(x: -w * 0.015, y: -10)
        BrandMark(size: 132).shadow(color: Color.quirePurple.opacity(0.55), radius: 25).offset(
          x: -w * 0.01, y: 104)
        badge("Harbor St. Lease.pdf", icon: "doc.fill", color: .red).offset(x: -w * 0.24, y: -105)
        badge("Apple silicon", icon: "cpu.fill", color: .blue).offset(x: w * 0.28, y: -130)
        QuireLabel("Opened in 0.2 s", systemImage: "bolt.fill").font(
          .system(size: 11, weight: .bold)
        ).foregroundStyle(.white).padding(11).background(
          Color(red: 0.12, green: 0.10, blue: 0.43), in: Capsule()
        ).offset(x: w * 0.15, y: 205)
      }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }
  private func docLines(color: Color) -> some View {
    VStack(spacing: 10) {
      RoundedRectangle(cornerRadius: 6).fill(color.opacity(0.18)).frame(height: 58)
      ForEach(0..<4) { _ in RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 5)
      }
    }.padding(16)
  }
  private func badge(_ title: String, icon: String, color: Color) -> some View {
    QuireLabel(title, systemImage: icon).font(.system(size: 10, weight: .bold)).padding(9)
      .background(.white, in: Capsule()).foregroundStyle(Color.quireInk).overlay(
        Circle().fill(color.opacity(0.15)).frame(width: 20, height: 20).offset(x: -58))
  }
  private var editArt: some View {
    GeometryReader { proxy in
      let w = proxy.size.width
      ZStack {
        LinearGradient(
          colors: [
            Color(red: 0.49, green: 0.21, blue: 0.80), Color(red: 0.15, green: 0.02, blue: 0.23),
            Color(red: 0.02, green: 0.02, blue: 0.15),
          ], startPoint: .topLeading, endPoint: .bottomTrailing)
        RadialGradient(
          colors: [.pink.opacity(0.85), .clear], center: .leading, startRadius: 10, endRadius: 370)
        Image("OnboardingPage").resizable().scaledToFit().frame(width: w * 0.56, height: 445)
          .rotationEffect(.degrees(-3)).offset(x: -w * 0.025, y: 7)
        HStack(spacing: 12) {
          ForEach(
            ["cursorarrow", "highlighter", "pencil.tip.crop.circle", "textformat", "signature"],
            id: \.self
          ) { icon in
            QuireIcon(symbol: icon).font(.system(size: 13)).foregroundStyle(.white).frame(
              width: 26, height: 26
            ).background(
              icon == "highlighter" ? Color.quirePurple : .clear,
              in: RoundedRectangle(cornerRadius: 7))
          }
          Rectangle().fill(.white.opacity(0.2)).frame(width: 1, height: 22)
          ForEach([Color.yellow, Color.mint, Color.pink], id: \.self) { color in
            Circle().fill(color).frame(width: 13, height: 13)
          }
        }.padding(9).background(Color(red: 0.08, green: 0.07, blue: 0.10), in: Capsule()).offset(
          x: w * 0.03, y: -190)
        Image("OnboardingComment").resizable().scaledToFit().frame(width: w * 0.30).rotationEffect(
          .degrees(4)
        ).offset(x: w * 0.24, y: -35)
        VStack(alignment: .leading, spacing: 6) {
          Text("Akmal Javed").font(.system(size: 25, weight: .medium, design: .serif).italic())
            .foregroundStyle(Color(red: 0.20, green: 0.16, blue: 0.65))
          Rectangle().fill(Color.quireLine).frame(height: 1)
          QuireLabel("Signed · Nov 15, 2026", systemImage: "checkmark.circle.fill").font(
            .system(size: 10, weight: .bold)
          ).foregroundStyle(.green)
        }.padding(12).frame(width: 215).background(.white, in: RoundedRectangle(cornerRadius: 14))
          .shadow(color: .black.opacity(0.18), radius: 14, y: 7).offset(x: -w * 0.19, y: 200)
        Image("OnboardingMarker").resizable().scaledToFit().frame(width: 76, height: 76).opacity(
          0.7
        ).offset(x: w * 0.37, y: 285)
      }.clipped()
    }
  }
  private var editPage: some View {
    VStack(alignment: .leading, spacing: 11) {
      Text("PAGE 4 · TERM AND RENEWAL").font(.system(size: 7, weight: .bold)).tracking(1)
        .foregroundStyle(Color.quireMuted)
      RoundedRectangle(cornerRadius: 3).fill(Color.quireInk).frame(width: 125, height: 8)
      ForEach(0..<2) { _ in RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 5)
      }
      RoundedRectangle(cornerRadius: 5).fill(Color.yellow.opacity(0.7)).frame(height: 27).overlay(
        alignment: .leading
      ) {
        VStack(spacing: 5) {
          RoundedRectangle(cornerRadius: 2).fill(Color.orange.opacity(0.3)).frame(height: 5)
          RoundedRectangle(cornerRadius: 2).fill(Color.orange.opacity(0.3)).frame(
            width: 150, height: 5
          ).frame(maxWidth: .infinity, alignment: .leading)
        }.padding(6)
      }
      ForEach(0..<2) { _ in RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 5)
      }
      Rectangle().fill(Color.blue).frame(height: 1)
      RoundedRectangle(cornerRadius: 5).fill(Color.green.opacity(0.35)).frame(height: 27).overlay(
        alignment: .leading
      ) {
        VStack(spacing: 5) {
          RoundedRectangle(cornerRadius: 2).fill(Color.green.opacity(0.3)).frame(height: 5)
          RoundedRectangle(cornerRadius: 2).fill(Color.green.opacity(0.3)).frame(
            width: 130, height: 5
          ).frame(maxWidth: .infinity, alignment: .leading)
        }.padding(6)
      }
      ForEach(0..<2) { _ in RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 5)
      }
      Spacer()
    }.padding(22).background(.white, in: RoundedRectangle(cornerRadius: 10)).shadow(
      color: .black.opacity(0.22), radius: 20, y: 12)
  }
  private var convertArt: some View {
    GeometryReader { proxy in
      let w = proxy.size.width
      ZStack {
        LinearGradient(
          colors: [
            Color(red: 0.11, green: 0.01, blue: 0.09), Color(red: 0.01, green: 0.01, blue: 0.17),
            Color(red: 0.08, green: 0.01, blue: 0.34),
          ], startPoint: .topLeading, endPoint: .bottomTrailing)
        RadialGradient(
          colors: [.red.opacity(0.8), .clear], center: .leading, startRadius: 10, endRadius: 320)
        conversionPDF.frame(width: w * 0.31, height: 250).rotationEffect(.degrees(-7)).offset(
          x: -w * 0.29, y: 6)
        ZStack {
          Circle().fill(Color.quirePurple).frame(width: 98, height: 98)
          Circle().stroke(.white, lineWidth: 8).frame(width: 77, height: 77)
          VStack(spacing: 2) {
            QuireIcon(symbol: "arrow.left.arrow.right")
            Text("72%").font(.system(size: 11, weight: .bold))
          }.foregroundStyle(Color.quirePurple).frame(width: 72, height: 72).background(
            .white, in: Circle())
        }.offset(x: -w * 0.02, y: 8)
        VStack(spacing: 14) {
          conversionChip("Lease.docx", "Word · 1.2 MB", "OnboardingDOC", .blue, true)
          conversionChip("Budget.xlsx", "Excel · 14 tables", "OnboardingXLS", .green, true)
          conversionChip("Board.pptx", "PowerPoint · 42 slides", "OnboardingPPT", .orange, false)
        }.frame(width: w * 0.34).offset(x: w * 0.26, y: 0)
        QuireLabel("4 files · 92 pages · 31 s", systemImage: "square.stack.3d.up.fill").font(
          .system(size: 11, weight: .bold)
        ).foregroundStyle(.white).padding(11).background(
          Color(red: 0.13, green: 0.08, blue: 0.40), in: Capsule()
        ).offset(y: 205)
      }.clipped()
    }
  }
  private var conversionPDF: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("PDF").font(.system(size: 9, weight: .bold)).foregroundStyle(.white).padding(5)
        .background(.red, in: RoundedRectangle(cornerRadius: 4))
      RoundedRectangle(cornerRadius: 3).fill(Color.quireInk).frame(width: 90, height: 6)
      ForEach(0..<2) { _ in RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 5)
      }
      HStack(spacing: 4) {
        ForEach(0..<3) { _ in
          RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 14)
        }
      }
      HStack(spacing: 4) {
        ForEach(0..<3) { _ in
          RoundedRectangle(cornerRadius: 3).fill(Color.quireLine.opacity(0.7)).frame(height: 13)
        }
      }
      RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(width: 90, height: 5)
      Spacer()
    }.padding(14).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      .background(.white, in: RoundedRectangle(cornerRadius: 15)).shadow(
        color: .black.opacity(0.3), radius: 18, y: 10)
  }
  private func conversionChip(
    _ title: String, _ detail: String, _ asset: String, _ color: Color, _ done: Bool
  ) -> some View {
    HStack(spacing: 9) {
      Image(asset).resizable().scaledToFit().frame(width: 39, height: 39)
      VStack(alignment: .leading, spacing: 3) {
        Text(title).font(.system(size: 11, weight: .bold))
        Text(detail).font(.system(size: 8)).foregroundStyle(Color.quireMuted)
      }
      Spacer(minLength: 0)
      QuireIcon(symbol: done ? "checkmark.circle.fill" : "circle").font(.system(size: 15))
        .foregroundStyle(done ? Color.green : Color.quirePurple.opacity(0.55))
    }.padding(10).background(.white, in: RoundedRectangle(cornerRadius: 13))
  }
  private var askArt: some View {
    GeometryReader { proxy in
      let w = proxy.size.width
      ZStack {
        LinearGradient(
          colors: [
            Color(red: 0.33, green: 0.12, blue: 0.64), Color(red: 0.04, green: 0.10, blue: 0.22),
            Color(red: 0.02, green: 0.03, blue: 0.17),
          ], startPoint: .topLeading, endPoint: .bottomTrailing)
        RadialGradient(
          colors: [Color.cyan.opacity(0.9), .clear], center: .bottomLeading, startRadius: 10,
          endRadius: 360)
        RadialGradient(
          colors: [Color.purple.opacity(0.55), .clear], center: .topTrailing, startRadius: 10,
          endRadius: 300)
        askDocument.frame(width: w * 0.43, height: 385).rotationEffect(.degrees(-5)).offset(
          x: -w * 0.19, y: 0)
        QuireIcon(symbol: "sparkles").font(.system(size: 26, weight: .semibold)).foregroundStyle(
          .white
        ).frame(width: 62, height: 62).background(
          Color.blue.gradient, in: RoundedRectangle(cornerRadius: 19)
        ).shadow(color: .blue.opacity(0.5), radius: 15, y: 8).rotationEffect(.degrees(9)).offset(
          x: w * 0.31, y: -160)
        VStack(alignment: .leading, spacing: 12) {
          HStack {
            QuireIcon(symbol: "sparkles").font(.system(size: 13, weight: .bold)).foregroundStyle(
              .white
            ).frame(width: 27, height: 27).background(
              Color.blue, in: RoundedRectangle(cornerRadius: 8))
            Text("Quire").font(.system(size: 11, weight: .bold))
            Spacer()
            Circle().fill(.green).frame(width: 6, height: 6)
            Text("On-device").font(.system(size: 8)).foregroundStyle(.white.opacity(0.55))
          }
          HStack {
            Spacer()
            Text("When must I give notice?").font(.system(size: 10, weight: .medium)).padding(9)
              .background(Color.quirePurple, in: RoundedRectangle(cornerRadius: 10))
          }
          HStack(alignment: .top, spacing: 8) {
            QuireIcon(symbol: "sparkle").foregroundStyle(.cyan)
            Text("By **Oct 1, 2027** — 60 days before the term ends.").font(.system(size: 10))
              .lineSpacing(3)
          }
          HStack {
            QuireLabel("p. 11 · §19", systemImage: "arrow.turn.down.right").font(
              .system(size: 8, weight: .bold)
            ).padding(5).background(Color.blue, in: RoundedRectangle(cornerRadius: 6))
            Text("p. 15").font(.system(size: 8)).padding(5).background(
              Color.purple.opacity(0.35), in: RoundedRectangle(cornerRadius: 6))
          }
        }.padding(14).foregroundStyle(.white).frame(width: w * 0.48).background(
          Color(red: 0.12, green: 0.12, blue: 0.15), in: RoundedRectangle(cornerRadius: 17)
        ).shadow(color: .black.opacity(0.35), radius: 18, y: 12).offset(x: w * 0.13, y: 4)
        QuireLabel("Every answer cites its page", systemImage: "checkmark.seal.fill").font(
          .system(size: 10, weight: .bold)
        ).foregroundStyle(.white).padding(10).background(.white.opacity(0.10), in: Capsule())
          .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 1)).offset(x: w * 0.13, y: 195)
      }.clipped()
    }
  }
  private var askDocument: some View {
    VStack(alignment: .leading, spacing: 9) {
      Text("PAGE 11 · §19").font(.system(size: 7, weight: .bold)).tracking(1).foregroundStyle(
        Color.quireMuted)
      RoundedRectangle(cornerRadius: 3).fill(Color.quireInk).frame(width: 125, height: 8)
      RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(width: 205, height: 5)
      RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(width: 180, height: 5)
      RoundedRectangle(cornerRadius: 5).fill(Color.blue.opacity(0.20)).frame(height: 47).overlay(
        alignment: .leading
      ) {
        HStack(spacing: 5) {
          RoundedRectangle(cornerRadius: 3).fill(Color.blue.opacity(0.45)).frame(height: 5)
          RoundedRectangle(cornerRadius: 3).fill(Color.blue.opacity(0.45)).frame(
            width: 110, height: 5)
        }.padding(8).frame(maxHeight: .infinity).background(alignment: .leading) {
          RoundedRectangle(cornerRadius: 3).fill(Color.blue).frame(width: 3)
        }
      }
      ForEach(0..<4) { i in
        RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(
          width: i == 3 ? 130 : 205, height: 5)
      }
      Spacer()
    }.padding(20).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      .background(Color(red: 0.98, green: 0.97, blue: 0.94), in: RoundedRectangle(cornerRadius: 11))
      .shadow(color: .black.opacity(0.24), radius: 20, y: 12)
  }
  private var privacyArt: some View {
    GeometryReader { proxy in
      let w = proxy.size.width
      ZStack {
        LinearGradient(
          colors: [
            Color(red: 0.025, green: 0.015, blue: 0.13), Color(red: 0.01, green: 0.16, blue: 0.24),
            Color(red: 0.03, green: 0.02, blue: 0.16),
          ], startPoint: .topLeading, endPoint: .bottomTrailing)
        RadialGradient(
          colors: [Color.cyan.opacity(0.9), .clear], center: .center, startRadius: 5, endRadius: 360
        )
        RoundedRectangle(cornerRadius: 15).fill(.white.opacity(0.60)).frame(
          width: w * 0.68, height: 220
        ).rotationEffect(.degrees(-12)).offset(x: -w * 0.07, y: 8)
        RoundedRectangle(cornerRadius: 15).fill(Color.cyan.opacity(0.30)).frame(
          width: w * 0.68, height: 220
        ).rotationEffect(.degrees(10)).offset(x: w * 0.12, y: 4)
        VStack(alignment: .leading, spacing: 14) {
          HStack(spacing: 12) {
            QuireIcon(symbol: "lock.fill").font(.system(size: 20, weight: .semibold))
              .foregroundStyle(.white).frame(width: 50, height: 50).background(
                LinearGradient(
                  colors: [.green, Color(red: 0.04, green: 0.42, blue: 0.28)],
                  startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 13)
              ).shadow(color: .green.opacity(0.25), radius: 8, y: 5)
            VStack(alignment: .leading, spacing: 4) {
              Text("Harbor St. Lease.pdf").font(.system(size: 12, weight: .bold))
              Text("Encrypted · stays on this Mac").font(.system(size: 9)).foregroundStyle(
                Color.quireMuted)
            }
          }
          VStack(spacing: 0) {
            privacyRow("Processing", "On-device", "cpu", .green)
            Divider()
            privacyRow("Cloud models", "Ask first", "cloud", .blue)
            Divider()
            privacyRow("Training on your files", "Never", "brain", .purple)
          }.padding(.horizontal, 10).background(
            Color(red: 0.97, green: 0.96, blue: 0.94), in: RoundedRectangle(cornerRadius: 12))
        }.padding(18).frame(width: w * 0.53).background(
          .white, in: RoundedRectangle(cornerRadius: 19)
        ).shadow(color: .black.opacity(0.25), radius: 25, y: 12).offset(y: 5)
        QuireLabel("No account needed", systemImage: "person.crop.circle.badge.checkmark").font(
          .system(size: 10, weight: .bold)
        ).foregroundStyle(Color.quireInk).padding(10).background(.white, in: Capsule()).offset(
          x: -w * 0.20, y: -155)
        QuireLabel("Data Not Collected", systemImage: "checkmark.shield.fill").font(
          .system(size: 10, weight: .bold)
        ).foregroundStyle(.white).padding(11).background(
          Color(red: 0.02, green: 0.38, blue: 0.24), in: Capsule()
        ).offset(x: w * 0.14, y: 205)
      }.clipped()
    }
  }
  private func privacyRow(_ title: String, _ value: String, _ icon: String, _ color: Color)
    -> some View
  {
    HStack(spacing: 8) {
      QuireIcon(symbol: icon).font(.system(size: 10)).foregroundStyle(color)
      Text(title).font(.system(size: 10))
      Spacer()
      Text(value).font(.system(size: 9, weight: .bold)).foregroundStyle(color).padding(
        .horizontal, 8
      ).padding(.vertical, 4).background(color.opacity(0.10), in: Capsule())
    }.padding(.vertical, 10)
  }
  private func paper(title: String) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      Text(title).font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(
        Color.quireMuted)
      Text("7. Term and Renewal").font(.system(size: 18, weight: .bold, design: .serif))
      ForEach(0..<8) { index in
        RoundedRectangle(cornerRadius: 3).fill(
          index == 2 ? Color.yellow.opacity(0.65) : Color.quireLine
        ).frame(width: index == 7 ? 150 : 225, height: index == 2 ? 15 : 6)
      }
    }.padding(25).frame(width: 275, height: 360).background(
      .white, in: RoundedRectangle(cornerRadius: 12)
    ).shadow(radius: 20)
  }
  private func miniDocument(color: Color) -> some View {
    RoundedRectangle(cornerRadius: 18).fill(.white).frame(width: 170, height: 230).overlay(
      VStack(alignment: .leading, spacing: 12) {
        RoundedRectangle(cornerRadius: 4).fill(color.opacity(0.17)).frame(height: 65)
        ForEach(0..<5) { _ in
          RoundedRectangle(cornerRadius: 3).fill(Color.quireLine).frame(height: 5)
        }
      }.padding(16)
    ).shadow(radius: 18)
  }
  private func fileChip(_ title: String, _ symbol: String, _ color: Color) -> some View {
    HStack {
      QuireIcon(symbol: symbol).foregroundStyle(color).frame(width: 36, height: 36).background(
        color.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))
      Text(title).font(.system(size: 12, weight: .bold))
      QuireIcon(symbol: "checkmark.circle.fill").foregroundStyle(.green)
    }.padding(9).background(.white, in: RoundedRectangle(cornerRadius: 14))
  }
}

struct WelcomeArtworkPreview: PreviewProvider {
  static var previews: some View { OnboardingArtwork(step: 0).frame(width: 650, height: 790) }
}
struct EditArtworkPreview: PreviewProvider {
  static var previews: some View { OnboardingArtwork(step: 1).frame(width: 650, height: 790) }
}
struct ConvertArtworkPreview: PreviewProvider {
  static var previews: some View { OnboardingArtwork(step: 2).frame(width: 650, height: 790) }
}
struct AIArtworkPreview: PreviewProvider {
  static var previews: some View { OnboardingArtwork(step: 3).frame(width: 650, height: 790) }
}
struct PrivacyArtworkPreview: PreviewProvider {
  static var previews: some View { OnboardingArtwork(step: 4).frame(width: 650, height: 790) }
}
