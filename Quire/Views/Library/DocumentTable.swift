import SwiftUI

struct DocumentCard: View {
  let document: DocumentRecord
  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      ZStack {
        RoundedRectangle(cornerRadius: 12).fill(Color(red: 0.93, green: 0.92, blue: 0.89))
        RoundedRectangle(cornerRadius: 5).fill(.white).frame(width: 134, height: 175).shadow(
          color: .black.opacity(0.10), radius: 6, y: 3
        ).overlay(alignment: .top) {
          VStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 2).fill(kindColor.opacity(0.14)).frame(height: 22)
            ForEach(0..<4) { i in
              RoundedRectangle(cornerRadius: 2).fill(Color.quireLine).frame(height: 4).padding(
                .trailing, i == 3 ? 25 : 0)
            }
          }.padding(11)
        }
      }.frame(height: 160, alignment: .top).clipped()
      Text(document.title).font(.system(size: 11, weight: .semibold)).lineLimit(1).foregroundStyle(
        Color.quireInk)
      HStack(spacing: 7) {
        Text(document.kind).font(.system(size: 10, weight: .medium)).foregroundStyle(kindColor)
          .padding(.horizontal, 9).padding(.vertical, 4).background(
            kindColor.opacity(0.12), in: Capsule())
        Text(document.modified).font(.system(size: 9)).foregroundStyle(Color.quireMuted)
      }
    }
  }

  private var kindColor: Color {
    switch document.kind {
    case "Contract": Color(red: 0.30, green: 0.25, blue: 0.92)
    case "Presentation": Color(red: 0.20, green: 0.43, blue: 0.96)
    case "Invoice": Color(red: 0.12, green: 0.58, blue: 0.38)
    case "Research": Color(red: 0.73, green: 0.43, blue: 0.06)
    case "Travel": Color(red: 0.85, green: 0.26, blue: 0.45)
    default: Color.quirePurple
    }
  }
}

struct DocumentTable: View {
  @EnvironmentObject private var state: AppState
  let documents: [DocumentRecord]
  var body: some View {
    VStack(spacing: 0) {
      HStack {
        Text("Name")
        Spacer()
        Text("Kind").frame(width: 115, alignment: .leading)
        Text("Size").frame(width: 80, alignment: .leading)
        Text("Modified").frame(width: 100, alignment: .leading)
        Text("").frame(width: 26)
      }.font(.system(size: 10, weight: .medium)).foregroundStyle(Color.quireMuted).padding(
        .horizontal, 12
      ).padding(.vertical, 10).overlay(alignment: .bottom) {
        Rectangle().fill(Color.quireLine).frame(height: 1)
      }
      ForEach(documents) { document in
        HStack(spacing: 10) {
          Button {
            state.open(document)
          } label: {
            HStack(spacing: 10) {
              DocumentGlyph(kind: document.kind).scaleEffect(0.75).frame(width: 30, height: 32)
              Text(document.title).font(.system(size: 11, weight: .medium))
              Spacer()
              DocumentKindPill(kind: document.kind).frame(width: 115, alignment: .leading)
              Text(document.size).frame(width: 80, alignment: .leading)
              Text(document.modified).frame(width: 100, alignment: .leading)
            }.frame(maxHeight: .infinity).contentShape(Rectangle())
          }.buttonStyle(QuireButtonStyle())
          Button {
            state.toggleFavorite(document)
          } label: {
            QuireIcon(symbol: document.isFavorite ? "star.fill" : "star").foregroundStyle(
              document.isFavorite ? Color.orange : Color.quireMuted)
          }.buttonStyle(QuireButtonStyle()).frame(width: 26)
        }.font(.system(size: 11)).foregroundStyle(Color.quireMuted).padding(.horizontal, 12).frame(
          height: 33
        ).contentShape(Rectangle()).overlay(alignment: .bottom) {
          Rectangle().fill(Color.quireLine.opacity(0.65)).frame(height: 0.7)
        }
      }
    }
  }
}

struct DocumentKindPill: View {
  let kind: String
  private var tint: Color {
    switch kind {
    case "Contract": Color(red: 0.30, green: 0.25, blue: 0.92)
    case "Presentation": Color(red: 0.20, green: 0.43, blue: 0.96)
    case "Invoice": Color(red: 0.12, green: 0.58, blue: 0.38)
    case "Research": Color(red: 0.73, green: 0.43, blue: 0.06)
    case "Travel": Color(red: 0.85, green: 0.26, blue: 0.45)
    default: Color.quirePurple
    }
  }
  var body: some View {
    Text(kind).font(.system(size: 10, weight: .medium)).foregroundStyle(tint).padding(
      .horizontal, 9
    ).padding(.vertical, 4).background(tint.opacity(0.12), in: Capsule())
  }
}

struct DocumentCardPreview: PreviewProvider {
  static var previews: some View {
    DocumentCard(document: DocumentRecord.samples[0]).frame(width: 190)
  }
}
struct DocumentTablePreview: PreviewProvider {
  static var previews: some View {
    DocumentTable(documents: DocumentRecord.samples).environmentObject(AppState()).padding().frame(
      width: 900)
  }
}
