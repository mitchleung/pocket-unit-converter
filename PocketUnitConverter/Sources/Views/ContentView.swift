import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ConversionViewModel()
    @State private var showAbout = false
    @FocusState private var inputFocused: Bool
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isCompactHeight: Bool {
        #if os(iOS)
        verticalSizeClass == .compact
        #else
        false
        #endif
    }

    var body: some View {
        NavigationStack {
            #if os(watchOS)
            WatchConverterView(viewModel: viewModel, showAbout: $showAbout)
                .sheet(isPresented: $showAbout) {
                    AboutView()
                }
            #else
            ScrollViewReader { proxy in
                GeometryReader { geo in
                    ScrollView {
                        VStack(spacing: isCompactHeight ? 8 : 12) {
                            resultRegion
                            pickersRegion
                                .frame(minHeight: max(isCompactHeight ? 96 : 120, geo.size.height - (isCompactHeight ? 170 : 236)), maxHeight: .infinity)
                            inputRegion
                                .id("inputRegion")
                        }
                        .padding(.top, isCompactHeight ? 28 : 36)
                        .padding(.horizontal, 12)
                        .padding(.bottom, isCompactHeight ? 8 : 16)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: geo.size.height, alignment: .top)
                    }
                    #if os(iOS)
                    .scrollDismissesKeyboard(.interactively)
                    #endif
                    .onChange(of: inputFocused) { _, focused in
                        guard focused else { return }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                proxy.scrollTo("inputRegion", anchor: .bottom)
                            }
                        }
                    }
                }
            }
            .background {
                AppTheme.background
                    .ignoresSafeArea()
            }
            .overlay(alignment: .topTrailing) {
                Button {
                    showAbout = true
                } label: {
                    Image(systemName: "info")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppTheme.brassGold)
                        .frame(width: 30, height: 30)
                        .background(AppTheme.navyDeep.opacity(0.75), in: Circle())
                        .overlay(Circle().stroke(AppTheme.brassGold.opacity(0.5), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("About")
                .padding(.top, 8)
                .padding(.trailing, 12)
            }
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .tint(AppTheme.brassGold)
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showAbout) {
                AboutView()
                    .preferredColorScheme(.dark)
            }
            #endif
        }
    }

    private var resultRegion: some View {
        VStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(viewModel.resultText)
                    .font(.system(size: isCompactHeight ? 34 : 44, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                Spacer()
                Text(viewModel.toUnit.symbol)
                    .font(isCompactHeight ? .headline.weight(.semibold) : .title3.weight(.semibold))
                    .foregroundStyle(AppTheme.brassGold)
            }
            .padding(isCompactHeight ? 10 : 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppTheme.navyDeep.opacity(0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(AppTheme.brassGold.opacity(0.25), lineWidth: 1)
                    )
            )
        }
    }

    private var pickersRegion: some View {
        ZStack {
            HStack(alignment: .center, spacing: 10) {
                TapePickerView(
                    title: "FROM",
                    units: UnitCatalog.allUnits,
                    selectedUnitID: $viewModel.fromUnitID,
                    onSelectionChanged: { viewModel.selectFrom($0) }
                )

                TapePickerView(
                    title: "TO",
                    units: UnitCatalog.allUnits,
                    selectedUnitID: $viewModel.toUnitID,
                    onSelectionChanged: { viewModel.selectTo($0) }
                )
            }
            .frame(maxHeight: .infinity)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.swapUnits()
                }
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppTheme.brassGold)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(AppTheme.navyDeep.opacity(0.9)))
                    .overlay(Circle().stroke(AppTheme.brassGold.opacity(0.7), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Swap units")
            .help("Swap units")
        }
        .frame(maxHeight: .infinity)
    }

    private var inputRegion: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                TextField("Value", text: Binding(
                    get: { viewModel.inputText },
                    set: { viewModel.updateInput($0) }
                ))
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
                .textFieldStyle(.plain)
                .font(.system(size: isCompactHeight ? 28 : 34, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .focused($inputFocused)
                .submitLabel(.done)

                Text(viewModel.fromUnit.symbol)
                    .font(isCompactHeight ? .headline.weight(.semibold) : .title3.weight(.semibold))
                    .foregroundStyle(AppTheme.cyanAccent)
            }
            .padding(isCompactHeight ? 10 : 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppTheme.navyDeep.opacity(0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(AppTheme.cyanAccent.opacity(0.22), lineWidth: 1)
                    )
            )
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
