import Foundation
import CryptoKit
import Security

/// Remote access through the Deye Cloud OpenAPI (developer.deyecloud.com).
///
/// The Wi‑Fi logger uploads to Deye Cloud every ~3–5 minutes, so these
/// readings are never live. They are used when the inverter can't be reached
/// on the local network (or no local address is set).
///
/// Every user brings their own App ID / App Secret (created in a minute on the
/// developer portal), so there is no shared quota and no server of ours.
/// Cloud values are mapped onto the same registers the local reader uses, so
/// every parameter, the menu bar and the widgets work unchanged.
enum DeyeCloud {
    static let regions: [(name: String, url: String)] = [
        ("Europe", "https://eu1-developer.deyecloud.com/v1.0"),
        ("US", "https://us1-developer.deyecloud.com/v1.0"),
    ]
    static let portalURL = URL(string: "https://developer.deyecloud.com/app")!

    /// Cloud data is older than this → flag it as stale.
    static let staleAfter: TimeInterval = 20 * 60
    /// The cloud only changes every few minutes: don't ask more often.
    static let minFetchInterval: TimeInterval = 60

    struct Config: Equatable {
        var appId: String
        var login: String
        var baseURL: String
        var stationId: Int
        var stationName: String
        var deviceSn: String
    }

    struct Reading {
        var summary: DeyeSummary
        var raw: [UInt16: UInt16]
        var phases: Int
        var collectedAt: Date
    }

    enum CloudError: LocalizedError {
        case api(String)
        case badResponse
        case notConfigured
        case noStation
        case noInverter

        var errorDescription: String? {
            switch self {
            case .api(let msg): return String(localized: "Deye Cloud: \(msg)")
            case .badResponse: return String(localized: "Deye Cloud: unexpected response")
            case .notConfigured: return String(localized: "Deye Cloud is not set up")
            case .noStation: return String(localized: "No plant found in this Deye Cloud account. Add your logger in the Deye Cloud app first.")
            case .noInverter: return String(localized: "No inverter found in your Deye Cloud plant")
            }
        }
    }

    // MARK: Stored settings (non-secret → shared defaults, secrets → Keychain)

    private static var d: UserDefaults { SharedSettings.defaults }

    static var config: Config? {
        guard let appId = d.string(forKey: "CloudAppId"), !appId.isEmpty,
              let login = d.string(forKey: "CloudLogin"),
              let base = d.string(forKey: "CloudBaseURL"),
              let sn = d.string(forKey: "CloudDeviceSn") else { return nil }
        let station = d.integer(forKey: "CloudStationId")
        guard station != 0 else { return nil }
        return Config(appId: appId, login: login, baseURL: base, stationId: station,
                      stationName: d.string(forKey: "CloudStationName") ?? "", deviceSn: sn)
    }

    static var isConfigured: Bool { config != nil }

    private static func save(_ c: Config) {
        d.set(c.appId, forKey: "CloudAppId")
        d.set(c.login, forKey: "CloudLogin")
        d.set(c.baseURL, forKey: "CloudBaseURL")
        d.set(c.stationId, forKey: "CloudStationId")
        d.set(c.stationName, forKey: "CloudStationName")
        d.set(c.deviceSn, forKey: "CloudDeviceSn")
    }

    static func disconnect() {
        for k in ["CloudAppId", "CloudLogin", "CloudBaseURL", "CloudStationId", "CloudStationName", "CloudDeviceSn"] {
            d.removeObject(forKey: k)
        }
        Keychain.delete("appSecret"); Keychain.delete("passwordHash"); Keychain.delete("token")
    }

    // MARK: Setup

    /// Signs in (trying every region), finds the plant and its inverter, reads
    /// it once and saves everything. The password itself is never stored:
    /// only its SHA‑256, which is what the API takes.
    static func connect(appId: String, appSecret: String, login: String, password: String) async throws -> (Config, Reading) {
        let appId = appId.trimmingCharacters(in: .whitespacesAndNewlines)
        let secret = appSecret.trimmingCharacters(in: .whitespacesAndNewlines)
        let login = login.trimmingCharacters(in: .whitespacesAndNewlines)
        let pwHash = sha256Hex(password)

        var lastError: Error = CloudError.badResponse
        for region in regions {
            // An account lives in one region: try each until sign-in works.
            let token: Token
            do {
                token = try await requestToken(base: region.url, appId: appId, secret: secret, login: login, pwHash: pwHash)
            } catch {
                lastError = error
                continue
            }
            do {
                let (stationId, stationName, sn) = try await findInverter(base: region.url, token: token.value)
                let config = Config(appId: appId, login: login, baseURL: region.url,
                                    stationId: stationId, stationName: stationName, deviceSn: sn)
                let reading = try await latest(base: region.url, token: token.value, sn: sn)
                save(config)
                Keychain.set(secret, for: "appSecret")
                Keychain.set(pwHash, for: "passwordHash")
                storeToken(token)
                return (config, reading)
            }
        }
        throw lastError
    }

