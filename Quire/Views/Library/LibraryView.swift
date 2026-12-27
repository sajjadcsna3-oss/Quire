import SwiftUI

struct LibraryView: View {
  @EnvironmentObject private var state: AppState
  var openOnly = false
  private let filters = ["All", "Favorites", "Contract", "Invoice", "Research", "Travel"]
  @State private var activeFilter = "All"
  var documents: [DocumentRecord] {
    let source =
      openOnly ? state.documents.filter { state.openDocumentIDs.contains($0.id) } : state.documents
    let query = state.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    let base = query.isEmpty ? source : SearchViewModel().matches(source, query: query)
    if activeFilter == "All" { return base }
    if activeFilter == "Favorites" { return base.filter(\.isFavorite) }
    return base.filter { $0.kind == activeFilter }
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      if !state.searchText.isEmpty {
        Text("Results for ‘\(state.searchText)’").font(.system(size: 15, weight: .bold))
      } else {
        HStack {
          Text("All Documents").font(.system(size: 15, weight: .bold))
          ForEach(filters, id: \.self) { item in
            Button {
              activeFilter = item
            } label: {
              TagPill(title: item, active: activeFilter == item)
            }.buttonStyle(QuireButtonStyle())
          }
        }
      }
      DocumentTable(documents: documents)
      if documents.isEmpty {
        ContentUnavailableView {
          QuireLabel("No documents found", systemImage: "doc.text.magnifyingglass")
        } description: {
          Text("Try another search or open a PDF from your Mac.")
        }
      }
      Spacer()
    }.padding(24)
      .onAppear {
        if state.selection == .invoices {
          activeFilter = "Invoice"
        } else if state.selection == .favorites {
          activeFilter = "Favorites"
        } else if !openOnly {
          activeFilter = "All"
        }
      }
      .onChange(of: state.selection) { _, selection in
        activeFilter =
          selection == .favorites ? "Favorites" : selection == .invoices ? "Invoice" : "All"
      }
  }
}

struct LibraryPreview: PreviewProvider {
  static var previews: some View {
    LibraryView().environmentObject(AppState()).frame(width: 1000, height: 700)
  }
}
struct OpenDocumentsPreview: PreviewProvider {
  static var previews: some View {
    LibraryView(openOnly: true).environmentObject(AppState()).frame(width: 1000, height: 700)
  }
}
