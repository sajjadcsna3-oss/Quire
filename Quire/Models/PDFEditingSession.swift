import Combine
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

final class PDFEditingSession: ObservableObject {
  weak var view: PDFView?
  @Published var document: PDFDocument?
  var ink = NSColor.systemYellow
  @Published var message: String?
  func annotate(_ tool: String) {
    guard let view, let page = view.currentPage else { return }
    if tool == "highlighter" || tool == "underline" {
      guard let selection = view.currentSelection else {
        message = "Select text in the PDF first."
        return
      }
      for line in selection.selectionsByLine() {
        for page in line.pages {
          let annotation = PDFAnnotation(
            bounds: line.bounds(for: page), forType: tool == "underline" ? .underline : .highlight,
            withProperties: nil)
          annotation.color = ink
          page.addAnnotation(annotation)
        }
      }
    } else if tool == "eraser" {
      guard let annotation = page.annotations.last else { return }
      page.removeAnnotation(annotation)
    } else {
      let alert = NSAlert()
      alert.messageText = tool == "signature" ? "Add your signature" : "Add text or comment"
      alert.informativeText =
        "The text will be placed near the center of the current page. Export a copy to save changes."
      let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 28))
      alert.accessoryView = field
      alert.addButton(withTitle: "Add")
      alert.addButton(withTitle: "Cancel")
      guard alert.runModal() == .alertFirstButtonReturn, !field.stringValue.isEmpty else { return }
      let bounds = page.bounds(for: .mediaBox)
      let annotation = PDFAnnotation(
        bounds: CGRect(x: bounds.midX - 120, y: bounds.midY, width: 240, height: 50),
        forType: .freeText, withProperties: nil)
      annotation.contents = field.stringValue
      annotation.font =
        tool == "signature"
        ? NSFont(name: "Snell Roundhand", size: 24) ?? .systemFont(ofSize: 24)
        : .systemFont(ofSize: 16)
      annotation.color = .clear
      annotation.fontColor = .systemIndigo
      page.addAnnotation(annotation)
    }
  }
  func export(_ selected: PDFDocument? = nil, name: String = "Edited Document.pdf") {
    guard let document = selected ?? document else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [.pdf]
    panel.nameFieldStringValue = name
    guard panel.runModal() == .OK, let url = panel.url else { return }
    if !document.write(to: url) { message = "The edited PDF could not be saved." }
  }
}
