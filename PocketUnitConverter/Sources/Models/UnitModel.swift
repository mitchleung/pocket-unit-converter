import Foundation

enum UnitCategory: String, CaseIterable, Identifiable, Codable {
    case length = "Length"
    case weightMass = "Weight / Mass"
    case volume = "Volume"
    case temperature = "Temperature"
    case area = "Area"

    var id: String { rawValue }

    var units: [UnitItem] {
        switch self {
        case .length:
            return [
                UnitItem(id: "length.mm", name: "Millimeter", symbol: "mm", category: self, toBase: { $0 / 1000 }, fromBase: { $0 * 1000 }),
                UnitItem(id: "length.cm", name: "Centimeter", symbol: "cm", category: self, toBase: { $0 / 100 }, fromBase: { $0 * 100 }),
                UnitItem(id: "length.m", name: "Meter", symbol: "m", category: self, toBase: { $0 }, fromBase: { $0 }),
                UnitItem(id: "length.km", name: "Kilometer", symbol: "km", category: self, toBase: { $0 * 1000 }, fromBase: { $0 / 1000 }),
                UnitItem(id: "length.in", name: "Inch", symbol: "in", category: self, toBase: { $0 * 0.0254 }, fromBase: { $0 / 0.0254 }),
                UnitItem(id: "length.ft", name: "Foot", symbol: "ft", category: self, toBase: { $0 * 0.3048 }, fromBase: { $0 / 0.3048 }),
                UnitItem(id: "length.yd", name: "Yard", symbol: "yd", category: self, toBase: { $0 * 0.9144 }, fromBase: { $0 / 0.9144 }),
                UnitItem(id: "length.mi", name: "Mile", symbol: "mi", category: self, toBase: { $0 * 1609.344 }, fromBase: { $0 / 1609.344 })
            ]
        case .weightMass:
            return [
                UnitItem(id: "weight.mg", name: "Milligram", symbol: "mg", category: self, toBase: { $0 / 1_000_000 }, fromBase: { $0 * 1_000_000 }),
                UnitItem(id: "weight.g", name: "Gram", symbol: "g", category: self, toBase: { $0 / 1000 }, fromBase: { $0 * 1000 }),
                UnitItem(id: "weight.kg", name: "Kilogram", symbol: "kg", category: self, toBase: { $0 }, fromBase: { $0 }),
                UnitItem(id: "weight.t", name: "Metric Ton", symbol: "t", category: self, toBase: { $0 * 1000 }, fromBase: { $0 / 1000 }),
                UnitItem(id: "weight.oz", name: "Ounce", symbol: "oz", category: self, toBase: { $0 * 0.028349523125 }, fromBase: { $0 / 0.028349523125 }),
                UnitItem(id: "weight.lb", name: "Pound", symbol: "lb", category: self, toBase: { $0 * 0.45359237 }, fromBase: { $0 / 0.45359237 }),
                UnitItem(id: "weight.st", name: "Stone", symbol: "st", category: self, toBase: { $0 * 6.35029318 }, fromBase: { $0 / 6.35029318 })
            ]
        case .volume:
            return [
                UnitItem(id: "volume.ml", name: "Milliliter", symbol: "mL", category: self, toBase: { $0 / 1000 }, fromBase: { $0 * 1000 }),
                UnitItem(id: "volume.l", name: "Liter", symbol: "L", category: self, toBase: { $0 }, fromBase: { $0 }),
                UnitItem(id: "volume.m3", name: "Cubic Meter", symbol: "m³", category: self, toBase: { $0 * 1000 }, fromBase: { $0 / 1000 }),
                UnitItem(id: "volume.us_tsp", name: "US Teaspoon", symbol: "US tsp", category: self, toBase: { $0 * 0.00492892159375 }, fromBase: { $0 / 0.00492892159375 }),
                UnitItem(id: "volume.us_tbsp", name: "US Tablespoon", symbol: "US tbsp", category: self, toBase: { $0 * 0.01478676478125 }, fromBase: { $0 / 0.01478676478125 }),
                UnitItem(id: "volume.us_floz", name: "US Fluid Ounce", symbol: "US fl oz", category: self, toBase: { $0 * 0.0295735295625 }, fromBase: { $0 / 0.0295735295625 }),
                UnitItem(id: "volume.us_cup", name: "US Cup", symbol: "US cup", category: self, toBase: { $0 * 0.2365882365 }, fromBase: { $0 / 0.2365882365 }),
                UnitItem(id: "volume.us_pt", name: "US Pint", symbol: "US pt", category: self, toBase: { $0 * 0.473176473 }, fromBase: { $0 / 0.473176473 }),
                UnitItem(id: "volume.us_qt", name: "US Quart", symbol: "US qt", category: self, toBase: { $0 * 0.946352946 }, fromBase: { $0 / 0.946352946 }),
                UnitItem(id: "volume.us_gal", name: "US Gallon", symbol: "US gal", category: self, toBase: { $0 * 3.785411784 }, fromBase: { $0 / 3.785411784 }),
                UnitItem(id: "volume.uk_floz", name: "UK Fluid Ounce", symbol: "UK fl oz", category: self, toBase: { $0 * 0.0284130625 }, fromBase: { $0 / 0.0284130625 }),
                UnitItem(id: "volume.uk_pt", name: "UK Pint", symbol: "UK pt", category: self, toBase: { $0 * 0.56826125 }, fromBase: { $0 / 0.56826125 }),
                UnitItem(id: "volume.uk_qt", name: "UK Quart", symbol: "UK qt", category: self, toBase: { $0 * 1.1365225 }, fromBase: { $0 / 1.1365225 }),
                UnitItem(id: "volume.uk_gal", name: "UK Gallon", symbol: "UK gal", category: self, toBase: { $0 * 4.54609 }, fromBase: { $0 / 4.54609 })
            ]
        case .temperature:
            return [
                UnitItem(id: "temp.c", name: "Celsius", symbol: "°C", category: self, toBase: { $0 }, fromBase: { $0 }),
                UnitItem(id: "temp.f", name: "Fahrenheit", symbol: "°F", category: self, toBase: { ($0 - 32) * 5 / 9 }, fromBase: { ($0 * 9 / 5) + 32 }),
                UnitItem(id: "temp.k", name: "Kelvin", symbol: "K", category: self, toBase: { $0 - 273.15 }, fromBase: { $0 + 273.15 })
            ]
        case .area:
            return [
                UnitItem(id: "area.mm2", name: "Square Millimeter", symbol: "mm²", category: self, toBase: { $0 / 1_000_000 }, fromBase: { $0 * 1_000_000 }),
                UnitItem(id: "area.cm2", name: "Square Centimeter", symbol: "cm²", category: self, toBase: { $0 / 10_000 }, fromBase: { $0 * 10_000 }),
                UnitItem(id: "area.m2", name: "Square Meter", symbol: "m²", category: self, toBase: { $0 }, fromBase: { $0 }),
                UnitItem(id: "area.km2", name: "Square Kilometer", symbol: "km²", category: self, toBase: { $0 * 1_000_000 }, fromBase: { $0 / 1_000_000 }),
                UnitItem(id: "area.in2", name: "Square Inch", symbol: "in²", category: self, toBase: { $0 * 0.00064516 }, fromBase: { $0 / 0.00064516 }),
                UnitItem(id: "area.ft2", name: "Square Foot", symbol: "ft²", category: self, toBase: { $0 * 0.09290304 }, fromBase: { $0 / 0.09290304 }),
                UnitItem(id: "area.yd2", name: "Square Yard", symbol: "yd²", category: self, toBase: { $0 * 0.83612736 }, fromBase: { $0 / 0.83612736 }),
                UnitItem(id: "area.ac", name: "Acre", symbol: "ac", category: self, toBase: { $0 * 4046.8564224 }, fromBase: { $0 / 4046.8564224 }),
                UnitItem(id: "area.ha", name: "Hectare", symbol: "ha", category: self, toBase: { $0 * 10_000 }, fromBase: { $0 / 10_000 })
            ]
        }
    }

