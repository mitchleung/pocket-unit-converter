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
}
