import SwiftUI

/// Guided Deye Cloud setup, shared by the iPhone and Mac apps.
struct CloudSetupView: View {
    let connected: DeyeCloud.Config?
    let onConnected: (DeyeCloud.Config, DeyeCloud.Reading) -> Void
    let onDisconnect: () -> Void

    @State private var appId = ""
    @State private var appSecret = ""
    @State private var login = ""
    @State private var password = ""
    @State private var busy = false
    @State private var error: String?
    @State private var result: String?

    private var canConnect: Bool {
        !busy && [appId, appSecret, login, password].allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    var body: some View {
        Form {
            Section {
                Label {
                    Text("Cloud data is delayed. The data logger uploads to Deye Cloud every 3–5 minutes, so values away from home can be more than 5 minutes old. At home the app keeps reading the inverter directly.")
                } icon: {
                    Image(systemName: "clock.badge.exclamationmark").foregroundStyle(.orange)
                }
                .font(.callout)
            }

            if let c = connected {
                Section("Connected") {
                    LabeledContent("Plant", value: c.stationName.isEmpty ? "#\(c.stationId)" : c.stationName)
                    LabeledContent("Inverter", value: c.deviceSn)
                    LabeledContent("Account", value: c.login)
                    LabeledContent("Region", value: DeyeCloud.regions.first { $0.url == c.baseURL }?.name ?? c.baseURL)
                    if let result { Text(result).font(.footnote).foregroundStyle(.green) }
                    Button("Disconnect Deye Cloud", role: .destructive) {
                        onDisconnect(); result = nil
                    }
                }
            } else {
                Section {
                    step(1, "Your inverter must be in the **Deye Cloud** app (log in there once; if you only use Solarman Smart, add the logger in Deye Cloud).")
                    step(2, "Open the Deye developer site and sign in with the same Deye Cloud account.")
                    Link(destination: DeyeCloud.portalURL) {
                        Label("Open developer.deyecloud.com", systemImage: "arrow.up.right.square")
                    }
                    step(3, "Choose **App → Create App** (any name), then copy the **App ID** and **App Secret** below.")
                } header: { Text("Get your free API key (once, ~2 min)") }

                Section {
                    field("App ID", text: $appId)
                    SecureField("App Secret", text: $appSecret)
                    field("Deye Cloud email or username", text: $login)
                    SecureField("Deye Cloud password", text: $password)
                } footer: {
                    Text("Your password is not stored: the app keeps only its SHA‑256 hash and the session token, in the Keychain. Data goes only to Deye Cloud.")
                }

                Section {
                    Button {
                        connect()
                    } label: {
                        HStack {
                            Text(busy ? "Connecting…" : "Connect")
                            if busy { Spacer(); ProgressView().controlSize(.small) }
                        }
                    }
                    .disabled(!canConnect)
                    if let error {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote).foregroundStyle(.orange)
                    }
                }
            }
        }
    }

    private func step(_ n: Int, _ text: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(n)").font(.caption.bold()).frame(width: 18, height: 18)
                .background(Circle().fill(.tint.opacity(0.2)))
            Text(text).font(.callout)
        }
    }

    private func field(_ title: LocalizedStringKey, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .autocorrectionDisabled()
            #if os(iOS)
            .textInputAutocapitalization(.never)
            #endif
    }

    private func connect() {
        busy = true; error = nil
        let (a, s, l, p) = (appId, appSecret, login, password)
        Task { @MainActor in
            defer { busy = false }
            do {
                let (config, reading) = try await DeyeCloud.connect(appId: a, appSecret: s, login: l, password: p)
                password = ""; appSecret = ""
                let mins = max(0, Int(Date().timeIntervalSince(reading.collectedAt)) / 60)
                result = String(localized: "Connected. Latest cloud data is \(mins) min old.")
                onConnected(config, reading)
            } catch {
                self.error = Self.explain(error)
            }
        }
    }

    /// Turns API messages into something a user can act on.
    static func explain(_ error: Error) -> String {
        let msg = error.localizedDescription
        let lower = msg.lowercased()
        if lower.contains("appid") || lower.contains("appsecret") || lower.contains("app secret") {
            return String(localized: "App ID or App Secret is wrong — copy them again from developer.deyecloud.com → App.")
        }
        if lower.contains("password") || lower.contains("account") || lower.contains("user") {
            return String(localized: "Deye Cloud login or password is wrong (\(msg)).")
        }
        return msg
    }
}