    private static func findInverter(base: String, token: String) async throws -> (Int, String, String) {
        let st = try await post(base, "/station/list", token: token, body: ["page": 1, "size": 50])
        let stations = (st["stationList"] as? [[String: Any]]) ?? []
        guard !stations.isEmpty else { throw CloudError.noStation }
        for s in stations {
            guard let id = (s["id"] as? NSNumber)?.intValue ?? (s["stationId"] as? NSNumber)?.intValue else { continue }
            let dv = try await post(base, "/station/device", token: token,
                                    body: ["page": 1, "size": 50, "stationIds": [id]])
            let devices = (dv["deviceListItems"] as? [[String: Any]]) ?? []
            if let inv = devices.first(where: { ($0["deviceType"] as? String) == "INVERTER" }),
               let sn = inv["deviceSn"].map({ "\($0)" }) {
                return (id, s["name"] as? String ?? "", sn)
            }
        }
        throw CloudError.noInverter
    }

    // MARK: Reading

    /// Latest values for the configured inverter. Renews the token when needed.
    static func fetch() async throws -> Reading {
        guard let c = config else { throw CloudError.notConfigured }
        if let t = storedToken(), t.expires > Date().addingTimeInterval(3600) {
            do { return try await latest(base: c.baseURL, token: t.value, sn: c.deviceSn) }
            catch CloudError.api { /* token may be revoked: sign in again below */ }
        }
        guard let secret = Keychain.get("appSecret"), let pwHash = Keychain.get("passwordHash") else {
            throw CloudError.notConfigured
        }
        let t = try await requestToken(base: c.baseURL, appId: c.appId, secret: secret, login: c.login, pwHash: pwHash)
        storeToken(t)
        return try await latest(base: c.baseURL, token: t.value, sn: c.deviceSn)
    }

    /// For widget timelines, which run on a background queue with a callback.
    static func fetchBlocking(timeout: TimeInterval = 12) -> Result<Reading, Error> {
        final class Box: @unchecked Sendable { var result: Result<Reading, Error> = .failure(CloudError.badResponse) }
        let sem = DispatchSemaphore(value: 0)
        let box = Box()
        Task.detached {
            do { box.result = .success(try await fetch()) } catch { box.result = .failure(error) }
            sem.signal()
        }
        if sem.wait(timeout: .now() + timeout) == .timedOut {
            return .failure(CloudError.api("timed out"))
        }
        return box.result
    }

    private static func latest(base: String, token: String, sn: String) async throws -> Reading {
        let j = try await post(base, "/device/latest", token: token, body: ["deviceList": [sn]])
        guard let dev = (j["deviceDataList"] as? [[String: Any]])?.first,
              let list = dev["dataList"] as? [[String: Any]] else { throw CloudError.badResponse }
        var values: [String: Double] = [:]
        var texts: [String: String] = [:]
        for item in list {
            guard let key = item["key"] as? String else { continue }
            let v = item["value"]
            if let n = v as? NSNumber { values[key] = n.doubleValue }
            else if let s = v as? String {
                texts[key] = s
                if let n = Double(s.trimmingCharacters(in: .whitespaces)) { values[key] = n }
            }
        }
        var collected = Date()
        if let t = (dev["collectionTime"] as? NSNumber)?.doubleValue {
            collected = Date(timeIntervalSince1970: t > 1e12 ? t / 1000 : t)
        }
        let phases = SharedSettings.forcedPhases ?? detectPhases(Set(values.keys).union(texts.keys))
        let raw = registers(from: values, phases: phases)
        var summary = phases == 3 ? DeyeReader.convert3P(raw) : DeyeReader.convert1P(raw)
        summary.updatedAt = ISO8601DateFormatter().string(from: collected)
        return Reading(summary: summary, raw: raw, phases: phases, collectedAt: collected)
    }

    // MARK: Cloud keys → local registers

    private enum Enc { case u(Double), s(Double), temp }

