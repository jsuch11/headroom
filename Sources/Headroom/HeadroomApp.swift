import SwiftUI
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    // Keep running in the menu bar after the overview window is closed.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
}

@main
struct HeadroomApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @StateObject private var store = AccountStore()

    var body: some Scene {
        Window("Headroom", id: "overview") {
            OverviewView()
                .environmentObject(store)
                .tint(Brand.cobalt)
        }
        .defaultSize(width: 780, height: 520)

        MenuBarExtra {
            MenuView()
                .environmentObject(store)
                .tint(Brand.cobalt)
        } label: {
            Label(store.menuBarTitle, systemImage: "chart.bar.fill")
                .labelStyle(.titleAndIcon)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(store)
        }
    }
}
