import Foundation

enum ConversionEngine {
    static func convert(_ value: Double, from: UnitItem, to: UnitItem) -> Double {
        guard from.category == to.category else { return value }
        let base = from.toBase(value)
        return to.fromBase(base)
    }

    static func format(_ value: Double, locale: Locale = .current) -> String {
        if value.isNaN || value.isInfinite { return "—" }

        let absValue = abs(value)
        // Use significant-ish precision: up to 6 decimal places, trim trailing zeros.
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.minimumFractionDigits = 0

        if absValue != 0 && (absValue >= 1_000_000_000 || absValue < 0.0001) {
            // Scientific-ish fallback for extreme values while keeping readable output.
            let sci = NumberFormatter()
            sci.locale = locale
            sci.numberStyle = .scientific
            sci.maximumSignificantDigits = 8
            sci.usesGroupingSeparator = false
            return sci.string(from: NSNumber(value: value)) ?? String(value)
        }

        formatter.maximumFractionDigits = maxFractionDigits(for: absValue)
        let raw = formatter.string(from: NSNumber(value: value)) ?? String(value)
        return trimTrailingZeros(raw, locale: locale)
    }

    static func maxFractionDigits(for absValue: Double) -> Int {
        if absValue == 0 { return 0 }
        if absValue >= 1000 { return 2 }
        if absValue >= 100 { return 3 }
        if absValue >= 1 { return 4 }
        return 6
    }

    static func trimTrailingZeros(_ string: String, locale: Locale) -> String {
        let decimalSeparator = locale.decimalSeparator ?? "."
        guard string.contains(decimalSeparator) else { return string }
        var result = string
        while result.last == "0" {
            result.removeLast()
        }
        if result.hasSuffix(decimalSeparator) {
            result.removeLast()
        }
        return result
    }

    static func parseInput(_ text: String, locale: Locale = .current) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed == "-" || trimmed == "+" || trimmed == "." || trimmed == "," || trimmed == "-." || trimmed == "-," { return nil }

        var normalized = trimmed
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "\u{00A0}", with: "")
            .replacingOccurrences(of: "\u{202F}", with: "")
            .replacingOccurrences(of: "'", with: "")

        let hasDot = normalized.contains(".")
        let hasComma = normalized.contains(",")

        if hasDot && hasComma {
            // Last separator is decimal separator; other is grouping.
            if let lastDot = normalized.lastIndex(of: "."), let lastComma = normalized.lastIndex(of: ",") {
                if lastDot > lastComma {
                    normalized = normalized.replacingOccurrences(of: ",", with: "")
                } else {
                    normalized = normalized.replacingOccurrences(of: ".", with: "")
                    normalized = normalized.replacingOccurrences(of: ",", with: ".")
                }
            }
        } else if hasComma {
            // Treat single comma as decimal separator.
            let parts = normalized.split(separator: ",", omittingEmptySubsequences: false)
            if parts.count == 2 {
                normalized = normalized.replacingOccurrences(of: ",", with: ".")
            } else {
                normalized = normalized.replacingOccurrences(of: ",", with: "")
            }
        } else if hasDot {
            let parts = normalized.split(separator: ".", omittingEmptySubsequences: false)
            if parts.count > 2 {
                normalized = normalized.replacingOccurrences(of: ".", with: "")
            }
        }

        if normalized.hasPrefix("+") {
            normalized.removeFirst()
        }

        return Double(normalized)
    }
}
