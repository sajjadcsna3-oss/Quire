import AppKit
import PDFKit
import UniformTypeIdentifiers

nonisolated struct DocumentConverter {
  var outputDirectory: URL? = nil
  func convert(_ url: URL, to tool: ToolKind, recognizeText: Bool) throws -> URL {
    guard let pdf = PDFDocument(url: url), !pdf.isLocked, pdf.pageCount > 0 else {
      throw LocalPDFProcessor.ProcessingError.invalidPDF
    }
    let name = url.deletingPathExtension().lastPathComponent
    switch tool {
    case .convert:
      let text = try LocalPDFProcessor().extractText(url, recognizeScans: recognizeText)
      let data = try NSAttributedString(string: text).data(
        from: NSRange(location: 0, length: (text as NSString).length),
        documentAttributes: [.documentType: NSAttributedString.DocumentType.officeOpenXML])
      return try save(data, name: name, extension: "docx")
    case .image, .powerpoint, .excel:
      let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      defer { try? FileManager.default.removeItem(at: folder) }
      let package = OfficePackage(folder: folder)
      var sheets = [String]()
      for index in 0..<pdf.pageCount {
        guard let page = pdf.page(at: index) else {
          throw LocalPDFProcessor.ProcessingError.invalidPDF
        }
        if tool == .excel {
          sheets.append(page.string ?? "")
        } else {
          let size = page.bounds(for: .cropBox).size
          let factor = 1800 / max(1, max(size.width, size.height))
          let image = page.thumbnail(
            of: CGSize(width: size.width * factor, height: size.height * factor), for: .cropBox)
          guard let tiff = image.tiffRepresentation,
            let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])
          else { throw LocalPDFProcessor.ProcessingError.noOutput }
          if tool == .image && pdf.pageCount == 1 {
            return try save(png, name: name, extension: "png")
          }
          let path = tool == .image ? "page-\(index+1).png" : "ppt/media/page\(index+1).png"
          try package.write(png, path)
        }
      }
      if tool == .excel { try package.workbook(sheets) }
      if tool == .powerpoint { try package.presentation(pdf) }
      return try save(
        package.archive(), name: name,
        extension: tool == .excel ? "xlsx" : tool == .powerpoint ? "pptx" : "zip")
    default: throw LocalPDFProcessor.ProcessingError.noOutput
    }
  }

  func imagesToPDF(_ urls: [URL]) throws -> URL {
    let document = PDFDocument()
    for url in urls {
      guard let image = NSImage(contentsOf: url), let page = PDFPage(image: image) else {
        throw CocoaError(.fileReadCorruptFile)
      }
      document.insert(page, at: document.pageCount)
    }
    guard document.pageCount > 0, let data = document.dataRepresentation() else {
      throw LocalPDFProcessor.ProcessingError.noOutput
    }
    return try save(data, name: "Images", extension: "pdf")
  }

  private func save(_ data: Data, name: String, extension ext: String) throws -> URL {
    if let outputDirectory {
      let url = outputDirectory.appendingPathComponent(name).appendingPathExtension(ext)
      try data.write(to: url, options: .atomic)
      return url
    }
    let panel = NSSavePanel()
    if let type = UTType(filenameExtension: ext) { panel.allowedContentTypes = [type] }
    panel.nameFieldStringValue = name + "." + ext
    guard panel.runModal() == .OK, let url = panel.url else { throw CancellationError() }
    try data.write(to: url, options: .atomic)
    return url
  }
}
