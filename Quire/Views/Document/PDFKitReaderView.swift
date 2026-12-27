import PDFKit
import SwiftUI

struct PDFKitReaderView: NSViewRepresentable {
  let url: URL
  @Binding var pageIndex: Int
  @Binding var zoom: CGFloat
  var nightMode = false
  var editing: PDFEditingSession? = nil

  func makeCoordinator() -> Coordinator { Coordinator(self) }
  final class Coordinator {
    var parent: PDFKitReaderView
    var observations: [NSObjectProtocol] = []
    var updating = false
    init(_ parent: PDFKitReaderView) { self.parent = parent }
    deinit { observations.forEach(NotificationCenter.default.removeObserver) }
    func observe(_ view: PDFView) {
      observations.append(
        NotificationCenter.default.addObserver(
          forName: .PDFViewPageChanged, object: view, queue: .main
        ) { [weak self, weak view] _ in
          guard let self, !self.updating, let view, let page = view.currentPage,
            let document = view.document
          else { return }
          let number = document.index(for: page) + 1
          DispatchQueue.main.async { self.parent.pageIndex = number }
        })
    }
  }

  func makeNSView(context: Context) -> PDFView {
    let view = PDFView()
    editing?.view = view
    view.document = editing?.document ?? PDFDocument(url: url)
    view.autoScales = false
    view.displayMode = .singlePageContinuous
    view.displayDirection = .vertical
    view.scaleFactor = zoom
    view.minScaleFactor = 0.4
    view.maxScaleFactor = 3
    context.coordinator.observe(view)
    view.backgroundColor =
      nightMode
      ? NSColor(calibratedWhite: 0.08, alpha: 1)
      : NSColor(calibratedRed: 0.91, green: 0.90, blue: 0.87, alpha: 1)
    return view
  }

  func updateNSView(_ view: PDFView, context: Context) {
    context.coordinator.parent = self
    context.coordinator.updating = true
    defer { context.coordinator.updating = false }
    editing?.view = view
    if let edited = editing?.document, view.document !== edited { view.document = edited }
    guard let document = view.document else { return }
    let target = max(0, min(pageIndex - 1, document.pageCount - 1))
    let currentIndex = view.currentPage.map { document.index(for: $0) } ?? NSNotFound
    if currentIndex != target, let page = document.page(at: target) { view.go(to: page) }
    if abs(view.scaleFactor - zoom) > 0.01 { view.scaleFactor = zoom }
    view.backgroundColor =
      nightMode
      ? NSColor(calibratedWhite: 0.08, alpha: 1)
      : NSColor(calibratedRed: 0.91, green: 0.90, blue: 0.87, alpha: 1)
    view.wantsLayer = true
    view.layer?.filters = nightMode ? ["colorInvert"] : nil
  }
}

struct PDFKitReaderPreview: PreviewProvider {
  static var previews: some View {
    PDFKitReaderView(
      url: URL(fileURLWithPath: "/tmp/sample.pdf"), pageIndex: .constant(1), zoom: .constant(1)
    ).frame(width: 800, height: 600)
  }
}
