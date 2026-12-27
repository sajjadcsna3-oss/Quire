import AppKit
import PDFKit

@main
struct ToolValidation {
    static func main() throws {
        let directory = URL(fileURLWithPath: "/private/tmp/QuireValidation")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let source = directory.appendingPathComponent("Validation Lease.pdf")
        var bounds = CGRect(x: 0, y: 0, width: 612, height: 792)
        let context = CGContext(source as CFURL, mediaBox: &bounds, nil)!
        for number in 1...2 {
            context.beginPDFPage(nil)
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
            let text = "VALIDATION LEASE - PAGE \(number)\n\nRent: $1,200 per month.\nRenewal date: January 15, 2027.\nThis is a synthetic PDF for Quire testing.\nTenant signature: __________________"
            (text as NSString).draw(in: CGRect(x: 54, y: 350, width: 500, height: 350), withAttributes: [.font: NSFont.systemFont(ofSize: 19), .foregroundColor: NSColor.black])
            NSGraphicsContext.restoreGraphicsState()
            context.endPDFPage()
        }
        context.closePDF()
        let processor = LocalPDFProcessor(outputDirectory: directory)
        let converter = DocumentConverter(outputDirectory: directory)
        let original = PDFDocument(url: source)!
        precondition(original.pageCount == 2 && original.string!.contains("1,200"))
        let merged = try processor.merge([source, source])
        precondition(PDFDocument(url: merged)?.pageCount == 4)
        let split = try processor.split(source, pages: IndexSet(integer: 1))
        precondition(PDFDocument(url: split)?.pageCount == 1)
        precondition(PDFDocument(url: split)?.string?.contains("PAGE 2") == true)
        let optimized = try processor.rewrite(source)
        precondition(PDFDocument(url: optimized)?.pageCount == 2)
        precondition(PDFDocument(url: optimized)?.string?.contains("1,200") == true)
        let text = try processor.extractText(source)
        precondition(text.contains("January 15, 2027"))
        let txt = try processor.saveText(text, beside: source)
        let reopenedText = try String(contentsOf: txt, encoding: .utf8)
        precondition(reopenedText == text)
        for tool in [ToolKind.convert, .excel, .powerpoint, .image] {
            let output = try converter.convert(source, to: tool, recognizeText: true)
            let process = Process(); process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip"); process.arguments = ["-t", output.path]
            process.standardOutput = FileHandle.nullDevice; try process.run(); process.waitUntilExit(); precondition(process.terminationStatus == 0)
            print("PASS export and archive integrity: \(output.lastPathComponent)")
        }
        let image = original.page(at: 0)!.thumbnail(of: CGSize(width: 612, height: 792), for: .mediaBox)
        let png = NSBitmapImageRep(data: image.tiffRepresentation!)!.representation(using: .png, properties: [:])!
        let pngURL = directory.appendingPathComponent("Rendered-page.png"); try png.write(to: pngURL)
        let imagePDF = try converter.imagesToPDF([pngURL])
        precondition(PDFDocument(url: imagePDF)?.pageCount == 1)
        let ocr = try processor.extractText(imagePDF)
        precondition(ocr.contains("VALIDATION"))
        do { _ = try processor.split(source, pages: IndexSet()); fatalError("Empty extraction accepted") } catch {}
        do { _ = try processor.merge([pngURL]); fatalError("Invalid PDF accepted") } catch {}
        print("PASS merge, split, compression, text, OCR, images-to-PDF and invalid inputs")
        print("Artifacts: \(directory.path)")
    }
}
