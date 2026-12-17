import SwiftUI

@main
struct PocketUnitConverterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                #if os(macOS)
                .frame(minWidth: 760, minHeight: 760)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 920, height: 860)
        #endif
    }
}
