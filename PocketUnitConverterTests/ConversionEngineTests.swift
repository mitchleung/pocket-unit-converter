import XCTest

final class ConversionEngineTests: XCTestCase {

    func testLengthMeterToFoot() {
        let from = UnitCatalog.unit(for: "length.m")!
        let to = UnitCatalog.unit(for: "length.ft")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 3.280839895, accuracy: 0.000001)
    }

    func testLengthMileToKilometer() {
        let from = UnitCatalog.unit(for: "length.mi")!
        let to = UnitCatalog.unit(for: "length.km")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 1.609344, accuracy: 0.000001)
    }

    func testWeightKilogramToPound() {
        let from = UnitCatalog.unit(for: "weight.kg")!
        let to = UnitCatalog.unit(for: "weight.lb")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 2.2046226218, accuracy: 0.000001)
    }

    func testWeightStoneToKilogram() {
        let from = UnitCatalog.unit(for: "weight.st")!
        let to = UnitCatalog.unit(for: "weight.kg")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 6.35029318, accuracy: 0.000001)
    }

    func testVolumeUSGallonToLiter() {
        let from = UnitCatalog.unit(for: "volume.us_gal")!
        let to = UnitCatalog.unit(for: "volume.l")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 3.785411784, accuracy: 0.000001)
    }

    func testVolumeUKGallonToLiter() {
        let from = UnitCatalog.unit(for: "volume.uk_gal")!
        let to = UnitCatalog.unit(for: "volume.l")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 4.54609, accuracy: 0.000001)
    }

    func testVolumeUKPintToUSPint() {
        let from = UnitCatalog.unit(for: "volume.uk_pt")!
        let to = UnitCatalog.unit(for: "volume.us_pt")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 1.2009499255, accuracy: 0.000001)
    }

    func testTemperatureCelsiusToFahrenheit() {
        let c = UnitCatalog.unit(for: "temp.c")!
        let f = UnitCatalog.unit(for: "temp.f")!
        XCTAssertEqual(ConversionEngine.convert(0, from: c, to: f), 32, accuracy: 0.000001)
        XCTAssertEqual(ConversionEngine.convert(100, from: c, to: f), 212, accuracy: 0.000001)
    }

    func testTemperatureFahrenheitToCelsius() {
        let f = UnitCatalog.unit(for: "temp.f")!
        let c = UnitCatalog.unit(for: "temp.c")!
        XCTAssertEqual(ConversionEngine.convert(32, from: f, to: c), 0, accuracy: 0.000001)
        XCTAssertEqual(ConversionEngine.convert(-40, from: f, to: c), -40, accuracy: 0.000001)
    }

    func testTemperatureCelsiusToKelvin() {
        let c = UnitCatalog.unit(for: "temp.c")!
        let k = UnitCatalog.unit(for: "temp.k")!
        XCTAssertEqual(ConversionEngine.convert(0, from: c, to: k), 273.15, accuracy: 0.000001)
        XCTAssertEqual(ConversionEngine.convert(-273.15, from: c, to: k), 0, accuracy: 0.000001)
    }

    func testNegativeTemperatureConversion() {
        let c = UnitCatalog.unit(for: "temp.c")!
        let f = UnitCatalog.unit(for: "temp.f")!
        XCTAssertEqual(ConversionEngine.convert(-10, from: c, to: f), 14, accuracy: 0.000001)
    }

    func testAreaSquareMeterToSquareFoot() {
        let from = UnitCatalog.unit(for: "area.m2")!
        let to = UnitCatalog.unit(for: "area.ft2")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 10.7639104167, accuracy: 0.00001)
    }

    func testAreaAcreToHectare() {
        let from = UnitCatalog.unit(for: "area.ac")!
        let to = UnitCatalog.unit(for: "area.ha")!
        let result = ConversionEngine.convert(1, from: from, to: to)
        XCTAssertEqual(result, 0.40468564224, accuracy: 0.000001)
    }

    func testSameUnitConversion() {
        let meter = UnitCatalog.unit(for: "length.m")!
        XCTAssertEqual(ConversionEngine.convert(123.456, from: meter, to: meter), 123.456, accuracy: 0.000001)
    }

    func testNegativeValueConverts() {
        let m = UnitCatalog.unit(for: "length.m")!
        let ft = UnitCatalog.unit(for: "length.ft")!
        let result = ConversionEngine.convert(-1, from: m, to: ft)
        XCTAssertEqual(result, -3.280839895, accuracy: 0.000001)
    }

    func testCatalogHasAllCategories() {
        XCTAssertEqual(UnitCatalog.categories.count, 5)
        XCTAssertEqual(Set(UnitCatalog.categories), Set([.length, .weightMass, .volume, .temperature, .area]))
    }

    func testEveryUnitConvertsToAndFromBase() {
        for category in UnitCatalog.categories {
            for unit in category.units {
                let base = unit.toBase(1.0)
                let roundTrip = unit.fromBase(base)
                XCTAssertEqual(roundTrip, 1.0, accuracy: 0.000001, "Round trip failed for \(unit.id)")
            }
        }
    }

    func testEveryCategoryHasUnits() {
        for category in UnitCatalog.categories {
            XCTAssertFalse(category.units.isEmpty, "\(category.rawValue) should have units")
        }
    }

    func testVolumeHasUSAndUKUnits() {
        let ids = Set(UnitCategory.volume.units.map(\.id))
        XCTAssertTrue(ids.contains("volume.us_gal"))
        XCTAssertTrue(ids.contains("volume.uk_gal"))
        XCTAssertTrue(ids.contains("volume.us_pt"))
        XCTAssertTrue(ids.contains("volume.uk_pt"))
        XCTAssertTrue(ids.contains("volume.us_floz"))
        XCTAssertTrue(ids.contains("volume.uk_floz"))
    }

    func testFormatTrimsTrailingZeros() {
        let formatted = ConversionEngine.format(1.5, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(formatted, "1.5")
    }

    func testFormatWholeNumber() {
        let formatted = ConversionEngine.format(12, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(formatted, "12")
    }

    func testFormatSmallNumber() {
        let formatted = ConversionEngine.format(0.123456789, locale: Locale(identifier: "en_US"))
        // up to 6 decimals for values < 1
        XCTAssertTrue(formatted.starts(with: "0.123457") || formatted.starts(with: "0.123456"))
    }

    func testParseInputAcceptsDecimalPoint() {
        XCTAssertEqual(ConversionEngine.parseInput("12.5", locale: Locale(identifier: "en_US"))!, 12.5, accuracy: 0.000001)
    }

    func testParseInputAcceptsCommaDecimal() {
        XCTAssertEqual(ConversionEngine.parseInput("12,5", locale: Locale(identifier: "de_DE"))!, 12.5, accuracy: 0.000001)
    }

    func testParseInputAcceptsNegative() {
        XCTAssertEqual(ConversionEngine.parseInput("-40", locale: Locale(identifier: "en_US"))!, -40, accuracy: 0.000001)
    }

    func testParseInputEmptyIsNil() {
        XCTAssertNil(ConversionEngine.parseInput("", locale: Locale(identifier: "en_US")))
        XCTAssertNil(ConversionEngine.parseInput("  ", locale: Locale(identifier: "en_US")))
        XCTAssertNil(ConversionEngine.parseInput("-", locale: Locale(identifier: "en_US")))
    }

    func testDefaultUnits() {
        XCTAssertEqual(UnitCatalog.defaultFrom.id, "length.m")
        XCTAssertEqual(UnitCatalog.defaultTo.id, "length.ft")
    }

    func testParseInputHandlesGroupedUSNumber() {
        let value = ConversionEngine.parseInput("1,234.56", locale: Locale(identifier: "en_US"))
        XCTAssertEqual(value ?? 0, 1234.56, accuracy: 0.000001)
    }

    func testParseInputHandlesGroupedEuropeanNumber() {
        let value = ConversionEngine.parseInput("1.234,56", locale: Locale(identifier: "de_DE"))
        XCTAssertEqual(value ?? 0, 1234.56, accuracy: 0.000001)
    }

    func testParseInputHandlesSpacesAndNBSP() {
        XCTAssertEqual(ConversionEngine.parseInput("1 234.5", locale: Locale(identifier: "en_US")) ?? 0, 1234.5, accuracy: 0.000001)
        XCTAssertEqual(ConversionEngine.parseInput("1\u{00A0}234,5", locale: Locale(identifier: "fr_FR")) ?? 0, 1234.5, accuracy: 0.000001)
    }

    func testParseInputPlusSignAndInvalid() {
        XCTAssertEqual(ConversionEngine.parseInput("+12.5", locale: Locale(identifier: "en_US")) ?? 0, 12.5, accuracy: 0.000001)
        XCTAssertNil(ConversionEngine.parseInput("abc", locale: Locale(identifier: "en_US")))
        XCTAssertNil(ConversionEngine.parseInput("12a3", locale: Locale(identifier: "en_US")))
        XCTAssertNil(ConversionEngine.parseInput("--5", locale: Locale(identifier: "en_US")))
    }

    func testFormatZeroAndNegative() {
        XCTAssertEqual(ConversionEngine.format(0, locale: Locale(identifier: "en_US")), "0")
        XCTAssertEqual(ConversionEngine.format(-12.5, locale: Locale(identifier: "en_US")), "-12.5")
    }

    func testFormatUsesScientificNotationForExtremeValues() {
        let formatted = ConversionEngine.format(0.00000012, locale: Locale(identifier: "en_US"))
        XCTAssertTrue(formatted.contains("E") || formatted.contains("e"))
    }

    func testMismatchedCategoryReturnsOriginalValue() {
        let meter = UnitCatalog.unit(for: "length.m")!
        let kilogram = UnitCatalog.unit(for: "weight.kg")!
        XCTAssertEqual(ConversionEngine.convert(42, from: meter, to: kilogram), 42, accuracy: 0.000001)
    }

    func testAllUnitIDsAreUnique() {
        let ids = UnitCatalog.allUnits.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count)
    }

    func testEveryUnitHasSymbolAndName() {
        for unit in UnitCatalog.allUnits {
            XCTAssertFalse(unit.id.isEmpty)
            XCTAssertFalse(unit.name.isEmpty)
            XCTAssertFalse(unit.symbol.isEmpty)
        }
    }
}
