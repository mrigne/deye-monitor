import SwiftUI

@main
struct DeyeMonitorIOSApp: App {
    @StateObject private var store = MonitorStore()
    @StateObject private var pro = ProStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(pro)
                .onChange(of: pro.isPro) { _, _ in store.restart() }
        }
        .onChange(of: scenePhase) { _, phase in
            // iOS suspends the poll loop in the background; read as soon as we're back.
            if phase == .active {
                store.restart()
                Task { await pro.refresh() }
            }
        }
    }
}
