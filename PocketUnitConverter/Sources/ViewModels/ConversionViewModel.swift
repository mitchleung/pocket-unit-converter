import Foundation
import SwiftUI

@MainActor
final class ConversionViewModel: ObservableObject {
    @Published var fromUnitID: String
    @Published var toUnitID: String
    @Published var inputText: String

    private let defaults: UserDefaults
    private let fromKey = "lastFromUnitID"
    private let toKey = "lastToUnitID"
    private let inputKey = "lastInputValue"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let savedFrom = defaults.string(forKey: fromKey)
        let savedTo = defaults.string(forKey: toKey)
        let savedInput = defaults.string(forKey: inputKey)

        let initialFrom = UnitCatalog.unit(for: savedFrom ?? "") ?? UnitCatalog.defaultFrom
        var initialTo = UnitCatalog.unit(for: savedTo ?? "") ?? UnitCatalog.defaultTo

        if initialFrom.category != initialTo.category {
            initialTo = initialFrom.category.defaultTo
            if initialTo.id == initialFrom.id {
                initialTo = initialFrom.category.units.first(where: { $0.id != initialFrom.id }) ?? initialTo
            }
        }

        self.fromUnitID = initialFrom.id
        self.toUnitID = initialTo.id
        self.inputText = savedInput ?? "1"
    }

    var fromUnit: UnitItem {
        UnitCatalog.unit(for: fromUnitID) ?? UnitCatalog.defaultFrom
    }

    var toUnit: UnitItem {
        UnitCatalog.unit(for: toUnitID) ?? UnitCatalog.defaultTo
    }

    var resultText: String {
        guard let value = ConversionEngine.parseInput(inputText) else { return "—" }
        let converted = ConversionEngine.convert(value, from: fromUnit, to: toUnit)
        return ConversionEngine.format(converted)
    }

    func selectFrom(_ unit: UnitItem) {
        let oldCategory = fromUnit.category
        fromUnitID = unit.id
        if unit.category != oldCategory {
            toUnitID = Self.firstUnitID(in: unit.category, excluding: unit.id)
        }
        persist()
    }

    func selectTo(_ unit: UnitItem) {
        let oldCategory = toUnit.category
        toUnitID = unit.id
        if unit.category != oldCategory {
            fromUnitID = Self.firstUnitID(in: unit.category, excluding: unit.id)
        }
        persist()
    }

    func swapUnits() {
        let oldFrom = fromUnitID
        fromUnitID = toUnitID
        toUnitID = oldFrom
        persist()
    }

    func updateInput(_ text: String) {
        inputText = text
        defaults.set(text, forKey: inputKey)
    }

    func stepFromUnit(by steps: Int) {
        stepUnit(currentID: fromUnitID, steps: steps, select: selectFrom)
    }

    func stepToUnit(by steps: Int) {
        stepUnit(currentID: toUnitID, steps: steps, select: selectTo)
    }

    private func stepUnit(currentID: String, steps: Int, select: (UnitItem) -> Void) {
        guard !unitsInDisplayOrder.isEmpty else { return }
        let currentIndex = unitsInDisplayOrder.firstIndex(where: { $0.id == currentID }) ?? 0
        let nextIndex = min(max(currentIndex + steps, 0), unitsInDisplayOrder.count - 1)
        guard nextIndex != currentIndex else { return }
        select(unitsInDisplayOrder[nextIndex])
    }

    private var unitsInDisplayOrder: [UnitItem] {
        UnitCatalog.allUnits
    }

    var fromClockAngleDegrees: Double {
        clockAngleDegrees(for: fromUnitID)
    }

    var toClockAngleDegrees: Double {
        clockAngleDegrees(for: toUnitID)
    }

    private func clockAngleDegrees(for unitID: String) -> Double {
        let index = unitsInDisplayOrder.firstIndex(where: { $0.id == unitID }) ?? 0
        // 360 degrees distributed across units; rotates dial as selection changes.
        let step = 360.0 / Double(max(unitsInDisplayOrder.count, 1))
        return Double(index) * step
    }

    var fromNeighborSymbols: [(offset: Int, symbol: String)] {
        neighborSymbols(for: fromUnitID)
    }

    var toNeighborSymbols: [(offset: Int, symbol: String)] {
        neighborSymbols(for: toUnitID)
    }

    private func neighborSymbols(for unitID: String) -> [(offset: Int, symbol: String)] {
        let units = unitsInDisplayOrder
        guard let index = units.firstIndex(where: { $0.id == unitID }) else { return [] }
        let offsets = [-3, -2, -1, 1, 2, 3]
        return offsets.compactMap { offset in
            let i = index + offset
            guard units.indices.contains(i) else { return nil }
            return (offset: offset, symbol: units[i].symbol)
        }
    }

    func persist() {
        defaults.set(fromUnitID, forKey: fromKey)
        defaults.set(toUnitID, forKey: toKey)
        defaults.set(inputText, forKey: inputKey)
    }

    static func firstUnitID(in category: UnitCategory, excluding excludedID: String? = nil) -> String {
        if let excludedID {
            if let match = category.units.first(where: { $0.id != excludedID }) {
                return match.id
            }
        }
        return category.units[0].id
    }
}
