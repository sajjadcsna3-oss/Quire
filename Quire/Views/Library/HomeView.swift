import SwiftUI

struct HomeView: View {
  @EnvironmentObject private var state: AppState
  @State private var documentFilter = "All"
  private let actions: [(String, String, String, Color)] = [
    ("Convert", "Word, Excel, Slides", "arrow.left.arrow.right", .blue),
    ("Merge", "Combine files", "square.stack.3d.up", .purple),
    ("Compress", "Shrink for email", "arrow.down.right.and.arrow.up.left", .green),
    ("OCR", "Make scans searchable", "viewfinder", .orange),
    ("Sign", "Fill & sign a PDF", "signature", .pink),
    ("Ask Quire", "⌘J on any file", "sparkles", .indigo),
  ]
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 24) {
        VStack(alignment: .leading, spacing: 5) {
          Text(
            "Good \(greeting), \(NSFullUserName().split(separator: " ").first.map(String.init) ?? NSUserName())"
          ).font(.system(size: 26, weight: .bold))
          Text(
            "\(state.documents.count) documents in your library · \(state.projects.filter { $0.archived != true }.count) active projects"
          ).font(.system(size: 13)).foregroundStyle(Color.quireMuted)
        }
        LazyVGrid(
          columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10
        ) {
          ForEach(actions, id: \.0) { action in
            Button {
              handle(action.0)
            } label: {
              VStack(alignment: .leading, spacing: 9) {
                QuireIcon(symbol: action.2)
                      .font(.system(size: 17, weight: .semibold))
                  .foregroundStyle(action.3).frame(width: 36, height: 36).background(
                    action.3.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))
                Text(action.0).font(.system(size: 12, weight: .bold))
                Text(action.1).font(.system(size: 10)).foregroundStyle(Color.quireMuted)
              }.frame(maxWidth: .infinity, alignment: .leading).padding(12).background(
                action.0 == "Ask Quire" ? Color(red: 0.11, green: 0.09, blue: 0.39) : .white,
                in: RoundedRectangle(cornerRadius: 12)
              ).foregroundStyle(action.0 == "Ask Quire" ? .white : Color.quireInk)
            }.buttonStyle(QuireButtonStyle())
          }
        }
        HStack {
          Text("Jump back in").font(.system(size: 16, weight: .bold))
          Spacer()
          Button("See all") { state.selection = .allDocuments }.font(
            .system(size: 11, weight: .medium)
          ).foregroundStyle(Color.quirePurple).buttonStyle(QuireButtonStyle())
        }
        LazyVGrid(
          columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 5), spacing: 12
        ) {
          ForEach(state.recentDocuments.prefix(5)) { doc in
            Button {
              state.open(doc)
            } label: {
              DocumentCard(document: doc)
            }.buttonStyle(QuireButtonStyle())
          }
        }
        HStack(spacing: 8) {
          Text("All Documents").font(.system(size: 15, weight: .bold)).padding(.trailing, 4)
          ForEach(["All", "Favorites", "Contract", "Invoice", "Research", "Travel"], id: \.self) {
            filter in
            Button {
              documentFilter = filter
            } label: {
              TagPill(title: filter, active: documentFilter == filter)
            }.buttonStyle(QuireButtonStyle())
          }
        }
        DocumentTable(documents: filteredDocuments)
      }.padding(32)
    }
  }
  private var greeting: String {
    switch Calendar.current.component(.hour, from: Date()) {
    case 0..<12: "morning"
    case 12..<18: "afternoon"
    default: "evening"
    }
  }

  private var filteredDocuments: [DocumentRecord] {
    switch documentFilter {
    case "Favorites": state.documents.filter(\.isFavorite)
    case "All": state.documents
    default: state.documents.filter { $0.kind == documentFilter }
    }
  }

  private func handle(_ action: String) {
    switch action {
    case "Ask Quire": state.openForAction(ask: true)
    case "Sign": state.openForAction(mode: "Annotate")
    case "Convert":
      state.selectedTool = .convert
      state.selection = .convert
    case "Merge": state.navigate(.merge)
    case "Compress": state.navigate(.compress)
    case "OCR": state.navigate(.ocr)
    default: break
    }
  }
}

struct HomePreview: PreviewProvider {
  static var previews: some View {
    HomeView().environmentObject(AppState()).frame(width: 1000, height: 700)
  }
}
