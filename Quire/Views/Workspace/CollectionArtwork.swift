import SwiftUI

struct CollectionArtwork: View {
  let icon: String
  let color: Color
  private var asset: String {
    switch icon {
    case "signature": "icon_contract"
    case "receipt": "icon_receipt"
    case "graduationcap": "icon_research"
    default: "icon_travel"
    }
  }
  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 6)
            .fill(color.opacity(0.13))
            .frame(width: 54, height: 72)
        .rotationEffect(.degrees(9))
        .offset(x: 6, y: -5)
      RoundedRectangle(cornerRadius: 6)
            .fill(.white)
            .frame(width: 54, height: 72)
        .shadow(color: .black.opacity(0.08), radius: 5, y: 4)
        .overlay(
          Image(asset)
            .resizable()
            .scaledToFit()
            .frame(width: 19, height: 19)
            .frame(width: 35, height: 35)
            .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        )
        .rotationEffect(.degrees(-4))
    }.frame(width: 84, height: 80)
  }
}
