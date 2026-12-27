import AppKit
import Combine
import PDFKit
import UniformTypeIdentifiers

@MainActor
final class ToolViewModel: ObservableObject {
  struct Job: Identifiable {
    let id = UUID()
    let url: URL
    let pages: Int
    let bytes: Int64
    var status = "Ready"
    var output: URL?
  }
  @Published var jobs: [Job] = []
  @Published var running = false
  @Published var error: String?
  @Published var recognizeScans = true
  @Published var outputFolder: URL?
  @Published var completed = false
  var progress: Double {
    Double(jobs.filter { $0.status == "Done" }.count) / Double(max(1, jobs.count))
  }
  var outputs: [URL] { jobs.compactMap(\.output) }

  func add(_ urls: [URL], images: Bool) {
    for url in urls where !jobs.contains(where: { $0.url == url }) {
      let pdf = images ? nil : PDFDocument(url: url)
      guard
        images
          ? NSImage(contentsOf: url) != nil
          : pdf != nil && pdf?.isLocked == false && (pdf?.pageCount ?? 0) > 0
      else {
        error = "Choose a readable \(images ? "image" : "unlocked PDF") file."
        continue
      }
      let bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
      jobs.append(Job(url: url, pages: pdf?.pageCount ?? 1, bytes: Int64(bytes)))
    }
    completed = false
  }
  func chooseFiles(images: Bool) {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = images ? [.image] : [.pdf]
    panel.allowsMultipleSelection = true
    if panel.runModal() == .OK { add(panel.urls, images: images) }
  }
  func chooseFolder() {
    let panel = NSOpenPanel()
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    panel.canCreateDirectories = true
    if panel.runModal() == .OK { outputFolder = panel.url }
  }
  func run(_ tool: ToolKind) {
    guard !running, !jobs.isEmpty else { return }
    let combined = tool == .merge || tool == .images
    let ext =
      tool == .convert
      ? "docx"
      : tool == .excel
        ? "xlsx"
        : tool == .powerpoint
          ? "pptx"
          : tool == .ocr ? "txt" : tool == .image ? (jobs[0].pages == 1 ? "png" : "zip") : "pdf"
    var singleDestination: URL?
    if jobs.count == 1 || combined {
      let panel = NSSavePanel()
      panel.allowedContentTypes = [UTType(filenameExtension: ext) ?? .data]
      panel.directoryURL = outputFolder
      panel.nameFieldStringValue =
        (combined
          ? "Combined Document" : jobs[0].url.deletingPathExtension().lastPathComponent + "-export")
        + "." + ext
      guard panel.runModal() == .OK else { return }
      singleDestination = panel.url
    } else if outputFolder == nil {
      chooseFolder()
      guard outputFolder != nil else { return }
    }
    running = true
    error = nil
    completed = false
    for i in jobs.indices {
      jobs[i].status = "Waiting"
      jobs[i].output = nil
    }
    let sources = jobs.map(\.url)
    let recognize = recognizeScans
    let folder = outputFolder
    Task {
      defer { running = false }
      do {
        for i in sources.indices {
          if combined && i > 0 { break }
          jobs[i].status = "Working"
          let source = sources[i]
          let temporary = FileManager.default.temporaryDirectory.appendingPathComponent(
            UUID().uuidString)
          try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
          defer { try? FileManager.default.removeItem(at: temporary) }
          let output = try await Task.detached(priority: .userInitiated) {
            let processor = LocalPDFProcessor(outputDirectory: temporary)
            let converter = DocumentConverter(outputDirectory: temporary)
            switch tool {
            case .merge: return try processor.merge(sources)
            case .images: return try converter.imagesToPDF(sources)
            case .compress: return try processor.rewrite(source)
            case .ocr:
              return try processor.saveText(
                processor.extractText(source, recognizeScans: recognize), beside: source)
            default: return try converter.convert(source, to: tool, recognizeText: recognize)
            }
          }.value
          let destination: URL
          if let singleDestination {
            destination = singleDestination
          } else {
            var candidate = (folder ?? source.deletingLastPathComponent()).appendingPathComponent(
              output.lastPathComponent)
            var suffix = 1
            while FileManager.default.fileExists(atPath: candidate.path) {
              candidate = (folder ?? source.deletingLastPathComponent()).appendingPathComponent(
                output.deletingPathExtension().lastPathComponent + "-\(suffix)"
              ).appendingPathExtension(output.pathExtension)
              suffix += 1
            }
            destination = candidate
          }
          try Data(contentsOf: output).write(to: destination, options: .atomic)
          jobs[i].output = destination
          jobs[i].status = "Done"
          if combined {
            for j in jobs.indices { jobs[j].status = "Done" }
            break
          }
        }
        completed = true
        UserDefaults.standard.set(
          UserDefaults.standard.integer(forKey: "quire.completedConversions") + jobs.count,
          forKey: "quire.completedConversions")
      } catch {
        self.error = error.localizedDescription
        for i in jobs.indices where jobs[i].status == "Working" { jobs[i].status = "Failed" }
      }
    }
  }
}
