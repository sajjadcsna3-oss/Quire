import AppKit
import PDFKit
import UniformTypeIdentifiers
import Vision

nonisolated struct LocalPDFProcessor {
  var outputDirectory: URL? = nil
  enum ProcessingError: LocalizedError {
    case noFiles, invalidPDF, noOutput
    var errorDescription: String? {
      switch self {
      case .noFiles: "Add at least one PDF first."
      case .invalidPDF: "One of the selected files could not be read as a PDF."
      case .noOutput: "The operation did not produce an output file."
      }
    }
  }

  func merge(_ urls: [URL]) throws -> URL {
    guard !urls.isEmpty else { throw ProcessingError.noFiles }
    let output = PDFDocument()
    for url in urls {
      guard let source = PDFDocument(url: url), !source.isLocked, source.pageCount > 0 else {
        throw ProcessingError.invalidPDF
      }
      for index in 0..<source.pageCount {
        if let page = source.page(at: index) { output.insert(page, at: output.pageCount) }
      }
    }
    let destination = try savePanel(name: "Merged Document.pdf", type: .pdf)
    guard output.write(to: destination) else { throw ProcessingError.noOutput }
    return destination
  }

  func split(_ url: URL, pages: IndexSet) throws -> URL {
    guard let source = PDFDocument(url: url), !source.isLocked else {
      throw ProcessingError.invalidPDF
    }
    guard !pages.isEmpty, pages.allSatisfy({ $0 < source.pageCount }) else {
      throw ProcessingError.noOutput
    }
    let output = PDFDocument()
    for index in pages where index < source.pageCount {
      if let page = source.page(at: index) { output.insert(page, at: output.pageCount) }
    }
    let destination = try savePanel(name: "Extracted Pages.pdf", type: .pdf)
    guard output.write(to: destination) else { throw ProcessingError.noOutput }
    return destination
  }

  func rewrite(_ url: URL) throws -> URL {
    guard let document = PDFDocument(url: url), !document.isLocked, document.pageCount > 0 else {
      throw ProcessingError.invalidPDF
    }
    let destination = try savePanel(
      name: url.deletingPathExtension().lastPathComponent + "-optimized.pdf", type: .pdf)
    guard
      let optimized = document.dataRepresentation(options: [
        PDFDocumentWriteOption.saveImagesAsJPEGOption: true,
        PDFDocumentWriteOption.optimizeImagesForScreenOption: true,
      ])
    else { throw ProcessingError.noOutput }
    let original = try Data(contentsOf: url, options: .mappedIfSafe)
    try (optimized.count < original.count ? optimized : original).write(
      to: destination, options: .atomic)
    return destination
  }

  func extractText(_ url: URL, recognizeScans: Bool = true) throws -> String {
    guard let document = PDFDocument(url: url) else { throw ProcessingError.invalidPDF }
    var pages: [String] = []
    for index in 0..<document.pageCount {
      guard let page = document.page(at: index) else { continue }
      if let text = page.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        pages.append("Page \(index + 1)\n\(text)")
        continue
      }
      guard recognizeScans else { continue }
      let bounds = page.bounds(for: .mediaBox)
      let scale = min(2, 2400 / max(bounds.width, bounds.height))
      let size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
      guard
        let image = page.thumbnail(of: size, for: .mediaBox).cgImage(
          forProposedRect: nil, context: nil, hints: nil)
      else { continue }
      let request = VNRecognizeTextRequest()
      request.recognitionLevel = .accurate
      request.usesLanguageCorrection = true
      try VNImageRequestHandler(cgImage: image).perform([request])
      let recognized = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        .joined(separator: "\n")
      pages.append("Page \(index + 1)\n\(recognized)")
    }
    return pages.joined(separator: "\n\n")
  }

  func saveText(_ text: String, beside url: URL) throws -> URL {
    let destination = try savePanel(
      name: url.deletingPathExtension().lastPathComponent + "-ocr.txt", type: .plainText)
    try text.write(to: destination, atomically: true, encoding: .utf8)
    return destination
  }

  private func savePanel(name: String, type: UTType) throws -> URL {
    if let outputDirectory { return outputDirectory.appendingPathComponent(name) }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [type]
    panel.nameFieldStringValue = name
    guard panel.runModal() == .OK, let url = panel.url else { throw CancellationError() }
    return url
  }
}
