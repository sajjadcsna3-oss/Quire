import AppKit
import FirebaseAuth
import SwiftUI

struct PreferencesView: View {
  @Environment(\.dismiss) private var dismiss
  @ObservedObject private var store = PremiumStore.shared
  @State private var tab = "General"
  @State private var cloudUID: String?
  @State private var cloudIdentityError: String?
  @AppStorage("quire.appearance") private var appearance = "Auto"
  @AppStorage("quire.reopen") private var reopen = true
  @AppStorage("quire.autoTag") private var autoTag = true
  @AppStorage("quire.duplicates") private var duplicates = true
  @AppStorage("quire.onDevice") private var onDevice = true
  @AppStorage("quire.askCloud") private var askCloud = true
  @AppStorage("quire.crashReports") private var crashReports = false
  @AppStorage("quire.nightReading") private var nightReading = false
  @AppStorage("quire.zoom") private var zoom = "Fit width"
  private let tabs = ["General", "Reading", "Intelligence", "Account"]
  var body: some View {
    VStack(spacing: 0) {
      HStack {
        Button {
          dismiss()
        } label: {
          Circle().fill(Color(red: 1, green: 0.36, blue: 0.35)).frame(width: 11, height: 11).frame(
            width: 24, height: 24
          ).contentShape(Rectangle())
        }
        .buttonStyle(QuireButtonStyle()).accessibilityLabel("Close Preferences").keyboardShortcut(
          .cancelAction)
        Spacer()
        Text(tab).font(.system(size: 12, weight: .semibold))
        Spacer()
        Color.clear.frame(width: 24, height: 24)
      }.padding(.horizontal, 10).padding(.top, 6).background(Color.quireSidebar)
      HStack {
        ForEach(tabs, id: \.self) { item in
          Button {
            tab = item
          } label: {
            VStack(spacing: 6) {
              QuireIcon(
                symbol: item == "General"
                  ? "gearshape.fill"
                  : item == "Reading"
                    ? "book" : item == "Intelligence" ? "sparkles" : "person.crop.circle")
              Text(item).font(.system(size: 9))
            }.foregroundStyle(tab == item ? Color.quirePurple : Color.quireMuted).padding(10)
          }.buttonStyle(QuireButtonStyle())
        }
      }.frame(maxWidth: .infinity).background(Color.quireSidebar)
      Form {
        if tab == "General" {
          Picker("Appearance", selection: $appearance) {
            Text("Light").tag("Light")
            Text("Graphite").tag("Graphite")
            Text("Auto").tag("Auto")
          }
          Toggle("Reopen documents at last page", isOn: $reopen)
          Toggle("Auto-tag new documents", isOn: $autoTag)
          Toggle("Detect duplicates", isOn: $duplicates)
        } else if tab == "Intelligence" {
          Toggle("Process on this Mac only", isOn: $onDevice)
          Toggle("Ask before using cloud models", isOn: $askCloud)
          Toggle("Share anonymous crash reports", isOn: $crashReports)
        } else if tab == "Reading" {
          Toggle("Restore last page when reopening", isOn: $reopen)
          Toggle("Use Night view after sunset", isOn: $nightReading)
          Picker("Default zoom", selection: $zoom) {
            Text("Fit width")
            Text("Fit page")
            Text("100%")
          }
        } else {
          Text(store.entitled ? "Quire Premium" : "Free plan")
          Text("Manage your subscription in System Settings.")
          Button("Restore Purchases") { Task { await store.restore() } }
          Link(
            "Manage Subscription",
            destination: URL(string: "https://apps.apple.com/account/subscriptions")!)
          Divider()
          Text("Cloud AI access").font(.system(size: 12, weight: .semibold))
          Text(
            "This private installation ID lets the server allow only your Firebase account. It is not a password."
          ).font(.system(size: 10)).foregroundStyle(Color.quireMuted).fixedSize(
            horizontal: false, vertical: true)
          if let cloudUID {
            HStack(spacing: 8) {
              Text(cloudUID).font(.system(size: 10, design: .monospaced)).textSelection(.enabled)
                .lineLimit(1).truncationMode(.middle)
              Button("Copy ID") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(cloudUID, forType: .string)
              }
            }
          } else {
            Button("Prepare Cloud AI access") { Task { await prepareCloudIdentity() } }
          }
          if let cloudIdentityError {
            Text(cloudIdentityError).font(.system(size: 10)).foregroundStyle(.red)
          }
        }
      }.padding(18)
    }.background(Color.quireCanvas)
      .toggleStyle(.switch)
      .controlSize(.small)
      .tint(Color.quirePurple)
      .task { await store.refresh() }
      .alert(
        "Account",
        isPresented: Binding(get: { store.notice != nil }, set: { if !$0 { store.notice = nil } })
      ) {
        Button("OK") {}
      } message: {
        Text(store.notice ?? "")
      }
  }

  @MainActor
  private func prepareCloudIdentity() async {
    do {
      if let user = Auth.auth().currentUser {
        cloudUID = user.uid
      } else {
        cloudUID = try await Auth.auth().signInAnonymously().user.uid
      }
      cloudIdentityError = nil
    } catch {
      let authError = error as NSError
      let reason = authError.userInfo[NSLocalizedFailureReasonErrorKey] as? String
      if authError.code == 17995 {
        cloudIdentityError =
          "Firebase needs macOS Keychain Sharing. In Xcode, select a valid Development Team under Signing & Capabilities, build and run, then retry."
      } else {
        cloudIdentityError =
          "Firebase sign-in failed (\(authError.code)): \(reason ?? authError.localizedDescription)"
      }
    }
  }
}

struct PreferencesPreview: PreviewProvider {
  static var previews: some View { PreferencesView().frame(width: 560, height: 400) }
}
