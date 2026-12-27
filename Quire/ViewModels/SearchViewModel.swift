import Foundation
import PDFKit

struct SearchViewModel {
  func matches(_ documents: [DocumentRecord], query: String) -> [DocumentRecord] {
    guard !query.isEmpty else { return documents }
    return documents.filter {
      $0.title.localizedCaseInsensitiveContains(query)
        || $0.kind.localizedCaseInsensitiveContains(query)
        || $0.tags.contains { $0.localizedCaseInsensitiveContains(query) }
        || ($0.fileURL.flatMap { PDFDocument(url: $0)?.string }?.localizedCaseInsensitiveContains(
          query) == true)
    }
  }
}
