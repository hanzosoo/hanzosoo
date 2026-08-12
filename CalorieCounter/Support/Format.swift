import Foundation

/// Number and date formatting used across the UI.
enum Format {
    private static let integer: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    private static let oneDecimal: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 1
        return formatter
    }()

    /// Whole kilocalories, e.g. "1 850".
    static func calories(_ value: Double) -> String {
        integer.string(from: NSNumber(value: value.rounded())) ?? "0"
    }

    /// Grams of a macro, e.g. "128 g" — no decimals, they add noise.
    static func macro(_ value: Double) -> String {
        "\(integer.string(from: NSNumber(value: value.rounded())) ?? "0") g"
    }

    /// A weight/volume amount, keeping one decimal only when it matters.
    static func amount(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        if rounded == rounded.rounded() {
            return integer.string(from: NSNumber(value: rounded)) ?? "0"
        }
        return oneDecimal.string(from: NSNumber(value: rounded)) ?? "0"
    }

    static func grams(_ value: Double) -> String {
        "\(amount(value)) g"
    }

    static func kilograms(_ value: Double) -> String {
        "\(oneDecimal.string(from: NSNumber(value: value)) ?? "0") kg"
    }

    /// "12:30"
    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    /// "Dziś", "Wczoraj", or a written-out date.
    static func relativeDay(_ date: Date, calendar: Calendar = .current) -> String {
        if calendar.isDateInToday(date) { return "Dziś" }
        if calendar.isDateInYesterday(date) { return "Wczoraj" }
        if calendar.isDateInTomorrow(date) { return "Jutro" }
        return date.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    /// Short weekday initial used as a chart axis label.
    static func weekdayInitial(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.narrow))
    }
}
