import SwiftUI

struct TapePickerView: View {
    let title: String
    let units: [UnitItem]
    @Binding var selectedUnitID: String
    let onSelectionChanged: (UnitItem) -> Void

    @State private var localSelection: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)

            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.primary.opacity(0.06))
                    .overlay(alignment: .leading) {
                        // Tape markings behind the native picker
                        TapeMeasureTicksVerticalView(majorStepPoints: 28, minorDivisions: 4)
                            .frame(width: 22)
                            .frame(maxHeight: .infinity)
                            .padding(.vertical, 8)
                            .padding(.leading, 8)
                            .allowsHitTesting(false)
                    }

                Picker(title, selection: $localSelection) {
                    ForEach(units) { unit in
                        HStack(spacing: 6) {
                            Text(unit.symbol)
                                .font(.body.weight(.semibold))
                            Text(unit.name)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .tag(unit.id)
                    }
                }
                #if os(iOS)
                .pickerStyle(.wheel)
                #elseif os(macOS)
                .pickerStyle(.menu)
                .labelsHidden()
                .padding(12)
                #else
                .pickerStyle(.wheel)
                #endif
                .frame(maxWidth: .infinity)
            }
            #if os(macOS)
            .frame(minHeight: 56)
            #else
            .frame(height: 180)
            #endif
        }
        .onAppear {
            localSelection = selectedUnitID
        }
        .onChange(of: selectedUnitID) { _, newValue in
            if localSelection != newValue {
                localSelection = newValue
            }
        }
        .onChange(of: localSelection) { oldValue, newValue in
            guard oldValue != newValue, newValue != selectedUnitID else { return }
            guard let unit = units.first(where: { $0.id == newValue }) else { return }
            onSelectionChanged(unit)
        }
        .accessibilityLabel(title)
    }
}
