import SwiftUI

struct NewProjectView: View {
  @EnvironmentObject private var state: AppState
  @Environment(\.dismiss) private var dismiss
  @State private var name = ""
  @State private var type = "Move"
  @State private var members = Set<UUID>()
  private let types = ["Move", "Client", "Trip", "Taxes", "Research"]
  private let icons = ["icon_move", "icon_client", "icon_travel", "icon_taxes", "icon_research"]
  private var suggested: Set<UUID> {
    let kind = [
      "Move": "Contract", "Client": "Invoice", "Trip": "Travel", "Taxes": "Invoice",
      "Research": "Research",
    ][type]
    return Set(state.documents.filter { $0.kind == kind }.map(\.id))
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        Text("New Project")
              .font(.system(size: 16, weight: .bold))
        Spacer()
        Button {
          dismiss()
        } label: {
          QuireIcon(symbol: "xmark")
                .padding(6)
        }
      }
      Text("Name")
            .font(.system(size: 12))
            .foregroundStyle(Color.quireMuted)
      TextField("Project name", text: $name)
            .textFieldStyle(.plain)
            .padding(9)
        .overlay(RoundedRectangle(cornerRadius: 9)
            .stroke(Color.quirePurple, lineWidth: 1.5))
      Text("Type")
            .font(.system(size: 12))
            .foregroundStyle(Color.quireMuted)
      HStack(spacing: 6) {
        ForEach(Array(types.enumerated()), id: \.offset) { i, item in
          Button {
            type = item
            members = suggested
          } label: {
            HStack(spacing: 5) {
              Image(icons[i])
                    .resizable()
                    .scaledToFit()
                    .frame(width: 13, height: 13)
              Text(item)
            }
            .font(.system(size: 11)).padding(9)
            .background(
              type == item ? Color.quirePurple.opacity(0.08) : .white,
              in: RoundedRectangle(cornerRadius: 8)
            )
            .overlay(
              RoundedRectangle(cornerRadius: 8).stroke(
                type == item ? Color.quirePurple : Color.quireLine))
          }
        }
      }
      QuireLabel("Quire suggests these files", systemImage: "sparkles")
            .font(.system(size: 11))
        .foregroundStyle(Color.quireMuted)
      ScrollView {
        VStack(spacing: 0) {
          ForEach(state.documents) { doc in
            Button {
              if members.contains(doc.id) { members.remove(doc.id) } else { members.insert(doc.id) }
            } label: {
              HStack(spacing: 10) {
                QuireIcon(symbol: members.contains(doc.id) ? "checkmark.square.fill" : "square")
                  .foregroundStyle(Color.quirePurple)
                QuireIcon(symbol: "pdf")
                      .foregroundStyle(.red)
                Text(doc.title)
                      .lineLimit(1)
                Spacer()
                if suggested.contains(doc.id) {
                  Text("Suggested")
                        .font(.system(size: 9))
                        .foregroundStyle(.blue)
                        .padding(4)
                    .background(.blue.opacity(0.08), in: Capsule())
                }
              }
              .font(.system(size: 11))
              .padding(8)
              .contentShape(Rectangle())
            }
            Divider()
          }
        }
      }
      .frame(height: 194)
      .background(.white, in: RoundedRectangle(cornerRadius: 10))
      .overlay(RoundedRectangle(cornerRadius: 10)
      .stroke(Color.quireLine))
      HStack {
        Text("\(members.count) files selected")
              .font(.system(size: 10))
              .foregroundStyle(
          Color.quireMuted)
        Spacer()
        Button("Cancel") { dismiss() }
              .buttonStyle(.bordered)
        PrimaryButton(title: "Create Project · \(members.count) files") {
          state.createProject(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines), category: type,
            documentIDs: members)
          dismiss()
        }
        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || members.isEmpty)
      }
    }
    .buttonStyle(QuireButtonStyle())
    .padding(24)
    .frame(width: 505)
    .background(Color.quireCanvas)
    .onAppear { members = suggested }
  }
}
