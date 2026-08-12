import Foundation

/// A day's worth of entries, folded into the numbers the UI shows.
struct DaySummary: Identifiable, Equatable {
    let date: Date
    let consumed: Nutrients
    let target: Nutrients
    let entryCount: Int

    var id: Date { date }

    var remainingCalories: Double {
        target.calories - consumed.calories
    }

    var isOverTarget: Bool {
        remainingCalories < 0
    }

    var calorieProgress: Double {
        NutritionCalculator.progress(consumed: consumed.calories, target: target.calories)
    }

    /// Progress that keeps growing past 1 — used to colour the "over" state.
    var rawCalorieProgress: Double {
        guard target.calories > 0 else { return 0 }
        return consumed.calories / target.calories
    }

    static func empty(for date: Date, target: Nutrients) -> DaySummary {
        DaySummary(date: date, consumed: .zero, target: target, entryCount: 0)
    }
}

enum DayAggregator {

    /// Folds entries into a summary for one day.
    static func summary(
        for date: Date,
        entries: [FoodEntry],
        target: Nutrients,
        calendar: Calendar = .current
    ) -> DaySummary {
        let dayEntries = entries.filter { calendar.isDate($0.loggedAt, inSameDayAs: date) }
        return DaySummary(
            date: calendar.startOfDay(for: date),
            consumed: dayEntries.map(\.nutrients).total,
            target: target,
            entryCount: dayEntries.count
        )
    }

    /// One summary per day that has entries, newest first.
    static func summaries(
        entries: [FoodEntry],
        target: Nutrients,
        calendar: Calendar = .current
    ) -> [DaySummary] {
        let grouped = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.loggedAt) }
        return grouped
            .map { day, dayEntries in
                DaySummary(
                    date: day,
                    consumed: dayEntries.map(\.nutrients).total,
                    target: target,
                    entryCount: dayEntries.count
                )
            }
            .sorted { $0.date > $1.date }
    }

    /// A summary for each of the last `count` days, including empty ones, oldest first.
    static func trailingDays(
        _ count: Int,
        endingOn endDate: Date = Date(),
        entries: [FoodEntry],
        target: Nutrients,
        calendar: Calendar = .current
    ) -> [DaySummary] {
        let grouped = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.loggedAt) }
        let today = calendar.startOfDay(for: endDate)

        return (0..<max(count, 0)).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let dayEntries = grouped[day] ?? []
            return DaySummary(
                date: day,
                consumed: dayEntries.map(\.nutrients).total,
                target: target,
                entryCount: dayEntries.count
            )
        }
    }

    /// Entries of a day split by meal, in meal order.
    static func byMeal(_ entries: [FoodEntry]) -> [(meal: MealType, entries: [FoodEntry])] {
        MealType.allCases
            .sorted { $0.sortOrder < $1.sortOrder }
            .map { meal in
                let mealEntries = entries
                    .filter { $0.meal == meal }
                    .sorted { $0.loggedAt < $1.loggedAt }
                return (meal, mealEntries)
            }
    }

    /// Average daily calories across days that actually have entries.
    static func averageCalories(_ summaries: [DaySummary]) -> Double {
        let logged = summaries.filter { $0.entryCount > 0 }
        guard !logged.isEmpty else { return 0 }
        return logged.map(\.consumed.calories).reduce(0, +) / Double(logged.count)
    }

    /// Number of days in a row (ending today) that have at least one entry.
    static func streak(
        entries: [FoodEntry],
        today: Date = Date(),
        calendar: Calendar = .current
    ) -> Int {
        let days = Set(entries.map { calendar.startOfDay(for: $0.loggedAt) })
        var streak = 0
        var cursor = calendar.startOfDay(for: today)

        // Today not being logged yet shouldn't break yesterday's streak.
        if !days.contains(cursor) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
            cursor = yesterday
        }

        while days.contains(cursor) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return streak
    }
}
