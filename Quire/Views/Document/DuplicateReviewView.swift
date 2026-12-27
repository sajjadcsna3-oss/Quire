import PDFKit
import SwiftUI

struct DuplicateReviewView: View {
  @EnvironmentObject private var state: AppState
  @Environment(\.dismiss) private var dismiss
  let files: [DocumentRecord]
  @State private var keep = 0
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("Review duplicate").font(.system(size: 16, weight: .bold))
      Text("Compare both files before moving one to Trash.").font(.system(size: 11))
        .foregroundStyle(Color.quireMuted)
      HStack(spacing: 12) {
        ForEach(Array(files.enumerated()), id: \.element.id) { index, file in
          Button {
            keep = index
          } label: {
            VStack(alignment: .leading, spacing: 5) {
              if let url = file.fileURL, let page = PDFDocument(url: url)?.page(at: 0) {
                Image(nsImage: page.thumbnail(of: CGSize(width: 200, height: 160), for: .cropBox))
                  .resizable().scaledToFit().frame(height: 120).frame(maxWidth: .infinity)
                  .background(Color.quireSidebar)
              }
              Text(file.title).font(.system(size: 12, weight: .semibold)).lineLimit(2)
              Text(file.size).font(.system(size: 10)).foregroundStyle(Color.quireMuted)
              Text(keep == index ? "Keep" : "Move to Trash").font(.system(size: 10))
                .foregroundStyle(keep == index ? Color.quirePurple : Color.red)
            }.padding(12).frame(maxWidth: .infinity, alignment: .leading).background(
              .white, in: RoundedRectangle(cornerRadius: 10)
            ).overlay(
              RoundedRectangle(cornerRadius: 10).stroke(
                keep == index ? Color.quirePurple : Color.quireLine,
                lineWidth: keep == index ? 2 : 1))
          }.buttonStyle(QuireButtonStyle())
        }
      }
      HStack {
        Spacer()
        Button("Keep Both") { dismiss() }.buttonStyle(.bordered)
        PrimaryButton(title: "Trash Duplicate") {
          if files.count == 2 { state.trashDocument(files[1 - keep]) }
          dismiss()
        }
      }
    }.padding(24).frame(width: 470).background(Color.quireCanvas)
  }
}
