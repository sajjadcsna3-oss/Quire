import SwiftUI

extension Color {
  static let quirePurple = Color(red: 0.25, green: 0.19, blue: 0.91)
  static let quireInk = Color(red: 0.13, green: 0.13, blue: 0.14)
  static let quireMuted = Color(red: 0.49, green: 0.47, blue: 0.44)
  static let quireCanvas = Color(red: 0.980, green: 0.976, blue: 0.965)
  static let quireSidebar = Color(red: 0.929, green: 0.922, blue: 0.898)
  static let quireLine = Color(red: 0.90, green: 0.89, blue: 0.87)
}

struct BrandMark: View {
  var size: CGFloat = 30
  var body: some View {
    RoundedRectangle(cornerRadius: size * 0.28).fill(
      LinearGradient(
        colors: [.quirePurple, Color(red: 0.20, green: 0.17, blue: 0.68)], startPoint: .topLeading,
        endPoint: .bottomTrailing)
    )
    .frame(width: size, height: size)
    .overlay(QuireIcon(symbol: "doc.fill")
    .font(.system(size: size * 0.48, weight: .semibold))
    .foregroundStyle(.white))
  }
}

struct SectionHeading: View {
  let title: String
  var trailing: String? = nil
  var body: some View {
    HStack {
      Text(title)
            .font(.system(size: 16, weight: .bold))
      Spacer()
      if let trailing {
        Text(trailing)
              .font(.system(size: 12, weight: .medium))
              .foregroundStyle(Color.quirePurple)
      }
    }
  }
}

struct PrimaryButton: View {
  let title: String
  var symbol: String? = nil
  var action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack(spacing: 7) {
        if let symbol { QuireIcon(symbol: symbol) }
        Text(title)
      }
    .font(.system(size: 13, weight: .semibold))
    .foregroundStyle(.white)
    .padding(.horizontal, 16)
    .padding(.vertical, 10)
    .background(Color.quirePurple, in: RoundedRectangle(cornerRadius: 9))
    }
    .buttonStyle(QuireButtonStyle())
  }
}

struct DocumentGlyph: View {
  var kind: String
  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 8)
            .fill(.white)
            .frame(width: 38, height: 44)
            .overlay(RoundedRectangle(cornerRadius: 8)
            .stroke(Color.quireLine, lineWidth: 1))
      VStack(spacing: 2) {
        QuireIcon(symbol: "doc.fill")
              .font(.system(size: 17))
        Text(kind == "Invoice" ? "XLS" : "PDF")
              .font(.system(size: 7, weight: .bold))
      }
      .foregroundStyle(kind == "Invoice" ? Color.green : Color.red)
    }
  }
}

struct TagPill: View {
  let title: String
  var active = false
  var body: some View {
    Text(title).font(.system(size: 11)).padding(.horizontal, 10).padding(.vertical, 3).background(
      active ? Color.quireInk : Color(red: 0.93, green: 0.92, blue: 0.90), in: Capsule()
    ).foregroundStyle(active ? Color.white : Color.quireInk)
  }
}

struct DesignComponentsPreview: PreviewProvider {
  static var previews: some View {
    HStack {
      BrandMark()
      SectionHeading(title: "Documents")
      PrimaryButton(title: "Open", action: {})
      DocumentGlyph(kind: "PDF")
      TagPill(title: "Contract", active: true)
    }.padding()
  }
}
