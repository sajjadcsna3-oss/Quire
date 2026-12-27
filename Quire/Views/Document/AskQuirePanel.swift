import NaturalLanguage
import PDFKit
import SwiftUI

struct AskQuirePanel: View {
  let document: DocumentRecord
  @Binding var page: Int
  var onClose: () -> Void = {}
  @AppStorage("quire.onDevice") private var onDevice = true
  @AppStorage("quire.askCloud") private var askCloud = true
  @State private var consent = false
  @State private var pending = ""
  @State private var busy = false
  @State private var error: String?
  @State private var cloudReplies: [(String, CloudDocumentAI.Answer)] = []
  @State private var query = ""
  @State private var paragraphs: [Passage] = []
  @State private var messages: [Reply] = []
  private struct Passage {
    let page: Int
    let text: String
  }
  private struct Reply: Identifiable {
    let id = UUID()
    let question: String
    let passages: [Passage]
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        QuireLabel("Quire Intelligence", systemImage: "sparkles")
              .font(.system(size: 13, weight: .semibold))
        Spacer()
        Button(action: onClose) { QuireIcon(symbol: "xmark")
        .frame(width: 26, height: 26) }
        .buttonStyle(QuireButtonStyle())
        .help("Close Ask Quire")
      }
      Text(
        (onDevice ? "On-device · " : "Cloud AI · ") + String(Set(paragraphs.map(\.page)).count)
          + " pages indexed"
      )
      .font(.caption)
      ScrollView {
        VStack(alignment: .leading, spacing: 10) {
          if let first = paragraphs.first {
            Text("DOCUMENT EXCERPT")
            .font(.caption.bold())
            citation(first)
          }
    ForEach(messages) { reply in
        Text(reply.question)
        .padding(9)
        .background(Color.quirePurple, in: RoundedRectangle(cornerRadius: 9))
        .frame(maxWidth: .infinity, alignment: .trailing)
            if reply.passages.isEmpty { Text("No matching passage found.")
                .font(.caption) }
            ForEach(reply.passages.indices, id: \.self) { citation(reply.passages[$0]) }
          }
          ForEach(cloudReplies.indices, id: \.self) { index in
            Text(cloudReplies[index].0)
                  .font(.caption.bold())
            Text(cloudReplies[index].1.text)
                  .font(.caption).textSelection(.enabled)
            HStack {
              ForEach(cloudReplies[index].1.pages, id: \.self) { number in
                Button("p. \(number)") { page = number }
                      .buttonStyle(QuireButtonStyle())
              }
            }
          }
        }
      }
      if busy { ProgressView("Getting answer…") }
      if let error { Text(error)
          .font(.caption)
          .foregroundStyle(.orange) }
      HStack {
        ForEach(["Summarize this document", "List key dates"], id: \.self) { prompt in
          Button(prompt) { ask(prompt) }
                .font(.caption2)
        }
      }
      HStack {
        TextField("Ask about this document…", text: $query)
              .textFieldStyle(.roundedBorder)
              .onSubmit
        { ask(query) }
        Button("Send") { ask(query) }.disabled(
          query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
      }
    }
    .disabled(busy)
    .padding(15)
    .foregroundStyle(.white)
    .background(Color(white: 0.13))
    .alert("Use cloud AI?", isPresented: $consent) {
        Button("Cancel", role: .cancel) {}
        Button("Send document text") { sendCloud(pending) }
      } message: {
        Text(
          "This sends text from this PDF and your question through the secure Cloudflare server to OpenAI. You can change cloud permissions in Preferences."
        )
      }
      .task(id: document.fileURL) {
        guard let url = document.fileURL, let pdf = PDFDocument(url: url) else { return }
        var indexed = [Passage]()
        for i in 0..<pdf.pageCount {
          let tokenizer = NLTokenizer(unit: .sentence)
          let text = pdf.page(at: i)?.string ?? ""
          tokenizer.string = text
          tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
            indexed.append(Passage(page: i + 1, text: String(text[range])))
            return true
          }
        }
        paragraphs = indexed
      }
  }

  private func citation(_ passage: Passage) -> some View {
    Button {
      page = passage.page
    } label: {
      VStack(alignment: .leading, spacing: 6) {
        Text(passage.text)
              .font(.caption)
              .lineLimit(8)
        Text("↪ p. " + String(passage.page))
              .font(.caption2.bold())
              .foregroundStyle(.cyan)
      }
    .padding(10)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 9))
    }
    .buttonStyle(QuireButtonStyle())
  }

  private func sendCloud(_ prompt: String) {
    guard let url = document.fileURL else { return }
    busy = true
    error = nil
    Task { @MainActor in
      defer { busy = false }
      do {
        let answer = try await CloudDocumentAI().ask(prompt, file: url)
        cloudReplies.append((prompt, answer))
        query = ""
      } catch { self.error = error.localizedDescription }
    }
  }

  private func ask(_ question: String) {
    let prompt = question.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !prompt.isEmpty else { return }
    if !onDevice {
      if askCloud {
        pending = prompt
        consent = true
      } else {
        sendCloud(prompt)
      }
      return
    }
    let words = Set(
      prompt.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    )
    .subtracting([
      "what", "when", "must", "the", "are", "is", "i", "do", "this", "give", "my", "a", "in",
      "could",
    ])
    let ranked = paragraphs.enumerated().compactMap { index, passage -> (Int, Int, Passage)? in
      let text = passage.text.lowercased()
      let score: Int
      switch prompt {
      case "Summarize this document": score = 1
      case "List key dates":
        score =
          text.range(of: #"\b(?:19|20)\d{2}\b|\b\d{1,2}/\d{1,2}"#, options: .regularExpression)
            == nil ? 0 : 1
      default: score = words.filter { text.contains($0) }.count
      }
      return score > 0 ? (score, index, passage) : nil
    }.sorted { $0.0 == $1.0 ? $0.1 < $1.1 : $0.0 > $1.0 }
    messages.append(Reply(question: prompt, passages: ranked.prefix(3).map { $0.2 }))
    query = ""
  }
}

struct AskQuirePreview: PreviewProvider {
  static var previews: some View {
    AskQuirePanel(document: DocumentRecord.samples[0], page: .constant(1)).frame(
      width: 315, height: 700)
  }
}
