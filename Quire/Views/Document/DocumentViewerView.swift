import PDFKit
import SwiftUI

struct DocumentViewerView: View {
  @EnvironmentObject private var state: AppState
  let document: DocumentRecord
  @StateObject private var editing = PDFEditingSession()
  @State private var mode = "Read"
  @State private var page = 1
  @State private var zoom: CGFloat = 1.25
  @State private var showAI = false
  @State private var night = false
  @State private var thumbnails = true
  @State private var searching = false
  @State private var query = ""
  @State private var matches: [PDFSelection] = []
  @State private var matchIndex = 0
  private var pageCount: Int { max(1, editing.document?.pageCount ?? 1) }

  var body: some View {
    VStack(spacing: 0) {
      tabs
      controls
      if mode == "Annotate" {
        AnnotationToolbarView(onAction: editing.annotate, onColor: { editing.ink = NSColor($0) })
      }
      HStack(spacing: 0) {
        if mode == "Pages", let pdf = editing.document {
          PagesView(document: pdf, currentPage: $page, session: editing)
        } else {
          if thumbnails { thumbnailList }
          ZStack(alignment: .topTrailing) {
            if let url = document.fileURL {
              PDFKitReaderView(
                url: url, pageIndex: $page, zoom: $zoom, nightMode: night, editing: editing)
            } else {
              ContentUnavailableView("Open a PDF", systemImage: "doc")
            }
            if searching { searchBox.padding(14) }
          }
        }
        if showAI {
          AskQuirePanel(document: document, page: $page, onClose: { showAI = false }).frame(
            width: 340)
        }
      }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }.background(Color.quireCanvas)
      .alert(
        "PDF Editor",
        isPresented: Binding(
          get: { editing.message != nil }, set: { if !$0 { editing.message = nil } })
      ) {
        Button("OK") { editing.message = nil }
      } message: {
        Text(editing.message ?? "")
      }
      .onAppear {
        editing.document = document.fileURL.flatMap(PDFDocument.init(url:))
        if UserDefaults.standard.object(forKey: "quire.reopen") as? Bool != false {
          page = max(
            1,
            min(
              pageCount,
              UserDefaults.standard.integer(forKey: "quire.page." + document.id.uuidString)))
        }
        night =
          UserDefaults.standard.bool(forKey: "quire.nightReading")
          && !(7..<19).contains(Calendar.current.component(.hour, from: Date()))
        if UserDefaults.standard.string(forKey: "quire.zoom") == "100%" { zoom = 1 }
        mode = state.viewerMode
        showAI = state.viewerAsk
      }
      .onChange(of: page) { _, value in
        page = max(1, min(pageCount, value))
        UserDefaults.standard.set(page, forKey: "quire.page." + document.id.uuidString)
      }
      .onChange(of: query) { _, _ in find() }
  }

