import AppKit
import Combine
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

final class AppState: ObservableObject {
  @Published var selection: SidebarDestination = .home
  @Published var documents: [DocumentRecord] = []
  @Published var selectedDocument: DocumentRecord?
  @Published var searchText = ""
  @Published var selectedTool: ToolKind = .convert
  @Published var activeProject: ProjectRecord?
  @Published var showingPreferences = false
  @Published var showingPremium = false
  @Published var importedFiles: [URL] = []
  @Published var projects: [ProjectRecord] = []
  @Published var openDocumentIDs: [UUID] = []
  @Published var recentDocumentIDs: [UUID] = []
  @Published var viewerMode = "Read"
  @Published var viewerAsk = false
  @Published var documentError: String?

  private let documentsKey = "quire.library.documents.v1"
  private let projectsKey = "quire.workspace.projects.v1"

  init() {
    if let data = UserDefaults.standard.data(forKey: documentsKey),
      let saved = try? JSONDecoder().decode([DocumentRecord].self, from: data)
    {
      documents = saved.filter { $0.fileURL != nil }
    }
    if let data = UserDefaults.standard.data(forKey: projectsKey),
      let saved = try? JSONDecoder().decode([ProjectRecord].self, from: data)
    {
      projects = saved.filter {
        $0.documentIDs != nil || !ProjectRecord.samples.map(\.name).contains($0.name)
      }
    }
  }

  private func persistDocuments() {
    guard let data = try? JSONEncoder().encode(documents) else { return }
    UserDefaults.standard.set(data, forKey: documentsKey)
  }

  private func persistProjects() {
    guard let data = try? JSONEncoder().encode(projects) else { return }
    UserDefaults.standard.set(data, forKey: projectsKey)
  }

  var filteredDocuments: [DocumentRecord] {
    let base = documents.filter { document in
      switch selection {
      case .favorites: return document.isFavorite
      case .invoices: return document.kind == "Invoice"
      default: return true
      }
    }
    guard !searchText.isEmpty else { return base }
    return base.filter { document in
      let metadataMatch =
        document.title.localizedCaseInsensitiveContains(searchText)
        || document.kind.localizedCaseInsensitiveContains(searchText)
        || document.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
      let textMatch =
        document.fileURL.flatMap(PDFDocument.init(url:))?.string?.localizedCaseInsensitiveContains(
          searchText) ?? false
      return metadataMatch || textMatch
    }
  }

  var recentDocuments: [DocumentRecord] {
    let recent = recentDocumentIDs.compactMap { id in documents.first { $0.id == id } }
    return recent + documents.filter { !recentDocumentIDs.contains($0.id) }
  }

  func navigate(_ destination: SidebarDestination) {
    selection = destination
    selectedDocument = nil
    activeProject = nil
    searchText = ""
  }

  func closeDocument(_ id: UUID) {
    openDocumentIDs.removeAll { $0 == id }
    if selectedDocument?.id == id {
      selectedDocument = openDocumentIDs.last.flatMap { id in documents.first { $0.id == id } }
    }
  }

  func trashDocument(_ document: DocumentRecord) {
    guard let url = document.fileURL else { return }
    do {
      try FileManager.default.trashItem(at: url, resultingItemURL: nil)
      closeDocument(document.id)
      documents.removeAll { $0.id == document.id }
      for index in projects.indices {
        projects[index].documentIDs?.removeAll { $0 == document.id }
        projects[index].reviewedIDs?.remove(document.id)
        projects[index].count = projects[index].documentIDs?.count ?? 0
        projects[index].done = projects[index].reviewedIDs?.count ?? 0
      }
      persistDocuments()
      persistProjects()
    } catch { documentError = error.localizedDescription }
  }

