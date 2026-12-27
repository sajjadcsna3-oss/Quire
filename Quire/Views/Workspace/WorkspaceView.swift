import PDFKit
import SwiftUI

struct WorkspaceView: View {
  @EnvironmentObject private var state: AppState
  @State private var newProject = false
  @State private var projectName = ""
  @State private var members = Set<UUID>()
  @State private var reviewingDuplicate = false
  private var tags: [String] { Set(state.documents.flatMap(\.tags)).sorted() }
  private var duplicate: DocumentRecord? {
    guard UserDefaults.standard.object(forKey: "quire.duplicates") as? Bool != false else {
      return nil
    }
    return state.documents.first { candidate in
      state.documents.contains {
        $0.id != candidate.id && $0
              .title
               .caseInsensitiveCompare(candidate.title) == .orderedSame
      }
    }
  }
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        if let duplicate {
          HStack {
            QuireIcon(symbol: "square.on.2")
            Text("Likely duplicate found").bold()
            Text(duplicate.title)
            Spacer()
            Button("Review") { reviewingDuplicate = true }.buttonStyle(.bordered)
          }.padding(12).background(
            Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        }
        HStack(alignment: .top, spacing: 22) {
          VStack(spacing: 12) {
            HStack(spacing: 12) {
              collectionCard("Contracts", "Contract", "signature", Color.quirePurple)
              collectionCard(
                "Invoices & Receipts", "Invoice", "receipt",
                Color(red: 0.08, green: 0.49, blue: 0.31))
            }
            HStack(spacing: 12) {
              collectionCard(
                "Research", "Research", "graduationcap", Color(red: 0.65, green: 0.40, blue: 0))
              collectionCard(
                "Travel", "Travel", "airplane", Color(red: 0.75, green: 0.17, blue: 0.39))
            }
          }
          VStack(alignment: .leading, spacing: 9) {
            Text("Smart tags")
                  .font(.system(size: 13, weight: .bold))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], alignment: .leading, spacing: 6)
            {
              ForEach(tags, id: \.self) { tag in
                Button {
                  state.searchText = tag
                } label: {
                  TagPill(title: "# \(tag)")
                }.buttonStyle(QuireButtonStyle())
              }
            }
            Text("Recently edited")
                  .font(.system(size: 13, weight: .bold))
                  .padding(.top, 6)
            ForEach(state.documents.prefix(4)) { doc in
              Button {
                state.open(doc)
              } label: {
                HStack {
                  QuireIcon(symbol: "doc.text.fill")
                        .foregroundStyle(Color.quirePurple)
                  VStack(alignment: .leading) {
                    Text(doc.title)
                          .font(.system(size: 10, weight: .medium))
                    Text(doc.modified)
                          .font(.system(size: 9))
                          .foregroundStyle(Color.quireMuted)
                  }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
              }
              .buttonStyle(QuireButtonStyle())
            }
          }
          .frame(width: 235)
        }
        SectionHeading(title: "Projects")
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 210))], alignment: .leading, spacing: 12) {
          ForEach(state.projects.filter { $0.archived != true }) { project in
            Button {
              state.activeProject = project
            } label: {
              projectCard(project)
            }.buttonStyle(QuireButtonStyle())
          }
          Button {
            projectName = ""
            members.removeAll()
            newProject = true
          } label: {
            VStack(spacing: 8) {
              Image("icon_new_project")
                    .resizable().scaledToFit()
                    .frame(width: 18, height: 18)
              Text("New Project")
                    .font(.system(size: 11))
            }
            .frame(width: 180, height: 110)
            .overlay(
              RoundedRectangle(cornerRadius: 12).stroke(
                Color.quireLine, style: StrokeStyle(lineWidth: 1, dash: [4])))
          }
          
          .buttonStyle(QuireButtonStyle())
        }
      }
      .padding(32)
    }
    .sheet(isPresented: $newProject) { NewProjectView().environmentObject(state) }
    .sheet(isPresented: $reviewingDuplicate) {
      if let duplicate {
        DuplicateReviewView(
          files: Array(
            state.documents.filter {
              $0.title.caseInsensitiveCompare(duplicate.title) == .orderedSame
            }.prefix(2))
        )
        .environmentObject(state)
      }
    }
  }
  private func collectionCard(_ title: String, _ kind: String, _ icon: String, _ color: Color)
    -> some View
  {
    Button {
      if title == "Invoices & Receipts" {
        state.navigate(.invoices)
      } else {
        state.searchText = title == "Contracts" ? "Contract" : title
      }
    } label: {
      HStack(spacing: 14) {
        CollectionArtwork(icon: icon, color: color)
        VStack(alignment: .leading, spacing: 4) {
          HStack {
            Text(title)
                  .font(.system(size: 14, weight: .bold))
            Spacer()
            Text(String(state.documents.filter { $0.kind == kind }.count))
                  .font(
              .system(size: 18, weight: .bold)
            )
                  .foregroundStyle(color)
          }
          Text(kind).font(.system(size: 10))
                .foregroundStyle(Color.quireMuted)
          Text("✦ Auto-categorized")
                .font(.system(size: 9))
                .foregroundStyle(Color.quirePurple)
        }
      }
      .padding(20)
      .frame(maxWidth: .infinity, minHeight: 122, alignment: .leading)
      .background(
        .white, in: RoundedRectangle(cornerRadius: 12)
      )
      .overlay(RoundedRectangle(cornerRadius: 12)
        .stroke(Color.quireLine, lineWidth: 0.7))
    }
    .buttonStyle(QuireButtonStyle())
  }
  private func projectCard(_ project: ProjectRecord) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(project.category)
            .font(.system(size: 9))
            .foregroundStyle(.white.opacity(0.7))
      HStack {
        Text(project.name)
              .font(.system(size: 12, weight: .bold))
        Spacer()
        Text("\(project.count) files")
              .font(.system(size: 9))
      }
      ProgressView(value: Double(project.done), total: Double(max(1, project.count)))
            .tint(
        .white.opacity(0.8))
      Text("\(project.done) of \(project.count) done · next: review task")
            .font(.system(size: 9))
        .foregroundStyle(.white.opacity(0.75))
    }
    .foregroundStyle(.white).padding(14)
    .frame(width: 220, height: 110, alignment: .leading)
    .background(
        project.tint == "green"
          ? Color(red: 0.06, green: 0.35, blue: 0.22) : Color(red: 0.11, green: 0.09, blue: 0.39),
        in: RoundedRectangle(cornerRadius: 12))
  }
}

struct WorkspacePreview: PreviewProvider {
  static var previews: some View {
    WorkspaceView()
          .environmentObject(AppState())
          .frame(width: 1100, height: 720)
  }
}
