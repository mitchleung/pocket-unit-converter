import XCTest

@MainActor
final class ConversionViewModelTests: XCTestCase {

    private func makeDefaults() -> UserDefaults {
        let suiteName = "test.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    func testDefaultSelectionIsMeterToFoot() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        XCTAssertEqual(vm.fromUnit.id, "length.m")
        XCTAssertEqual(vm.toUnit.id, "length.ft")
    }

    func testSwapUnits() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        vm.swapUnits()
        XCTAssertEqual(vm.fromUnit.id, "length.ft")
        XCTAssertEqual(vm.toUnit.id, "length.m")
    }

    func testChangingFromCategoryMovesToFirstUnitInCategory() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        // Select a temperature unit while currently on length.
        let celsius = UnitCatalog.unit(for: "temp.c")!
        vm.selectFrom(celsius)
        XCTAssertEqual(vm.fromUnit.category, .temperature)
        XCTAssertEqual(vm.toUnit.category, .temperature)
        // "First unit in same category" rule: to becomes first temp unit different from from.
        XCTAssertEqual(vm.toUnit.id, "temp.f")
    }

    func testChangingToCategoryMovesFromFirstUnitInCategory() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        let fahrenheit = UnitCatalog.unit(for: "temp.f")!
        vm.selectTo(fahrenheit)
        XCTAssertEqual(vm.toUnit.category, .temperature)
        XCTAssertEqual(vm.fromUnit.category, .temperature)
        XCTAssertEqual(vm.fromUnit.id, "temp.c")
    }

    func testConversionResultUpdates() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        vm.updateInput("1")
        XCTAssertEqual(ConversionEngine.parseInput(vm.resultText) ?? 0, 3.28084, accuracy: 0.001)
    }

    func testInvalidInputShowsDash() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        vm.updateInput("")
        XCTAssertEqual(vm.resultText, "—")
    }

    func testNegativeInputConverts() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        vm.selectFrom(UnitCatalog.unit(for: "temp.c")!)
        vm.selectTo(UnitCatalog.unit(for: "temp.f")!)
        vm.updateInput("-40")
        XCTAssertEqual(ConversionEngine.parseInput(vm.resultText) ?? 999, -40, accuracy: 0.001)
    }

    func testPersistsSelection() {
        let defaults = makeDefaults()
        let vm1 = ConversionViewModel(defaults: defaults)
        vm1.selectFrom(UnitCatalog.unit(for: "weight.kg")!)
        vm1.updateInput("2")

        let vm2 = ConversionViewModel(defaults: defaults)
        XCTAssertEqual(vm2.fromUnit.category, .weightMass)
        XCTAssertEqual(vm2.fromUnit.id, "weight.kg")
        XCTAssertEqual(vm2.inputText, "2")
    }

    func testSwapPersistsAcrossInstances() {
        let defaults = makeDefaults()
        let vm1 = ConversionViewModel(defaults: defaults)
        vm1.swapUnits()

        let vm2 = ConversionViewModel(defaults: defaults)
        XCTAssertEqual(vm2.fromUnit.id, "length.ft")
        XCTAssertEqual(vm2.toUnit.id, "length.m")
    }

    func testSelectingSameCategoryDoesNotResetOtherSide() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        vm.selectTo(UnitCatalog.unit(for: "length.mi")!)
        XCTAssertEqual(vm.fromUnit.id, "length.m")
        XCTAssertEqual(vm.toUnit.id, "length.mi")
    }

    func testStepFromUnitClampsAtBounds() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        vm.selectFrom(UnitCatalog.unit(for: "length.mm")!)
        vm.selectTo(UnitCatalog.unit(for: "length.m")!)
        vm.stepFromUnit(by: -10)
        XCTAssertEqual(vm.fromUnit.id, UnitCatalog.allUnits.first!.id)

        vm.selectFrom(UnitCatalog.allUnits.last!)
        vm.stepFromUnit(by: 10)
        XCTAssertEqual(vm.fromUnit.id, UnitCatalog.allUnits.last!.id)
    }

    func testStepToUnitMovesSelection() {
        let vm = ConversionViewModel(defaults: makeDefaults()) // default to = ft (length.ft)
        let original = vm.toUnitID
        vm.stepToUnit(by: 1)
        XCTAssertNotEqual(vm.toUnitID, original)
        XCTAssertEqual(vm.toUnit.id, "length.yd")
    }

    func testClockAngleAndNeighborsAreDerivedFromSelection() {
        let vm = ConversionViewModel(defaults: makeDefaults())
        vm.selectFrom(UnitCatalog.allUnits[0])
        XCTAssertEqual(vm.fromClockAngleDegrees, 0, accuracy: 0.0001)
        XCTAssertTrue(vm.fromNeighborSymbols.count <= 6)
        XCTAssertFalse(vm.fromNeighborSymbols.contains(where: { $0.symbol == vm.fromUnit.symbol }))
        XCTAssertTrue(vm.fromNeighborSymbols.contains(where: { $0.offset == 1 }))
        XCTAssertTrue(vm.fromNeighborSymbols.contains(where: { $0.offset == 3 }))
    }

    func testInvalidSavedDefaultsFallBackToDefaults() {
        let defaults = makeDefaults()
        defaults.set("bad.from", forKey: "lastFromUnitID")
        defaults.set("bad.to", forKey: "lastToUnitID")
        defaults.set("5", forKey: "lastInputValue")

        let vm = ConversionViewModel(defaults: defaults)
        XCTAssertEqual(vm.fromUnit.id, "length.m")
        XCTAssertEqual(vm.toUnit.id, "length.ft")
        XCTAssertEqual(vm.inputText, "5")
    }

    func testIncompatibleSavedCategoriesAreRepaired() {
        let defaults = makeDefaults()
        defaults.set("length.m", forKey: "lastFromUnitID")
        defaults.set("weight.kg", forKey: "lastToUnitID")

        let vm = ConversionViewModel(defaults: defaults)
        XCTAssertEqual(vm.fromUnit.category, .length)
        XCTAssertEqual(vm.toUnit.category, .length)
    }

    // Integration-style flow: exercises ViewModel + Catalog + ConversionEngine together.
    func testEndToEndFlowSwitchConvertSwapAndPersist() {
        let defaults = makeDefaults()
        let vm = ConversionViewModel(defaults: defaults)

        vm.updateInput("2")
        XCTAssertEqual(ConversionEngine.parseInput(vm.resultText) ?? 0, 6.56168, accuracy: 0.001)

        vm.selectFrom(UnitCatalog.unit(for: "temp.c")!)
        vm.selectTo(UnitCatalog.unit(for: "temp.f")!)
        vm.updateInput("100")
        XCTAssertEqual(vm.resultText, "212")

        vm.swapUnits()
        XCTAssertEqual(vm.fromUnit.id, "temp.f")
        XCTAssertEqual(vm.toUnit.id, "temp.c")
        XCTAssertEqual(vm.resultText, "37.7778")

        let restored = ConversionViewModel(defaults: defaults)
        XCTAssertEqual(restored.fromUnit.id, "temp.f")
        XCTAssertEqual(restored.toUnit.id, "temp.c")
        XCTAssertEqual(restored.inputText, "100")
    }
}