    /// (cloud keys in order of preference, single-phase register, three-phase register, encoding)
    /// Keys verified on a single-phase inverter; three-phase names are best guesses.
    private static let map: [([String], UInt16?, UInt16?, Enc)] = [
        (["DCPowerPV1"], 186, 514, .u(1)),
        (["DCPowerPV2"], 187, 515, .u(1)),
        (["SOC", "BMSSOC"], 184, 588, .u(1)),
        (["BatteryVoltage", "BMSVoltage"], 183, 587, .u(100)),
        (["BatteryCurrent"], 191, 586, .s(100)),         // + discharging, like the register
        (["BatteryRatedCapacity"], 107, nil, .u(1)),
        (["TotalConsumptionPower", "UPSLoadPower"], 178, 653, .u(1)),
        (["TotalGridPower"], 169, 607, .s(1)),            // + import, − export
        (["GridVoltageL1L2", "GridVoltageL1", "GridVoltageA"], 150, 598, .u(10)),
        (["GridVoltageL2", "GridVoltageB"], nil, 645, .u(10)),
        (["GridVoltageL3", "GridVoltageC"], nil, 646, .u(10)),
        (["TotalGenPower"], 166, 667, .u(1)),
        (["DC Temperature"], 90, 540, .temp),
        (["AC Temperature"], 91, 541, .temp),
        (["PVDailyPowerGenerationActive", "DailyActiveProduction"], 108, 502, .u(10)),
        (["DailyConsumption"], 84, 526, .u(10)),
        (["DailyEnergyPurchased"], 76, 520, .u(10)),
        (["DailyGridFeedIn"], 77, 521, .u(10)),
    ]

    static func registers(from values: [String: Double], phases: Int) -> [UInt16: UInt16] {
        var regs: [UInt16: UInt16] = [:]
        for (keys, r1, r3, enc) in map {
            guard let reg = phases == 3 ? r3 : r1,
                  let v = keys.lazy.compactMap({ values[$0] }).first else { continue }
            switch enc {
            case .u(let k): regs[reg] = UInt16(clamping: Int((v * k).rounded()))
            case .s(let k): regs[reg] = UInt16(bitPattern: Int16(clamping: Int((v * k).rounded())))
            case .temp: regs[reg] = UInt16(clamping: Int((v * 10).rounded()) + 1000)
            }
        }
        return regs
    }

    static func detectPhases(_ keys: Set<String>) -> Int {
        if keys.contains(where: { $0.hasSuffix("L1L2") }) { return 1 }
        if keys.contains(where: { $0.hasSuffix("L3") || $0.hasSuffix("PhaseC") }) { return 3 }
        return 1
    }

    // MARK: HTTP

    private struct Token: Codable { var value: String; var expires: Date }

    private static func requestToken(base: String, appId: String, secret: String, login: String, pwHash: String) async throws -> Token {
        var body: [String: Any] = ["appSecret": secret, "password": pwHash]
        body[login.contains("@") ? "email" : "username"] = login
        let enc = appId.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? appId
        let j = try await post(base, "/account/token?appId=\(enc)", token: nil, body: body)
        guard let t = j["accessToken"] as? String else { throw CloudError.badResponse }
        let secs = (j["expiresIn"] as? NSNumber)?.doubleValue ?? Double(j["expiresIn"] as? String ?? "") ?? 86_400
        return Token(value: t, expires: Date().addingTimeInterval(secs))
    }

    private static func post(_ base: String, _ path: String, token: String?, body: [String: Any]) async throws -> [String: Any] {
        guard let url = URL(string: base + path) else { throw CloudError.badResponse }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, _) = try await URLSession.shared.data(for: req)
        guard let j = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw CloudError.badResponse }
        guard (j["success"] as? Bool) == true else {
            throw CloudError.api(j["msg"] as? String ?? "request failed")
        }
        return j
    }

    private static func storeToken(_ t: Token) {
        if let data = try? JSONEncoder().encode(t), let s = String(data: data, encoding: .utf8) {
            Keychain.set(s, for: "token")
        }
    }

    private static func storedToken() -> Token? {
        Keychain.get("token").flatMap { try? JSONDecoder().decode(Token.self, from: Data($0.utf8)) }
    }

    static func sha256Hex(_ s: String) -> String {
        SHA256.hash(data: Data(s.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}

/// Minimal generic-password Keychain wrapper. On iOS the items live in the
/// App Group so the widget can read the cloud token too.
enum Keychain {
    private static let service = "ua.com.mrigne.deyemonitor.cloud"

    private static func base(_ account: String) -> [String: Any] {
        var q: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                kSecAttrService as String: service,
                                kSecAttrAccount as String: account]
        #if os(iOS)
        q[kSecAttrAccessGroup as String] = SharedSettings.appGroup
        #endif
        return q
    }

    static func set(_ value: String, for account: String) {
        delete(account)
        var q = base(account)
        q[kSecValueData as String] = Data(value.utf8)
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(q as CFDictionary, nil)
    }

    static func get(_ account: String) -> String? {
        var q = base(account)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(_ account: String) {
        SecItemDelete(base(account) as CFDictionary)
    }
}