  func open(_ document: DocumentRecord, mode: String = "Read", ask: Bool = false) {
    guard let url = document.fileURL else {
      documentError =
        "This is a sample library entry. Use Open to add the actual PDF for \(document.title)."
      return
    }
    guard PDFDocument(url: url) != nil else {
      documentError =
        "This PDF is unavailable or cannot be read. Use Open to select the file again."
      return
    }
    viewerMode = mode
    viewerAsk = ask
    if !openDocumentIDs.contains(document.id) { openDocumentIDs.append(document.id) }
    recentDocumentIDs.removeAll { $0 == document.id }
    recentDocumentIDs.insert(document.id, at: 0)
    selectedDocument = document
  }

  func openForAction(mode: String = "Read", ask: Bool = false) {
    if let document = recentDocuments.first(where: { $0.fileURL != nil }) {
      open(document, mode: mode, ask: ask)
    } else {
      importFiles()
      if let document = documents.first(where: {
        $0.fileURL == importedFiles.first && $0.fileURL != nil
      }) {
        open(document, mode: mode, ask: ask)
      }
    }
  }
  func toggleFavorite(_ document: DocumentRecord) {
    guard let index = documents.firstIndex(where: { $0.id == document.id }) else { return }
    documents[index].isFavorite.toggle()
    persistDocuments()
  }
  func importFiles(openFirst: Bool = true) {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.pdf]
    panel.allowsMultipleSelection = true
    panel.canChooseDirectories = false
    importedFiles = []
    guard panel.runModal() == .OK else { return }
    for url in panel.urls { importFilesFrom(url) }
    importedFiles = panel.urls.filter { url in documents.contains { $0.fileURL == url } }
    if openFirst, let first = importedFiles.first,
      let record = documents.first(where: { $0.fileURL == first })
    {
      open(record)
    }
  }

  func createProject(name: String, category: String, documentIDs: Set<UUID>) {
    let project = ProjectRecord(
      name: name, category: category, count: documentIDs.count, done: 0,
      documentIDs: Array(documentIDs), tint: category == "Client" ? "green" : "indigo")
    projects.insert(project, at: 0)
    persistProjects()
    activeProject = project
  }

  func updateProject(_ project: ProjectRecord) {
    guard let i = projects.firstIndex(where: { $0.id == project.id }) else { return }
    projects[i] = project
    persistProjects()
  }

  func archiveProject(_ project: ProjectRecord) {
    var updated = project
    updated.archived = true
    updateProject(updated)
    activeProject = nil
  }

  func showInFinder(_ document: DocumentRecord) {
    guard let url = document.fileURL else { return }
    NSWorkspace.shared.activateFileViewerSelecting([url])
  }

  func importFilesFrom(_ url: URL) {
    guard !documents.contains(where: { $0.fileURL?.standardizedFileURL == url.standardizedFileURL })
    else { return }
    guard let pdf = PDFDocument(url: url), !pdf.isLocked, pdf.pageCount > 0 else {
      documentError = "Choose a readable, unlocked PDF."
      return
    }
    let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
    let size = (attributes?[.size] as? NSNumber)?.intValue ?? 0
    let title = url.deletingPathExtension().lastPathComponent
    let searchable = (title + " " + (pdf.page(at: 0)?.string ?? ""))
          .lowercased()
    let categories = [
      ("Invoice", ["invoice", "receipt", "bill to"]),
      ("Contract", ["lease", "contract", "agreement"]),
      ("Research", ["abstract", "research", "thesis"]),
      ("Travel", ["itinerary", "boarding pass", "reservation"]),
      ("Presentation", ["board deck", "presentation"]),
    ]
    let matches = categories.map { ($0.0, $0.1.filter { searchable.contains($0) }) }
    let category = matches.first { !$0.1.isEmpty }
    let tagged = UserDefaults.standard.object(forKey: "quire.autoTag") as? Bool != false
    let date = attributes?[.modificationDate] as? Date ?? Date()
    let record = DocumentRecord(
      title: url.deletingPathExtension()
        .lastPathComponent,
      kind: tagged ? category?.0 ?? "PDF" : "PDF",
      size: ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file),
      modified: date.formatted(date: .abbreviated, time: .omitted),
      tags: tagged ? matches.flatMap { $0.1 } : [], isFavorite: false, fileURL: url)
    documents.insert(record, at: 0)
    persistDocuments()
  }
}