    var defaultFrom: UnitItem {
        switch self {
        case .length: return units.first(where: { $0.id == "length.m" })!
        case .weightMass: return units.first(where: { $0.id == "weight.kg" })!
        case .volume: return units.first(where: { $0.id == "volume.l" })!
        case .temperature: return units.first(where: { $0.id == "temp.c" })!
        case .area: return units.first(where: { $0.id == "area.m2" })!
        }
    }

    var defaultTo: UnitItem {
        switch self {
        case .length: return units.first(where: { $0.id == "length.ft" })!
        case .weightMass: return units.first(where: { $0.id == "weight.lb" })!
        case .volume: return units.first(where: { $0.id == "volume.us_gal" })!
        case .temperature: return units.first(where: { $0.id == "temp.f" })!
        case .area: return units.first(where: { $0.id == "area.ft2" })!
        }
    }
}

struct UnitItem: Identifiable, Hashable {
    let id: String
    let name: String
    let symbol: String
    let category: UnitCategory
    let toBase: (Double) -> Double
    let fromBase: (Double) -> Double

    static func == (lhs: UnitItem, rhs: UnitItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct UnitCatalog {
    static let categories: [UnitCategory] = UnitCategory.allCases

    static let allUnits: [UnitItem] = categories.flatMap { $0.units }

    static func unit(for id: String) -> UnitItem? {
        allUnits.first(where: { $0.id == id })
    }

    static func firstUnit(in category: UnitCategory) -> UnitItem {
        category.units[0]
    }

    static var defaultFrom: UnitItem {
        UnitCategory.length.defaultFrom
    }

    static var defaultTo: UnitItem {
        UnitCategory.length.defaultTo
    }
}
