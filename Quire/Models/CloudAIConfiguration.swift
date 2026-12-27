import Foundation

/// Public service address only. OpenAI credentials never belong in the app bundle.
enum CloudAIConfiguration {
  // Public Worker endpoint; OpenAI credentials stay in Cloudflare Worker secrets.
  static let endpoint = "https://quire-ai.sajjadcsna3.workers.dev/ask"
}
