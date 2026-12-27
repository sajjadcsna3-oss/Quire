import SwiftUI

struct PremiumView: View {
  @Environment(\.dismiss) private var dismiss
  @ObservedObject private var store = PremiumStore.shared
  @State private var info: String?
  @State private var plan = "Annual"
  var body: some View {
    HStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 18) {
        QuireLabel("Quire Premium", systemImage: "crown.fill").foregroundStyle(.white.opacity(0.7))
        Text("Convert all your files at once.").font(.system(size: 28, weight: .bold))
          .foregroundStyle(.white)
        ForEach(
          [
            "Unlimited conversions", "Advanced editing", "Quire Intelligence", "Batch processing",
            "OCR recognition", "Smart Workspace",
          ], id: \.self
        ) { Text("✦   \($0)").font(.system(size: 12)).foregroundStyle(.white) }
        Spacer()
      }.padding(24).frame(width: 280, alignment: .leading).background(
        LinearGradient(
          colors: [.indigo, Color(red: 0.12, green: 0.09, blue: 0.43)], startPoint: .topLeading,
          endPoint: .bottomTrailing))
      VStack(alignment: .leading, spacing: 15) {
        Button {
          dismiss()
        } label: {
          QuireLabel("Back", systemImage: "chevron.left").font(.system(size: 11, weight: .medium))
        }.buttonStyle(QuireButtonStyle()).foregroundStyle(Color.quireMuted)
        Text("Choose your plan").font(.system(size: 19, weight: .bold))
        planRow("Annual", "$49.99 / year", "Save 48%")
        planRow("Monthly", "$7.99 / month", "Billed monthly")
        VStack(alignment: .leading, spacing: 9) {
          Text("How your trial works").font(.system(size: 11, weight: .bold))
          HStack {
            timeline("Today", "Full access, $0")
            timeline("Nov 20", "We remind you")
            timeline("Nov 22", "$49.99/year")
          }
        }.padding(14).background(Color.quireSidebar, in: RoundedRectangle(cornerRadius: 10))
        PrimaryButton(title: "Start 7-Day Free Trial") {
          Task { await store.purchase(annual: plan == "Annual") }
        }.disabled(store.busy).frame(maxWidth: .infinity, alignment: .center)
        Text("Free for 7 days, then renews automatically. Manage or cancel in System Settings.")
          .font(.system(size: 9)).foregroundStyle(Color.quireMuted).multilineTextAlignment(.center)
        HStack {
          Button("Restore Purchases") { Task { await store.restore() } }
          Spacer()
          Link(
            "Terms",
            destination: URL(
              string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
          Spacer()
          Button("Privacy") {
            info = "PDF processing takes place on this Mac. Purchases are handled by the App Store."
          }
          Spacer()
          Button("Not now") { dismiss() }
        }.font(.system(size: 9)).buttonStyle(QuireButtonStyle()).foregroundStyle(Color.quirePurple)
      }.padding(24).frame(maxWidth: .infinity, alignment: .leading).background(Color.quireCanvas)
    }
    .task { await store.load() }
    .onChange(of: store.entitled) { _, active in if active { dismiss() } }
    .alert(
      "Quire Premium",
      isPresented: Binding(
        get: { info != nil || store.notice != nil },
        set: {
          if !$0 {
            info = nil
            store.notice = nil
          }
        })
    ) {
      Button("OK") {}
    } message: {
      Text(info ?? store.notice ?? "")
    }
  }
  private func planRow(_ name: String, _ price: String, _ detail: String) -> some View {
    Button {
      plan = name
    } label: {
      HStack {
        QuireIcon(symbol: plan == name ? "largecircle.fill.circle" : "circle").foregroundStyle(
          Color.quirePurple)
        VStack(alignment: .leading) {
          Text(name).font(.system(size: 12, weight: .bold))
          Text(detail).font(.system(size: 9)).foregroundStyle(Color.quireMuted)
        }
        Spacer()
        Text(price).font(.system(size: 14, weight: .bold))
      }.padding(12).background(.white, in: RoundedRectangle(cornerRadius: 11)).overlay(
        RoundedRectangle(cornerRadius: 11).stroke(
          plan == name ? Color.quirePurple : Color.quireLine, lineWidth: plan == name ? 1.5 : 0.8))
    }.buttonStyle(QuireButtonStyle())
  }
  private func timeline(_ title: String, _ detail: String) -> some View {
    VStack(alignment: .leading) {
      Text(title).font(.system(size: 9, weight: .bold))
      Text(detail).font(.system(size: 8)).foregroundStyle(Color.quireMuted)
    }.frame(maxWidth: .infinity, alignment: .leading)
  }
}

struct PremiumPreview: PreviewProvider {
  static var previews: some View {
    PremiumView()
      .frame(width: 700, height: 490)
  }
}
