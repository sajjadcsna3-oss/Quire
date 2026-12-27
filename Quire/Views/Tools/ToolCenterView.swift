import SwiftUI

struct ToolCenterView: View {
  @EnvironmentObject private var state: AppState
  @StateObject private var model = ToolViewModel()
  private var tool: ToolKind {
    state.selection == .merge
      ? .merge
      : state.selection == .compress
        ? .compress : state.selection == .ocr ? .ocr : state.selectedTool
  }
  private var format: String {
    switch tool {
    case .convert: "Word document (.docx)"
    case .excel: "Excel workbook (.xlsx)"
    case .powerpoint: "PowerPoint (.pptx)"
    case .image: "PNG images (.png / .zip)"
    case .ocr: "Recognized text (.txt)"
    default: "PDF document (.pdf)"
    }
  }
  var body: some View {
    VStack(spacing: 0) {
      HStack {
        Text(tool.rawValue)
              .font(.system(size: 14, weight: .semibold))
        Text("\(model.jobs.count) files · \(model.jobs.reduce(0) { $0 + $1.pages }) pages")
        .font(
        .system(size: 11)
        )
        .foregroundStyle(Color.quireMuted)
        Spacer()
        Button("＋ Add Files") { model.chooseFiles(images: tool == .images) }
        .buttonStyle(.bordered)
        .disabled(model.running)
      }
      .padding(.horizontal, 22)
      .frame(height: 50)
      .overlay(alignment: .bottom) { Divider() }
      HStack(spacing: 0) {
        VStack(spacing: 3) {
          ForEach(ToolKind.allCases) { item in
            Button {
              if (tool == .images) != (item == .images) { model.jobs = [] }
              state.selectedTool = item
              state.selection =
                item == .merge
                ? .merge : item == .compress ? .compress : item == .ocr ? .ocr : .convert
              model.completed = false
            } label: {
              HStack(spacing: 9) {
                QuireIcon(symbol: item.symbol)
                      .foregroundStyle(Color.quirePurple)
                      .frame(width: 26, height: 28)
                      .background(Color.quirePurple.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                Text(item.rawValue)
                .font(
                .system(size: 12, weight: tool == item ? .semibold : .regular))
                Spacer()
              }
              .padding(.horizontal, 8)
              .frame(height: 37).background(
                tool == item ? Color.quirePurple.opacity(0.11) : .clear,
                in: RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(QuireButtonStyle())
            .disabled(model.running)
          }
          Spacer()
        }
        .padding(10)
        .frame(width: 175)
        .overlay(alignment: .trailing) { Divider() }
        ScrollView {
          VStack(spacing: 9) {
            if model.jobs.isEmpty {
              Button {
                model.chooseFiles(images: tool == .images)
              } label: {
                VStack(spacing: 12) {
                  QuireIcon(symbol: "plus")
                  Text("Add Files").font(.headline)
                  Text("Drop files here or choose files from your Mac.").font(.caption)
                    
                        .foregroundStyle(Color.quireMuted)
                }
            .frame(maxWidth: .infinity).frame(height: 230).contentShape(Rectangle())
              }
              .buttonStyle(QuireButtonStyle())
            }
            ForEach(model.jobs) { job in
              HStack(spacing: 12) {
                DocumentGlyph(kind: "PDF")
                VStack(alignment: .leading, spacing: 4) {
                  HStack {
                    Text(job.url.lastPathComponent)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
                    Spacer()
                    Text(job.status)
                          .font(.system(size: 10))
                          .foregroundStyle(Color.quireMuted)
                  }
                  Text(
                    "\(job.pages) pages · \(ByteCountFormatter.string(fromByteCount: job.bytes, countStyle: .file))"
                  )
                .font(.system(size: 11))
                .foregroundStyle(Color.quireMuted)
                  if job.status == "Working" {
                    ProgressView()
                          .progressViewStyle(.linear)
                          .tint(Color.quirePurple)
                  } else {
                    Capsule()
                    .fill(job.status == "Done" ? Color.green : Color.quireLine)
                    .frame(height: 3)
                  }
                }
                if job.status == "Done" {
                  QuireIcon(symbol: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                } else {
                  Button {
                    model.jobs.removeAll { $0.id == job.id }
                  } label: {
                    QuireIcon(symbol: "xmark")
                          .frame(width: 24, height: 30)
                  }
                  .buttonStyle(QuireButtonStyle())
                  .disabled(model.running).help("Remove file")
                }
              }
              .padding(14)
              .background(.white, in: RoundedRectangle(cornerRadius: 13))
              .overlay(
                RoundedRectangle(cornerRadius: 13)
                    .stroke(Color.quireLine, lineWidth: 0.6))
            }
            if let error = model.error {
              Text(error)
                    .font(.caption)
                    .foregroundStyle(.red).padding(12)
            }
            if model.completed {
              HStack {
                QuireIcon(symbol: "checkmark.circle.fill")
                      .foregroundStyle(.green)
                Text("\(model.jobs.count) files done")
                      .font(.system(size: 13, weight: .semibold))
                Spacer()
                Button("Show in Finder") {
                  NSWorkspace.shared.activateFileViewerSelecting(model.outputs)
                }
                .buttonStyle(.bordered)
                Button("Start over") {
                  model.jobs = []
                  model.completed = false
                }
                .buttonStyle(QuireButtonStyle())
              }
              .padding(16).background(
                Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            }
          }
          .padding(16)
        }
        .frame(maxWidth: .infinity)
        VStack(alignment: .leading, spacing: 16) {
          Text("OPTIONS")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(
            Color.quireMuted)
          Text(tool == .compress ? "Level" : "Format")
                .font(.system(size: 12))
                .foregroundStyle(Color.quireMuted)
          Text(tool == .compress ? "Balanced (recommended)" : format)
            .font(.system(size: 11))
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
              .white, in: RoundedRectangle(cornerRadius: 6))
          if [.convert, .ocr].contains(tool) {
            Toggle("Recognize scanned text", isOn: $model.recognizeScans).toggleStyle(.switch)
              .controlSize(.small).font(.system(size: 11))
          }
          Text("Save to").font(.system(size: 12)).foregroundStyle(Color.quireMuted)
          Button {
            model.chooseFolder()
          } label: {
            QuireLabel(
              model.outputFolder?.lastPathComponent ?? "Choose when saving", systemImage: "folder"
            ).font(.system(size: 11)).padding(8).frame(maxWidth: .infinity, alignment: .leading)
              .background(.white, in: RoundedRectangle(cornerRadius: 6))
          }.buttonStyle(QuireButtonStyle())
          Spacer()
          Button {
            model.run(tool)
          } label: {
            Text(
              model.running
                ? "Working… \(Int(model.progress * 100))%"
                : model.completed ? "Run Again" : "Convert \(model.jobs.count) Files"
            ).font(.system(size: 12)).foregroundStyle(.white).frame(maxWidth: .infinity).frame(
              height: 33
            ).background(Color.quirePurple, in: RoundedRectangle(cornerRadius: 8))
          }.buttonStyle(QuireButtonStyle()).disabled(model.running || model.jobs.isEmpty)
        }.padding(18).frame(width: 225).background(Color.quireSidebar.opacity(0.25)).overlay(
          alignment: .leading
        ) { Divider() }.disabled(model.running)
      }
    }.background(Color.quireCanvas).tint(Color.quirePurple)
      .dropDestination(for: URL.self) { urls, _ in
        guard !model.running else { return false }
        model.add(urls, images: tool == .images)
        return true
      }
  }
}

#Preview { ToolCenterView().environmentObject(AppState()).frame(width: 1030, height: 790) }
