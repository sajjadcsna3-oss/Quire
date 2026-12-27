import Combine
import Foundation
import StoreKit

@MainActor
final class PremiumStore: ObservableObject {
  static let shared = PremiumStore()
  @Published var products: [Product] = []
  @Published var entitled = false
  @Published var notice: String?
  @Published var busy = false
  private let ids = ["quire.premium.annual", "quire.premium.monthly"]

  func load() async {
    do { products = try await Product.products(for: ids) } catch {
      notice = error.localizedDescription
    }
    await refresh()
  }

  func refresh() async {
    var active = false
    for await result in Transaction.currentEntitlements {
      if case .verified(let transaction) = result, ids.contains(transaction.productID),
        transaction.revocationDate == nil
      {
        active = true
      }
    }
    entitled = active
  }

  func purchase(annual: Bool) async {
    guard !busy else { return }
    busy = true
    defer { busy = false }
    await load()
    guard let product = products.first(where: { $0.id == ids[annual ? 0 : 1] }) else {
      notice = "This subscription is unavailable in the App Store."
      return
    }
    do {
      switch try await product.purchase() {
      case .success(.verified(let transaction)):
        await transaction.finish()
        await refresh()
      case .success(.unverified(_, let error)): notice = error.localizedDescription
      case .pending: notice = "Your purchase is awaiting approval."
      case .userCancelled: break
      @unknown default: notice = "The App Store could not complete this purchase."
      }
    } catch { notice = error.localizedDescription }
  }

  func restore() async {
    do {
      try await AppStore.sync()
      await refresh()
      notice =
        entitled ? "Your subscription has been restored." : "No active subscription was found."
    } catch { notice = error.localizedDescription }
  }
}
