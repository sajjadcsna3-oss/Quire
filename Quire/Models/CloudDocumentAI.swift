import FirebaseAuth
import FirebaseCore
import Foundation
import PDFKit

struct CloudDocumentAI {
  struct Answer {
    let text: String
    let pages: [Int]
  }

  func ask(_ question: String, file: URL) async throws -> Answer {
    guard let endpoint = URL(string: CloudAIConfiguration.endpoint), endpoint.scheme == "https",
      endpoint.host != nil
    else {
      throw failure("Ask Quire backend is not configured yet.")
    }
    guard !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, question.count <= 2000
    else {
      throw failure("Enter a question of 2,000 characters or fewer.")
    }
    guard FirebaseApp.app() != nil else { throw failure("Firebase is not configured.") }
    guard let document = PDFDocument(url: file), !document.isLocked else {
      throw failure("Open a readable PDF first.")
    }
    guard document.pageCount <= 200 else { throw failure("Choose a PDF with 200 pages or fewer.") }
    let pages = (0..<document.pageCount).compactMap { index -> [String: Any]? in
      guard let text = document.page(at: index)?.string,
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      else { return nil }
      return ["page": index + 1, "text": text]
    }
    guard !pages.isEmpty else { throw failure("This PDF has no readable text. Run OCR first.") }
    guard pages.reduce(0, { $0 + (($1["text"] as? String)?.count ?? 0) }) <= 180000 else {
      throw failure("This PDF exceeds the 180,000 character limit. Extract a smaller set of pages.")
    }
    if Auth.auth().currentUser == nil { _ = try await Auth.auth().signInAnonymously() }
    guard let user = Auth.auth().currentUser else {
      throw failure("Could not sign in. Please retry.")
    }
    let token = try await user.getIDToken()
    var request = URLRequest(url: endpoint)
    request.httpMethod = "POST"
    request.timeoutInterval = 120
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONSerialization.data(withJSONObject: [
      "question": question, "pages": pages,
    ])
    let (body, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse else { throw failure("Invalid server response.") }
    let data = (try? JSONSerialization.jsonObject(with: body)) as? [String: Any]
    guard http.statusCode == 200 else {
      throw failure(
        data?["error"] as? String
          ?? "Ask Quire could not complete this request (\(http.statusCode)).")
    }
    guard let answer = data?["answer"] as? String, !answer.isEmpty,
      let citations = data?["citations"] as? [Int]
    else { throw failure("The service returned an invalid response.") }
    let suppliedPages = Set(pages.compactMap { $0["page"] as? Int })
    return Answer(
      text: answer, pages: Array(Set(citations.filter { suppliedPages.contains($0) })).sorted())
  }

  private func failure(_ message: String) -> NSError {
    NSError(domain: "QuireAI", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
  }
}
