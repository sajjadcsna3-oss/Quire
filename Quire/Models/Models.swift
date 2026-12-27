import Foundation

enum SidebarDestination: String, CaseIterable, Identifiable {
  case home = "Home"
  case allDocuments = "All Documents"
  case favorites = "Favorites"
  case invoices = "Invoices"
  case workspace = "Workspace"
  case openDocuments = "Open Documents"
  case convert = "Convert"
  case merge = "Merge & Split"
  case compress = "Compress"
  case ocr = "OCR"
  var id: String { rawValue }
  var symbol: String {
    switch self {
    case .home: "house.fill"
    case .allDocuments: "doc.text"
    case .favorites: "star"
    case .invoices: "doc.text"
    case .workspace: "sparkles"
    case .openDocuments: "book.closed"
    case .convert: "arrow.left.arrow.right"
    case .merge: "square.stack.3d.up"
    case .compress: "arrow.down.right.and.arrow.up.left"
    case .ocr: "viewfinder"
    }
  }
  var isTool: Bool { [.convert, .merge, .compress, .ocr].contains(self) }
}

struct DocumentRecord: Identifiable, Equatable, Codable {
  var id = UUID()
  var title: String
  var kind: String
  var size: String
  var modified: String
  var tags: [String]
  var isFavorite: Bool
  var fileURL: URL? = nil
  static let samples: [DocumentRecord] = [
    .init(
      title: "Harbor St. Lease Agreement", kind: "Contract", size: "2.4 MB",
      modified: "Today, 9:41", tags: ["lease", "renewal"], isFavorite: true),
    .init(
      title: "Q3 Board Deck — Final", kind: "Presentation", size: "18.6 MB", modified: "Yesterday",
      tags: ["q3", "board"], isFavorite: true),
    .init(
      title: "Invoice INV-20481", kind: "Invoice", size: "188 KB", modified: "Nov 11",
      tags: ["tax", "northwind"], isFavorite: false),
    .init(
      title: "Attention in Long-Form Reading", kind: "Research", size: "4.0 MB", modified: "Nov 9",
      tags: ["thesis"], isFavorite: false),
    .init(
      title: "Lisbon Itinerary", kind: "Travel", size: "640 KB", modified: "Nov 6",
      tags: ["lisbon"], isFavorite: false),
    .init(
      title: "W-9 Request — Northwind", kind: "Invoice", size: "312 KB", modified: "Today, 8:02",
      tags: ["tax", "northwind"], isFavorite: false),
  ]
}

struct ProjectRecord: Identifiable, Codable {
  var id = UUID()
  var name: String
  var category: String
  var count: Int
  var done: Int
  var documentIDs: [UUID]? = nil
  var reviewedIDs: Set<UUID>? = nil
  var archived: Bool? = nil
  var tint: String
  static let samples = [
    ProjectRecord(
      name: "Move to Harbor St.", category: "Home Purchase", count: 7, done: 5, tint: "indigo"),
    ProjectRecord(
      name: "Northwind Q4", category: "Studio Clients", count: 5, done: 2, tint: "green"),
  ]
}

enum ToolKind: String, CaseIterable, Identifiable {
  case convert = "PDF to Word"
  case excel = "PDF to Excel"
  case powerpoint = "PDF to PowerPoint"
  case image = "PDF to Image"
  case images = "Images to PDF"
  case merge = "Merge"
  case compress = "Compress"
  case ocr = "OCR"
  var id: String { rawValue }
  var symbol: String {
    switch self {
    case .convert: "doc.text"
    case .excel: "tablecells"
    case .powerpoint: "rectangle.on.rectangle"
    case .image: "photo"
    case .images: "doc.on.doc"
    case .merge: "square.stack.3d.up"
    case .compress: "arrow.down.right.and.arrow.up.left"
    case .ocr: "viewfinder"
    }
  }
}
