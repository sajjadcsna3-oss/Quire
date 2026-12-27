import SwiftUI

struct SidebarView: View {
  @EnvironmentObject private var state: AppState
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Color.clear.frame(height: 18)
      ScrollView {
        VStack(alignment: .leading, spacing: 4) {
          label("Library")
          ForEach([SidebarDestination.home, .favorites, .workspace, .openDocuments]) { item in
            navRow(item)
          }
          label("Tools").padding(.top, 13)
          ForEach([SidebarDestination.convert, .merge, .compress, .ocr]) { item in navRow(item) }
        }.padding(.horizontal, 9).padding(.top, 14)
      }
      Spacer(minLength: 10)

      Button {
        state.showingPremium = true
      } label: {
        VStack(alignment: .leading, spacing: 7) {
          QuireLabel("Quire Premium", systemImage: "crown.fill").font(
            .system(size: 12, weight: .bold))
          Text("2 of 3 free conversions left today.").font(.system(size: 10)).foregroundStyle(
            Color.quireMuted)
          ProgressView(value: 0.66).tint(Color.quirePurple)
          Text("Try 7 days free").font(.system(size: 10, weight: .semibold)).foregroundStyle(.white)
            .frame(maxWidth: .infinity).padding(6).background(
              Color.quirePurple, in: RoundedRectangle(cornerRadius: 6))
        }.padding(11).background(.white, in: RoundedRectangle(cornerRadius: 10)).overlay(
          RoundedRectangle(cornerRadius: 10).stroke(Color.quireLine, lineWidth: 0.7))
      }.buttonStyle(QuireButtonStyle()).padding(.horizontal, 9).padding(.bottom, 12)
      Button {
        state.showingPreferences = true
      } label: {
        HStack {
          QuireIcon(symbol: "gearshape")
          Text("Preferences")
          Spacer()
          Text("⌘,")
        }.font(.system(size: 11)).foregroundStyle(Color.quireMuted).padding(.horizontal, 17)
          .padding(.bottom, 17)
      }.buttonStyle(QuireButtonStyle())
    }.background(Color.quireSidebar).overlay(alignment: .trailing) {
      Rectangle().fill(Color.quireLine).frame(width: 1)
    }
  }
  private func label(_ text: String) -> some View {
    Text(text).font(.system(size: 10, weight: .medium)).foregroundStyle(Color.quireMuted).padding(
      .horizontal, 5
    ).padding(.bottom, 5).padding(.top, 4)
  }
  private func navRow(_ item: SidebarDestination) -> some View {
    Button {
      state.navigate(item)
    } label: {
      HStack(spacing: 10) {
        QuireIcon(
          symbol: item == .home && state.selection == item
            ? "icon_home_selected"
            : item == .favorites && state.selection == item ? "star.fill" : item.symbol
        ).foregroundStyle(Color.quirePurple).frame(width: 14)
        Text(item.rawValue)
        Spacer()
        if item == .favorites {
          Text("\(state.documents.filter(\.isFavorite).count)").foregroundStyle(Color.quireMuted)
        }
        if item == .openDocuments {
          Text("\(state.openDocumentIDs.count)").foregroundStyle(Color.quireMuted)
        }
      }.font(.system(size: 12)).foregroundStyle(
        state.selection == item ? Color.quirePurple : Color.quireInk
      ).padding(.horizontal, 10).frame(height: 26).background(
        state.selection == item ? Color.quirePurple.opacity(0.11) : .clear,
        in: RoundedRectangle(cornerRadius: 6)
      ).contentShape(Rectangle())
    }.buttonStyle(QuireButtonStyle())
  }
}

struct SidebarPreview: PreviewProvider {
  static var previews: some View { SidebarView().environmentObject(AppState()).frame(height: 760) }
}
