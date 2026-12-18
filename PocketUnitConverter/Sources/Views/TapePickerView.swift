import SwiftUI
#if os(iOS)
import UIKit
#endif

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
                .foregroundStyle(AppTheme.brassGold.opacity(0.9))
                .padding(.horizontal, 8)

            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(AppTheme.silverTick.opacity(0.12), lineWidth: 1)
                    )
                    .overlay(alignment: .leading) {
                        // Tape markings behind the native picker
                        TapeMeasureTicksVerticalView(majorStepPoints: 28, minorDivisions: 4)
                            .frame(width: 22)
                            .frame(maxHeight: .infinity)
                            .padding(.vertical, 8)
                            .padding(.leading, 8)
                            .allowsHitTesting(false)
                    }

                #if os(macOS)
                Picker(title, selection: $localSelection) {
                    pickerContent
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .padding(12)
                .frame(maxWidth: .infinity)
                #elseif os(iOS)
                GeometryReader { geo in
                    WheelUnitPicker(units: units, selection: $localSelection)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                #else
                GeometryReader { geo in
                    Picker(title, selection: $localSelection) {
                        pickerContent
                    }
                    .pickerStyle(.wheel)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                #endif
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            #if os(macOS)
            .frame(minHeight: 56)
            #else
            .frame(minHeight: 96)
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

    @ViewBuilder
    private var pickerContent: some View {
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
}

#if os(iOS)
private struct WheelUnitPicker: UIViewRepresentable {
    let units: [UnitItem]
    @Binding var selection: String

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UIPickerView {
        let picker = UIPickerView()
        picker.dataSource = context.coordinator
        picker.delegate = context.coordinator
        picker.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        picker.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        return picker
    }

    func updateUIView(_ picker: UIPickerView, context: Context) {
        context.coordinator.parent = self

        let ids = units.map(\.id)
        if context.coordinator.unitIDs != ids {
            context.coordinator.unitIDs = ids
            picker.reloadAllComponents()
        }

        let selectedRow = units.firstIndex(where: { $0.id == selection }) ?? 0
        if picker.selectedRow(inComponent: 0) != selectedRow, units.indices.contains(selectedRow) {
            picker.selectRow(selectedRow, inComponent: 0, animated: false)
        }
    }

    final class Coordinator: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
        var parent: WheelUnitPicker
        var unitIDs: [String] = []

        init(_ parent: WheelUnitPicker) {
            self.parent = parent
        }

        func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

        func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
            parent.units.count
        }

        func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
            36
        }

        func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
            let container = view ?? UIView()
            container.subviews.forEach { $0.removeFromSuperview() }

            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.textAlignment = .center
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.75

            let unit = parent.units[row]
            let baseFont = UIFont.preferredFont(forTextStyle: .body)
            let boldDescriptor = baseFont.fontDescriptor.withSymbolicTraits(.traitBold) ?? baseFont.fontDescriptor
            let boldSymbol = UIFont(descriptor: boldDescriptor, size: baseFont.pointSize)
            let nameFont = UIFont.preferredFont(forTextStyle: .subheadline)

            let text = NSMutableAttributedString(
                string: unit.symbol,
                attributes: [.font: boldSymbol, .foregroundColor: UIColor.label]
            )
            text.append(NSAttributedString(
                string: "  \(unit.name)",
                attributes: [.font: nameFont, .foregroundColor: UIColor.secondaryLabel]
            ))
            label.attributedText = text

            container.addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
                label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
                label.topAnchor.constraint(equalTo: container.topAnchor),
                label.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            ])

            return container
        }

        func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
            guard parent.units.indices.contains(row) else { return }
            let id = parent.units[row].id
            if parent.selection != id {
                DispatchQueue.main.async {
                    self.parent.selection = id
                }
            }
        }
    }
}
#endif
