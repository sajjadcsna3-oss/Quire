import SwiftUI

struct ProcessingView: View {
  let tool: ToolKind
  let done: Bool
  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      ForEach(Array(DocumentRecord.samples.prefix(4).enumerated()), id: \.offset) { index, doc in
        HStack(spacing: 12) {
          DocumentGlyph(kind: doc.kind)
          VStack(alignment: .leading, spacing: 7) {
            Text(doc.title + ".pdf").font(.system(size: 11, weight: .semibold))
            ProgressView(value: done ? 1 : index == 0 ? 1 : 0.62).tint(
              done || index == 0 ? Color.green : Color.quirePurple)
          }
            
          Spacer()
          Text(done || index == 0 ? "Done" : "62%").font(.system(size: 10)).foregroundStyle(
            Color.quireMuted)
          QuireIcon(symbol: done || index == 0 ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(done || index == 0 ? Color.green : Color.quireMuted)
        }.padding(12).background(.white, in: RoundedRectangle(cornerRadius: 10))
      }
      if done {

          HStack {
          QuireIcon(symbol: "checkmark.circle.fill").foregroundStyle(.green)
          VStack(alignment: .leading) {
            Text("4 files done").font(.system(size: 12, weight: .bold)).foregroundStyle(.green)
            Text("25.1 MB → 4.6 MB (82% smaller)").font(.system(size: 10)).foregroundStyle(
              Color.quireMuted)
          }
              
          Spacer()
          Button("Show in Finder") {}.buttonStyle(.bordered)
          Button("Start over") {}.buttonStyle(QuireButtonStyle()).foregroundStyle(Color.quirePurple)
        }.padding(15).background(Color.green.opacity(0.11), in: RoundedRectangle(cornerRadius: 10))
      }
    }
  }
}
struct ProcessingPreview: PreviewProvider {
  static var previews: some View {
    ProcessingView(tool: .convert, done: true).padding().frame(width: 650)
  }
}
