import SwiftUI

struct MainShellView: View {
  @EnvironmentObject private var state: AppState
  @FocusState private var searchFocused: Bool
  var body: some View {
    HStack(spacing: 0) {
      if state.selectedDocument == nil { SidebarView().frame(width: 212) }
      VStack(spacing: 0) {
        if let document = state.selectedDocument {
          DocumentViewerView(document: document).id(document.id)
        } else if let project = state.activeProject {
          ProjectView(project: project)
        } else {
          if !state.selection.isTool { topBar }
          Group {
            if !state.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
              SearchView()
            } else {
              switch state.selection {
              case .home: HomeView()
              case .allDocuments: LibraryView()
              case .favorites, .invoices: LibraryView()
              case .workspace: WorkspaceView()
              case .openDocuments: LibraryView(openOnly: true)
              case .convert, .merge, .compress, .ocr: ToolCenterView()
              }
            }
          }
          .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
      }
      .background(Color.quireCanvas)
    }
    .background(Color.quireCanvas)
    .alert(
      "Open Document",
      isPresented: Binding(
        get: { state.documentError != nil }, set: { if !$0 { state.documentError = nil } })
    ) {
      Button("OK") { state.documentError = nil }
    } message: {
      Text(state.documentError ?? "")
    }
    .sheet(isPresented: $state.showingPreferences) {
      PreferencesView()
            .frame(width: 504)
            .fixedSize(horizontal: false, vertical: true)
    }
    .sheet(isPresented: $state.showingPremium) { PremiumView()
    .frame(width: 700, height: 490) }
  }
  private var topBar: some View {
    HStack {
      if state.selection == .workspace { QuireIcon(symbol: "sparkles")
          .foregroundStyle(Color.blue) }
      Text(state.selection.rawValue)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(
        Color.quireInk)
      if state.selection == .workspace {
        Text("Organized automatically · on this Mac")
              .font(.system(size: 11))
              .foregroundStyle(Color.quireMuted)
      }
      Spacer()
      if state.selection != .workspace {
        HStack(spacing: 8) {
          QuireIcon(symbol: "magnifyingglass")
                .foregroundStyle(Color.quireMuted)
          TextField("Search documents and their text", text: $state.searchText)
                .textFieldStyle(.plain)
                .focused($searchFocused)
                .frame(width: 240)
          Button("⌘K") { searchFocused = true }
                .buttonStyle(QuireButtonStyle())
                
                .keyboardShortcut("k")
                .font(.system(size: 10))
                .foregroundStyle(Color.quireMuted)
                .padding(4).background(
            .white, in: RoundedRectangle(cornerRadius: 4))
        }
        .padding(8)
        .background(Color(red: 0.95, green: 0.94, blue: 0.92), in: RoundedRectangle(cornerRadius: 8))
        PrimaryButton(title: "Open…", symbol: "plus") { state.importFiles() }
      }
    }
    .padding(.horizontal, 22)
    .frame(height: 52)
    .background(Color.quireCanvas)
    .overlay(alignment: .bottom) { Rectangle()
    .fill(Color.quireLine).frame(height: 1)
    }
  }
}

struct MainShellPreview: PreviewProvider {
  static var previews: some View { MainShellView()
      .environmentObject(AppState())
  }
}
