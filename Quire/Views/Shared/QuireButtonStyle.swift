import SwiftUI

struct QuireButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .contentShape(Rectangle())
      .opacity(configuration.isPressed ? 0.72 : 1)
      .modifier(ButtonHover())
  }

  private struct ButtonHover: ViewModifier {
    @State private var hovered = false
    @Environment(\.isEnabled) private var enabled
    func body(content: Content) -> some View {
      content
        .background(hovered && enabled ? Color.primary.opacity(0.05) : .clear)
        .onHover { inside in
          hovered = inside
          if inside && enabled { NSCursor.pointingHand.set() } else { NSCursor.arrow.set() }
        }
    }
  }
}
