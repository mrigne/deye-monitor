import SwiftUI

@main
struct DeyeMonitorApp: App {
    @StateObject private var store = MonitorStore()
    @StateObject private var pro = ProStore()

    init() { ScreenshotMode.runIfRequested() }

    var body: some Scene {
        MenuBarExtra {
            MonitorMenuView()
                .environmentObject(store)
                .environmentObject(pro)
                .onChange(of: pro.isPro) { _, _ in store.restart() }
        } label: {
            Image(nsImage: store.menuBarImage)
        }
        .menuBarExtraStyle(.window)

        Window("\(AppInfo.name) Parameters", id: "parameters") {
            ParametersView()
                .environmentObject(store)
        }
        .defaultSize(width: 560, height: 620)

        Window("Deye Cloud", id: "cloud") {
            ProCloudGate()
                .environmentObject(store)
                .environmentObject(pro)
                .formStyle(.grouped)
                .frame(minWidth: 460, minHeight: 520)
        }
        .windowResizability(.contentSize)
    }
}
