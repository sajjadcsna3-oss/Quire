import SwiftUI

/// Semantic bridge from the symbols used by the UI to the bundled Quire SVG icon catalog.
struct QuireIcon: View {
  let symbol: String
  var body: some View {
    Image(Self.assets[symbol] ?? symbol)
      .renderingMode(.template)
      .resizable()
      .scaledToFit()
      .frame(width: 16, height: 16)
  }

  static let assets: [String: String] = [
    "square": "checkbox", "checkmark.square.fill": "checked",
    "largecircle.fill.circle": "radio-selected",
    "circle": "radio", "circle.dashed": "radio", "book.closed.fill": "book", "bolt.fill": "bolt",
    "graduationcap": "cap", "cpu.fill": "chip", "cursorarrow": "cursor", "plus.circle.fill": "plus",
    "square.stack.3d.up.fill": "icon_merge_filled", "doc.badge.plus": "doc",
    "doc.text.magnifyingglass": "search",
    "house.fill": "home", "star": "star", "star.fill": "star-selected",
    "sparkles": "sparkle", "sparkle": "sparkle", "book.closed": "book", "books.vertical": "book",
    "arrow.left.arrow.right": "icon_convert", "square.stack.3d.up": "merge",
    "arrow.down.right.and.arrow.up.left": "icon_compress",
    "folder": "icon_folder", "viewfinder": "icon_ocr", "signature": "icon_signature_tool",
    "magnifyingglass": "search", "plus": "plus",
    "doc.fill": "doc", "doc.text.fill": "doc", "doc.text": "doc", "tablecells": "sheet",
    "rectangle.on.rectangle": "slides", "calendar": "calendar", "dollarsign": "money",
    "bell": "bell",
    "gearshape": "gear", "gearshape.fill": "gear", "lock.fill": "lock", "cloud": "cloud",
    "brain": "brain",
    "text.bubble": "comment", "textformat": "type", "pencil.tip.crop.circle": "edit",
    "highlighter": "edit",
    "underline": "underline", "eraser": "eraser", "checkmark.circle.fill": "icon_done",
    "checkmark.seal.fill": "check",
    "exclamationmark.triangle.fill": "warning", "square.on.2": "duplicate", "airplane": "airplane",
    "crown.fill": "crown", "xmark": "close", "chevron.left": "back", "chevron.right": "next",
    "rectangle.portrait": "pages", "eye": "eye", "person.crop.circle": "account",
    "rotate.left": "rotate",
    "arrow.up.left.and.arrow.down.right": "extract", "cpu": "chip",
    "person.crop.circle.badge.checkmark": "account",
    "checkmark.shield.fill": "check", "doc.on.doc": "pages", "arrow.turn.down.right": "next",
  ]
}

struct QuireLabel: View {
  let title: String
  let systemImage: String
  init(_ title: String, systemImage: String) {
    self.title = title
    self.systemImage = systemImage
  }
  var body: some View {
    Label {
      Text(title)
    } icon: {
      QuireIcon(symbol: systemImage)
    }
  }
}
