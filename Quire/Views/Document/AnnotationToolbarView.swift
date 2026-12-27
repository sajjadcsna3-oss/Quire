import SwiftUI

struct AnnotationToolbarView: View {
  var onAction: (String) -> Void = { _ in }
  var onColor: (Color) -> Void = { _ in }

  @State private var ink = Color.yellow
  @State private var selected = "highlighter"

  var body: some View {
    HStack(spacing: 16) {
      ForEach(
        ["highlighter", "underline", "text.bubble", "textformat", "signature", "eraser"],
        id: \.self
      ) { icon in
        Button {
          selected = icon
          onAction(icon)
        } label: {
          QuireIcon(symbol: icon)
            .font(.system(size: 13))
            .foregroundStyle(selected == icon ? Color.quirePurple : Color.quireInk)
            .padding(7)
            .background(
              selected == icon ? Color.quirePurple.opacity(0.1) : .clear,
              in: RoundedRectangle(cornerRadius: 7)
            )
        }
        .buttonStyle(QuireButtonStyle())
      }

      Rectangle()
        .fill(Color.quireLine)
        .frame(width: 1, height: 20)

      ForEach([Color.yellow, Color.mint, Color.pink, Color.blue], id: \.self) { color in
        Button {
          ink = color
          onColor(color)
        } label: {
          Circle()
            .fill(color)
            .frame(width: 16, height: 16)
            .overlay {
              Circle()
                .stroke(
                  ink == color ? Color.quirePurple : Color.quireLine,
                  lineWidth: 1.5
                )
            }
        }
        .buttonStyle(QuireButtonStyle())
      }

      Spacer()

      Text("Select PDF text, then choose a tool")
        .font(.system(size: 10))
        .foregroundStyle(Color.quireMuted)

      Spacer()
    }
    .padding(.horizontal, 18)
    .frame(height: 40)
    .background(Color.white)
    .overlay(alignment: .bottom) {
      Rectangle()
        .fill(Color.quireLine)
        .frame(height: 1)
    }
  }
}

struct AnnotationToolbarPreview: PreviewProvider {
  static var previews: some View {
    AnnotationToolbarView()
      .frame(width: 900)
  }
}