  private var tabs: some View {
    HStack(spacing: 0) {
      Button {
        state.selectedDocument = nil
      } label: {
        QuireLabel("Library", systemImage: "books.vertical").padding(.horizontal, 12).frame(
          height: 34)
      }.foregroundStyle(Color.quirePurple)
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 2) {
          ForEach(state.documents.filter { state.openDocumentIDs.contains($0.id) }) { file in
            HStack(spacing: 8) {
              Button {
                state.open(file)
              } label: {
                HStack {
                  Image("pdf")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 14)
                  Text(file.title)
                        .lineLimit(1)
                }.frame(maxWidth: .infinity, alignment: .leading)
                      .frame(height: 34)
                      .contentShape(Rectangle())
              }
              Button {
                state.closeDocument(file.id)
              } label: {
                QuireIcon(symbol: "xmark")
                      .frame(width: 20, height: 26)
              }
              .help("Close document")
            }
            .padding(.horizontal, 10)
                  .frame(width: 195).background(
              file.id == document.id ? Color.quireCanvas : .clear,
              in: UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8))
          }
          Button {
            state.importFiles()
          } label: {
            QuireIcon(symbol: "plus").frame(width: 30, height: 32)
          }.help("Open PDF")
        }
      }
    }
    .font(.system(size: 11))
    .buttonStyle(QuireButtonStyle())
    .padding(.leading, 72)
    .background(Color.quireSidebar)
  }

  private var controls: some View {
    HStack(spacing: 12) {
      Button {
        thumbnails.toggle()
      } label: {
        QuireIcon(symbol: "pages")
    .frame(width: 24, height: 30)
      }
    .help("Toggle thumbnails")
      Button {
        page -= 1
      } label: {
        QuireIcon(symbol: "chevron.left")
      }.disabled(page <= 1)
      TextField("Page", value: $page, format: .number)
            .textFieldStyle(.roundedBorder)
            .frame(width: 30)
      Text("of \(pageCount)")
            .foregroundStyle(Color.quireMuted)
      Button {
        page += 1
      } label: {
        QuireIcon(symbol: "chevron.right")
      }.disabled(page >= pageCount)
      Button("−") { zoom = max(0.4, zoom - 0.1) }
            .frame(width: 20, height: 28)
      Text("\(Int(zoom * 100))%")
      Button("+") { zoom = min(3, zoom + 0.1) }
            .frame(width: 20, height: 28)
      Spacer(minLength: 8)
      HStack(spacing: 0) {
        ForEach(["Read", "Annotate", "Pages"], id: \.self) { item in
          Button {
            mode = item
          } label: {
            Text(item)
                  .frame(width: 62, height: 24)
                  .background(mode == item ? Color.white : .clear, in: RoundedRectangle(cornerRadius: 6))
          }
        }
      }
      .padding(3)
      .background(Color.quireSidebar, in: RoundedRectangle(cornerRadius: 8))
      Spacer(minLength: 8)
      Button {
        night.toggle()
      } label: {
        QuireLabel(night ? "Night" : "Paper", systemImage: "book")
      }
      Button {
        searching.toggle()
      } label: {
        QuireIcon(symbol: "magnifyingglass")
              .frame(width: 24, height: 28)
      }
      .keyboardShortcut("f")
      .help("Find in document")
      Menu {
        Button("Export Copy…") { editing.export(name: document.title + "-edited.pdf") }
      } label: {
        QuireIcon(symbol: "extract")
      }
      .menuStyle(.borderlessButton)
      .frame(width: 22)
      .help("Export")
      Button {
        showAI.toggle()
      } label: {
        QuireLabel("Ask Quire", systemImage: "sparkles")
              .padding(.horizontal, 10)
              .frame(height: 26)
          .foregroundStyle(.white).background(
            Color.quirePurple, in: RoundedRectangle(cornerRadius: 6))
      }
      .keyboardShortcut("j")
    }
    .font(.system(size: 11))
    .buttonStyle(QuireButtonStyle())
    .padding(.horizontal, 14)
    .frame(height: 43)
  }

  private var thumbnailList: some View {
    ScrollViewReader { proxy in
      ScrollView {
        LazyVStack(spacing: 16) {
          ForEach(0..<(editing.document?.pageCount ?? 0), id: \.self) { index in
            if let pdfPage = editing.document?.page(at: index) {
              Button {
                page = index + 1
              } label: {
                VStack(spacing: 6) {
                  Image(
                    nsImage: pdfPage.thumbnail(of: CGSize(width: 144, height: 188), for: .cropBox)
                  )
                  
   .resizable()
   .scaledToFit()
   .frame(width: 72, height: 94)
   .background(.white)
   .clipShape(RoundedRectangle(cornerRadius: 2))
   .padding(3)
   .overlay(RoundedRectangle(cornerRadius: 5)
    .stroke(page == index + 1 ? Color.quirePurple : .clear, lineWidth: 2))
    Text("\(index + 1)")
        .font(.system(size: 10))
        .foregroundStyle(page == index + 1 ? Color.quirePurple : Color.quireMuted)
        }
    .frame(width: 110).contentShape(Rectangle())}
    .buttonStyle(QuireButtonStyle()).id(index + 1)
            }
          }
        }
        .padding(.vertical, 12)
      }
      .onChange(of: page) { _, value in withAnimation { proxy.scrollTo(value) } }
    }
    .frame(width: 134)
    .background(Color.quireSidebar)
  }

  private var searchBox: some View {
    HStack(spacing: 8) {
      QuireIcon(symbol: "magnifyingglass")
      TextField("Find", text: $query)
            .textFieldStyle(.plain)
            .onSubmit { nextMatch() }
      Text(matches.isEmpty ? "0 results" : "\(matchIndex + 1) of \(matches.count)")
            .foregroundStyle(
        Color.quireMuted)
      Button {
        nextMatch()
      } label: {
        QuireIcon(symbol: "chevron.right")
      }.disabled(matches.isEmpty)
      Button {
        searching = false
        query = ""
        editing.view?.highlightedSelections = nil
      }
    label: {
        QuireIcon(symbol: "xmark")
      }
    }
    .font(.system(size: 11))
    .padding(10)
    .frame(width: 300)
    .background(
    .white, in: RoundedRectangle(cornerRadius: 10)
    )
    .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
    .buttonStyle(QuireButtonStyle())
  }
  private func find() {
    matches =
      query.isEmpty ? [] : editing.document?
          .findString(query, withOptions: .caseInsensitive) ?? []
    matchIndex = 0
    matches.forEach { $0.color = NSColor.systemYellow.withAlphaComponent(0.4) }
    editing.view?.highlightedSelections = matches
    revealMatch()
  }
  private func nextMatch() {
    if !matches.isEmpty {
      matchIndex = (matchIndex + 1) % matches.count
      revealMatch()

    }
  }
  private func revealMatch() {
    guard matches.indices.contains(matchIndex), let pdfPage = matches[matchIndex].pages.first,
      let pdf = editing.document
    else { return }
    page = pdf.index(for: pdfPage) + 1
    editing.view?.go(to: matches[matchIndex])
  }
}
#Preview {
  DocumentViewerView(document: DocumentRecord.samples[0]).environmentObject(AppState()).frame(
    width: 1240, height: 790)
}
