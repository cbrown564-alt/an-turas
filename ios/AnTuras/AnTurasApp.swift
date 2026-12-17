import SwiftUI

@main
struct AnTurasApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        WindowGroup {
            AtlasPrototypeView()
                .environmentObject(state)
                #if DEBUG
                .preferredColorScheme(debugColorScheme)
                #endif
        }
    }

    #if DEBUG
    private var debugColorScheme: ColorScheme? {
        let args = ProcessInfo.processInfo.arguments
        guard let flag = args.firstIndex(of: "--appearance"),
              args.indices.contains(flag + 1) else { return nil }
        switch args[flag + 1].lowercased() {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
    #endif
}
