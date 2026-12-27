import PDFKit
import SwiftUI

struct ProjectView: View {
  @EnvironmentObject private var state: AppState
  let project: ProjectRecord
  @State private var dates: [String] = []
  private var current: ProjectRecord { state.projects.first { $0.id == project.id } ?? project }
  private var files: [DocumentRecord] {
    state.documents.filter { current.documentIDs?.contains($0.id) == true }
  }
  private var reviewed: Set<UUID> { (current.reviewedIDs ?? []).intersection(Set(files.map(\.id))) }
  private var next: DocumentRecord? { files.first { !reviewed.contains($0.id) } }
  private var tint: Color {
    current.tint == "green"
      ? Color(red: 0.07, green: 0.35, blue: 0.23) : Color(red: 0.12, green: 0.09, blue: 0.39)
  }
  var body: some View {
    VStack(spacing: 0) {
      HStack(spacing: 10) {
        Button {
          state.activeProject = nil
        } label: {
          QuireLabel("Workspace", systemImage: "chevron.left")
        }
        .foregroundStyle(Color.quirePurple)
        Text("/")
              .foregroundStyle(Color.quireMuted)
        Text(current.name)
              .fontWeight(.semibold)
        Spacer()
        Button("＋ Add Files") {
            addFiles()
        }
              .buttonStyle(.bordered)
          ShareLink(items: files.compactMap(\.fileURL)) { Text("Share")
          }
          .buttonStyle(.bordered)
          .disabled(files.isEmpty)
      }
      .font(.system(size: 12))
      .padding(.horizontal, 24)
      .frame(height: 48).overlay(
        alignment: .bottom
      ) {
          Divider()
      }
      ScrollView {
        HStack(alignment: .top, spacing: 24) {
          VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 18) {
              Image(current.tint == "green" ? "icon_client" : "icon_move")
                    .resizable().scaledToFit()
                .frame(width: 25, height: 25)
                .padding(13).background(
                .white.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
              VStack(alignment: .leading, spacing: 8) {
                Text("\(current.category) project · \(files.count) files")
                      .font(.system(size: 11))
                  .foregroundStyle(.white.opacity(0.7))
                Text(current.name)
                      .font(.system(size: 24, weight: .bold))
                HStack {
                  ProgressView(value: Double(reviewed.count), total: Double(max(files.count, 1)))
                    .tint(.white.opacity(0.7))
                  Text("\(reviewed.count) of \(files.count) done")
                        .font(
                    .system(size: 12, weight: .semibold))
                }
              }
            }.padding(24).frame(maxWidth: .infinity, alignment: .leading)
                  .foregroundStyle(.white)
              .background(tint, in: RoundedRectangle(cornerRadius: 15))
            if let next {
              HStack(spacing: 14) {
                Image(next.kind == "Contract" ? "icon_sign" : "icon_research")
                      .resizable()
                  .scaledToFit().frame(width: 22, height: 22)
                  .padding(10)
                  .background(
                    Color.quirePurple
                        .opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 4) {
                  Text("NEXT STEP").font(.system(size: 10, weight: .bold)).foregroundStyle(
                    Color.quirePurple)
                  Text("Review " + next.title)
                        .font(.system(size: 14, weight: .semibold))
                  Text(
                    next.kind == "Contract"
                      ? "Review the document and add your signature if required."
                      : "Open the document, then mark it done when complete."
                  )
                  .font(.system(size: 11))
                  .foregroundStyle(Color.quireMuted)
                }
                Spacer()
                PrimaryButton(title: next.kind == "Contract" ? "Fill & Sign" : "Open") {
                  state.open(next, mode: next.kind == "Contract" ? "Annotate" : "Read")
                }
              }
              
              .padding(16)
              .background(.white, in: RoundedRectangle(cornerRadius: 14))
              .overlay(
                RoundedRectangle(cornerRadius: 14
                )
              .stroke(Color.quirePurple, lineWidth: 1.5))
            } else if !files.isEmpty {
              HStack {
                QuireIcon(symbol: "checkmark.circle.fill")
                      .foregroundStyle(.green)
                VStack(alignment: .leading) {
                  Text("Everything’s done")
                        .font(.system(size: 14, weight: .semibold))
                  Text("All \(files.count) documents are complete.")
                        .font(.system(size: 11))
                }
                Spacer()
                Button("Archive Project") { state.archiveProject(current) }
                      .buttonStyle(.bordered)
              }
              .padding(16)
              .background(
                Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            }
            HStack {
              Text("Documents")
                    .font(.system(size: 14, weight: .semibold))
              Spacer()
              QuireLabel("Checklist built by Quire", systemImage: "sparkles")
                    .font(
                .system(size: 10)
              ).foregroundStyle(Color.quireMuted)
            }
            VStack(spacing: 0) {
              ForEach(files) { file in
                HStack(spacing: 12) {
                  Button {
                    state.open(file)
                  } label: {
                    HStack(spacing: 14) {
                      QuireIcon(
                        symbol: reviewed.contains(file.id)
                          ? "checkmark.circle.fill" : "circle.dashed"
                      ).foregroundStyle(
                        reviewed.contains(file.id) ? Color.green : Color.quirePurple)
                      VStack(alignment: .leading, spacing: 3) {
                        Text(file.title)
                              .font(.system(size: 12))
                        Text(file.kind + " · " + file.size)
                              .font(.system(size: 11)).foregroundStyle(
                          Color.quireMuted)
                      }
                      Spacer()
                    }
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .contentShape(Rectangle())
                  }
                  Button {
                    toggle(file)
                  } label: {
                    Text(reviewed.contains(file.id) ? "Done" : "Mark done")
                      .font(
                      .system(size: 10, weight: .semibold)
                    ).padding(.horizontal, 9)
                          .padding(.vertical, 5)
                          .foregroundStyle(
                      reviewed.contains(file.id) ? Color.green : Color.quirePurple
                    ).background(
                      (reviewed.contains(file.id) ? Color.green : Color.quirePurple)
                        .opacity(0.1),
                      in: Capsule())
                  }
                  .help(reviewed.contains(file.id) ? "Mark incomplete" : "Mark complete")
                }
                .padding(.horizontal, 16)
                if file.id != files.last?.id { Divider() }
              }
            }.background(.white, in: RoundedRectangle(cornerRadius: 14))
                  .overlay(
              RoundedRectangle(cornerRadius: 14)
                .stroke(Color.quireLine, lineWidth: 0.6))
          }
          .frame(maxWidth: .infinity)
          VStack(alignment: .leading, spacing: 18) {
            Text("Key dates")
                  .font(.system(size: 14, weight: .semibold))
            if dates.isEmpty {
              Text("No dates found in these documents.")
                    .font(.system(size: 11))
                    .foregroundStyle(
                Color.quireMuted)
            }
            ForEach(dates, id: \.self) { date in
              HStack(alignment: .top, spacing: 10) {
                Circle().fill(tint).frame(width: 7, height: 7)
                      .padding(.top, 4)
                Text(date)
                      .font(.system(size: 11))
                      .textSelection(.enabled)
              }
            }
            VStack(alignment: .leading, spacing: 10) {
              Text("How projects work").font(.system(size: 12, weight: .semibold))
              Text("1  Quire groups files that share a purpose.")
              Text("2  Review the documents in the checklist.")
              Text("3  Mark each item done when it's complete.")
            }.font(.system(size: 11)).padding(16).frame(maxWidth: .infinity, alignment: .leading)
              .background(Color.quireSidebar.opacity(0.55), in: RoundedRectangle(cornerRadius: 14))
          }.frame(width: 250)
        }.padding(32)
      }
    }.buttonStyle(QuireButtonStyle()).background(Color.quireCanvas)
      .task(id: files.map(\.id)) {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
        var found = [String]()
        for file in files {
          guard let url = file.fileURL, let text = PDFDocument(url: url)?.string else { continue }
          for match in detector?.matches(in: text, range: NSRange(text.startIndex..., in: text))
            ?? []
          {
            if let range = Range(match.range, in: text) { found.append(String(text[range])) }
          }
        }
        dates = Array(Set(found)).sorted().prefix(8).map { $0 }
      }
  }
  private func toggle(_ file: DocumentRecord) {
    var updated = current
    var ids = reviewed
    if ids.contains(file.id) { ids.remove(file.id) } else { ids.insert(file.id) }
    updated.reviewedIDs = ids
    updated.done = ids.count
    state.updateProject(updated)
  }
  private func addFiles() {
    state.importFiles(openFirst: false)
    var edited = current
    let added = state.documents.filter { doc in
      doc.fileURL.map(state.importedFiles.contains) == true
    }
    edited.documentIDs = Array(Set((edited.documentIDs ?? []) + added.map(\.id)))
    edited.count = edited.documentIDs?.count ?? 0
    state.updateProject(edited)
  }
}

#Preview { ProjectView(project: ProjectRecord.samples[0]).environmentObject(AppState()) }
