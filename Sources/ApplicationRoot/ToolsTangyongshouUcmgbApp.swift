// Architecture: MicrokernelModules
// Layer: Application
import SwiftUI

enum RecordsUCMAssembly {
    @MainActor
    static func makeUCMContext() throws -> AppUCMContext {
        try AppUCMContext()
    }
}

@main
struct ToolsTangyongshouUcmgbApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootUCMScreen()
        }
    }
}

struct AppRootUCMScreen: View {
    @StateObject private var contextUCMValue: AppUCMContext

    init() {
        let contextUCMValue = try! RecordsUCMAssembly.makeUCMContext()
        _contextUCMValue = StateObject(wrappedValue: contextUCMValue)
    }

    var body: some View {
        BootstrapUCMScreen()
            .environmentObject(contextUCMValue)
            .environmentObject(contextUCMValue.settingsUCMValue)
            .environmentObject(contextUCMValue.subscriptionUCMValue)
            .environmentObject(contextUCMValue.pointsUCMValue)
            .ucmToast()
    }
}
