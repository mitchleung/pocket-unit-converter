import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ConversionViewModel()
    @State private var showAbout = false

    var body: some View {
        NavigationStack {
            #if os(watchOS)
            WatchConverterView(viewModel: viewModel, showAbout: $showAbout)
                .ignoresSafeArea()
                .sheet(isPresented: $showAbout) {
                    AboutView()
                }
            #else
            DialConverterView(viewModel: viewModel, showAbout: $showAbout)
                #if os(iOS)
                .toolbar(.hidden, for: .navigationBar)
                #endif
                .ignoresSafeArea()
                .sheet(isPresented: $showAbout) {
                    AboutView()
                        .preferredColorScheme(.dark)
                }
            #endif
        }
    }
}

enum AppTheme {
    // Reference palette (watch/app visual spec)
    static let navyDeep = Color(red: 0.043, green: 0.133, blue: 0.302)   // #0B224D
    static let navyMid = Color(red: 0.075, green: 0.231, blue: 0.510)    // #133B82
    static let royalBlue = Color(red: 0.118, green: 0.353, blue: 0.878)  // #1E5AE0
    static let panel = Color(red: 0.027, green: 0.082, blue: 0.188)       // #071530
    static let silverTick = Color(red: 0.796, green: 0.835, blue: 0.882)  // #CBD5E1
    static let brassGold = Color(red: 0.902, green: 0.706, blue: 0.314)   // #E6B450
    static let brassLight = Color(red: 1.0, green: 0.886, blue: 0.600)    // #FFE299
    static let cyanAccent = Color(red: 0.490, green: 0.976, blue: 1.0)    // #7DF9FF

    static let background = LinearGradient(
        colors: [navyDeep, navyMid, royalBlue],
        startPoint: .top,
        endPoint: .bottom
    )

    static let cardBackground = panel.opacity(0.62)
}

#Preview {
    ContentView()
}
