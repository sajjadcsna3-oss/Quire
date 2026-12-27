import Combine
import PDFKit
import SwiftUI

struct PagesView: View {
  let document: PDFDocument
  @Binding var currentPage: Int
  @ObservedObject var session: PDFEditingSession
  @State private var selected = IndexSet()
  @State private var revision = 0

  var body: some View {
    VStack(spacing: 0) {
      HStack {
        Text("\(selected.count) selected")
        Button("Rotate") { change { $0.rotation = ($0.rotation + 90) % 360 } }
        Button("Extract") { extract() }
        Button("Duplicate") {
          for i in selected.reversed() {
            if let copy = document.page(at: i)?.copy() as? PDFPage {
              document.insert(copy, at: i + 1)
            }
          }
          refresh()
        }
        Button("Delete", role: .destructive) {
          for i in selected.reversed() { document.removePage(at: i) }
          refresh()
        }.disabled(selected.count == document.pageCount)
        Spacer()
        Text("Click to select · ⌘-click for several")
      }.disabled(selected.isEmpty).font(.caption).padding(10)
      ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 16)], spacing: 18) {
          ForEach(0..<document.pageCount, id: \.self) { i in
            if let page = document.page(at: i) {
              Button {
                if NSEvent.modifierFlags.contains(.command) {
                  if selected.contains(i) { selected.remove(i) } else { selected.insert(i) }
                } else {
                  selected = IndexSet(integer: i)
                }
                currentPage = i + 1
              } label: {
                VStack {
                  Image(nsImage: page.thumbnail(of: CGSize(width: 140, height: 165), for: .cropBox))
                    .resizable().scaledToFit().frame(height: 145)
                    .border(selected.contains(i) ? Color.quirePurple : .clear, width: 2)
                  Text("\(i+1)").font(.caption)
                }
              }.buttonStyle(QuireButtonStyle())
            }
          }
        }.id(revision).padding(18)
      }
    }
  }

  private func change(_ operation: (PDFPage) -> Void) {
    for i in selected { if let page = document.page(at: i) { operation(page) } }
    revision += 1
  }

  private func refresh() {
    selected.removeAll()
    currentPage = min(currentPage, document.pageCount)
    revision += 1
    session.objectWillChange.send()
  }

  private func extract() {
    let result = PDFDocument()
    for i in selected {
      if let copy = document.page(at: i)?.copy() as? PDFPage {
        result.insert(copy, at: result.pageCount)
      }
    }
    session.export(result, name: "Extracted Pages.pdf")
  }
}
