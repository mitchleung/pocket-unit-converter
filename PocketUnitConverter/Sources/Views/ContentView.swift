import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ConversionViewModel()
    @State private var showAbout = false
    @FocusState private var inputFocused: Bool

    var body: some View {
        NavigationStack {
            #if os(watchOS)
            WatchConverterView(viewModel: viewModel, showAbout: $showAbout)
                .sheet(isPresented: $showAbout) {
                    AboutView()
                }
            #else
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        resultRegion
                        pickersRegion
                        inputRegion
                            .id("inputRegion")
                    }
                    .padding(12)
                    .frame(maxWidth: 900)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 16)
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
            .toolbar {
                ToolbarItem {
                    Button {
                        showAbout = true
                    } label: {
                        Image(systemName: "info")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .accessibilityLabel("About")
                }
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            #endif
        }
    }

    private var resultRegion: some View {
        VStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(viewModel.resultText)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                Spacer()
                Text(viewModel.toUnit.symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.primary.opacity(0.06))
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

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.swapUnits()
                }
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.primary.opacity(0.12)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Swap units")
            .help("Swap units")
        }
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
                .font(.system(size: 34, weight: .semibold, design: .rounded))
                .focused($inputFocused)
                .submitLabel(.done)

                Text(viewModel.fromUnit.symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.primary.opacity(0.06))
            )
        }
    }
}

#Preview {
    ContentView()
}
