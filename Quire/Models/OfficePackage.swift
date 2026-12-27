import Foundation
import PDFKit

nonisolated struct OfficePackage {
  let folder: URL
  private let office = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
  private let schema = "http://schemas.openxmlformats.org/"
  func write(_ data: Data, _ path: String) throws {
    let url = folder.appendingPathComponent(path)
    try FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try data.write(to: url)
  }

  private func xml(_ path: String, _ value: String) throws { try write(Data(value.utf8), path) }

  private func relations(_ path: String, _ values: [(String, String)]) throws {
    let entries = values.enumerated().map { index, item in
      "<Relationship Id='r\(index+1)' Type='\(office)/\(item.0)' Target='\(item.1)'/>"
    }.joined()
    try xml(
      path, "<Relationships xmlns='\(schema)package/2006/relationships'>\(entries)</Relationships>")
  }

  private func types(_ entries: [(String, String)]) throws {
    let overrides = entries.map {
      "<Override PartName='/\($0.0)' ContentType='application/vnd.openxmlformats-officedocument.\($0.1)+xml'/>"
    }.joined()
    try xml(
      "[Content_Types].xml",
      "<Types xmlns='\(schema)package/2006/content-types'><Default Extension='rels' ContentType='application/vnd.openxmlformats-package.relationships+xml'/><Default Extension='png' ContentType='image/png'/>\(overrides)</Types>"
    )
  }

  func workbook(_ pages: [String]) throws {
    let ns = schema + "spreadsheetml/2006/main"
    var overrides = [("xl/workbook.xml", "spreadsheetml.sheet.main")]
    var sheets = ""
    var links = [(String, String)]()
    for (index, text) in pages.enumerated() {
      let id = index + 1
      let path = "worksheets/sheet\(id).xml"
      sheets += "<sheet name='Page \(id)' sheetId='\(id)' r:id='r\(id)'/>"
      links.append(("worksheet", path))
      overrides.append(("xl/" + path, "spreadsheetml.worksheet"))
      let rows = text.components(separatedBy: .newlines).map { line in
        let cells = line.components(separatedBy: "\t").map { value in
          let clean = value.components(separatedBy: .controlCharacters).joined()
            .replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(
              of: "<", with: "&lt;"
            ).replacingOccurrences(of: ">", with: "&gt;")
          return "<c t='inlineStr'><is><t xml:space='preserve'>\(clean)</t></is></c>"
        }.joined()
        return "<row>\(cells)</row>"
      }.joined()
      try xml("xl/" + path, "<worksheet xmlns='\(ns)'><sheetData>\(rows)</sheetData></worksheet>")
    }
    try xml(
      "xl/workbook.xml",
      "<workbook xmlns='\(ns)' xmlns:r='\(office)'><sheets>\(sheets)</sheets></workbook>")
    try relations("_rels/.rels", [("officeDocument", "xl/workbook.xml")])
    try relations("xl/_rels/workbook.xml.rels", links)
    try types(overrides)
  }

  func presentation(_ pdf: PDFDocument) throws {
    let ns = schema + "presentationml/2006/main"
    let attrs = "xmlns:p='\(ns)' xmlns:a='\(schema)drawingml/2006/main' xmlns:r='\(office)'"
    let size = pdf.page(at: 0)!.bounds(for: .cropBox).size
    let width = 9_144_000
    let height = Int(Double(width) * size.height / max(1, size.width))
    var ids = ""
    let tree =
      "<p:spTree><p:nvGrpSpPr><p:cNvPr id='1' name=''/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/></p:spTree>"
    let colors =
      "<p:clrMap bg1='lt1' tx1='dk1' bg2='lt2' tx2='dk2' accent1='accent1' accent2='accent2' accent3='accent3' accent4='accent4' accent5='accent5' accent6='accent6' hlink='hlink' folHlink='folHlink'/>"
    let master = "slideMasters/slideMaster1.xml"
    let layout = "slideLayouts/slideLayout1.xml"
    guard let theme = Bundle.main.url(forResource: "PresentationTheme", withExtension: "xml") else {
      throw CocoaError(.fileNoSuchFile)
    }
    try write(Data(contentsOf: theme), "ppt/theme/theme1.xml")
    try xml(
      "ppt/" + master,
      "<p:sldMaster \(attrs)><p:cSld>\(tree)</p:cSld>\(colors)<p:sldLayoutIdLst><p:sldLayoutId id='2147483649' r:id='r1'/></p:sldLayoutIdLst><p:txStyles><p:titleStyle/><p:bodyStyle/><p:otherStyle/></p:txStyles></p:sldMaster>"
    )
    try xml(
      "ppt/" + layout,
      "<p:sldLayout \(attrs) type='blank' preserve='1'><p:cSld name='Blank'>\(tree)</p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sldLayout>"
    )
    try relations(
      "ppt/slideMasters/_rels/slideMaster1.xml.rels",
      [("slideLayout", "../" + layout), ("theme", "../theme/theme1.xml")])
    try relations("ppt/slideLayouts/_rels/slideLayout1.xml.rels", [("slideMaster", "../" + master)])
    var overrides = [
      ("ppt/presentation.xml", "presentationml.presentation.main"),
      ("ppt/" + master, "presentationml.slideMaster"),
      ("ppt/" + layout, "presentationml.slideLayout"), ("ppt/theme/theme1.xml", "theme"),
    ]
    var links = [(String, String)]()
    for n in 1...pdf.pageCount {
      ids += "<p:sldId id='\(255+n)' r:id='r\(n)'/>"
      let path = "slides/slide\(n).xml"
      overrides.append(("ppt/" + path, "presentationml.slide"))
      links.append(("slide", path))
      try relations(
        "ppt/slides/_rels/slide\(n).xml.rels",
        [("image", "../media/page\(n).png"), ("slideLayout", "../" + layout)])
      try xml(
        "ppt/" + path,
        """
        <p:sld \(attrs)><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id='1' name=''/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/><p:pic><p:nvPicPr><p:cNvPr id='2' name='Page \(n)'/><p:cNvPicPr/><p:nvPr/></p:nvPicPr><p:blipFill><a:blip r:embed='r1'/><a:stretch><a:fillRect/></a:stretch></p:blipFill><p:spPr><a:xfrm><a:off x='0' y='0'/><a:ext cx='\(width)' cy='\(height)'/></a:xfrm><a:prstGeom prst='rect'><a:avLst/></a:prstGeom></p:spPr></p:pic></p:spTree></p:cSld></p:sld>
        """)
    }
    links.append(("slideMaster", master))
    try xml(
      "ppt/presentation.xml",
      "<p:presentation \(attrs)><p:sldMasterIdLst><p:sldMasterId id='2147483648' r:id='r\(links.count)'/></p:sldMasterIdLst><p:sldIdLst>\(ids)</p:sldIdLst><p:sldSz cx='\(width)' cy='\(height)'/><p:notesSz cx='6858000' cy='9144000'/></p:presentation>"
    )
    try types(overrides)
    try relations("_rels/.rels", [("officeDocument", "ppt/presentation.xml")])
    try relations("ppt/_rels/presentation.xml.rels", links)
  }

  func archive() throws -> Data {
    let target = folder.appendingPathExtension("zip")
    defer { try? FileManager.default.removeItem(at: target) }
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/zip")
    process.currentDirectoryURL = folder
    process.arguments = ["-q", "-r", target.path, "."]
    try process.run()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
    return try Data(contentsOf: target)
  }
}
