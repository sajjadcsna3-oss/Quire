import SwiftUI

struct SearchView: View {
  @EnvironmentObject private var state: AppState
  @State private var filter = "All"
  private let filters = ["All", "Favorites", "Contract", "Invoice", "Research", "Travel"]
  private var results: [DocumentRecord] {
    let query = state.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    let matches = SearchViewModel().matches(state.documents, query: query)
    if filter == "Favorites" { return matches.filter(\.isFavorite) }
    if filter == "All" { return matches }
    return matches.filter { $0.kind == filter }
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 17) {
      HStack(spacing: 8) {
        Text(
          "Results for \u{201c}\(state.searchText.trimmingCharacters(in: .whitespacesAndNewlines))\u{201d}"
        ).font(.system(size: 15, weight: .bold))
        ForEach(filters, id: \.self) { item in
          Button {
            filter = item
          } label: {
            TagPill(title: item, active: filter == item)
          }.buttonStyle(QuireButtonStyle())
        }
        Spacer()
        Text("\(results.count) \(results.count == 1 ? "result" : "results")").font(
          .system(size: 11)
        ).foregroundStyle(Color.quireMuted)
      }
      if results.isEmpty {
        ContentUnavailableView {
          QuireLabel("No results", systemImage: "magnifyingglass")
        } description: {
          Text("Try a document name, tag, type, or text from inside a PDF.")
        }
      } else {
        DocumentTable(documents: results)
      }
      Spacer()
    }.padding(24)
  }
}

struct SearchResultsPreview: PreviewProvider {
  static var previews: some View {
    SearchView().environmentObject(AppState()).frame(width: 1000, height: 700)
  }
}
