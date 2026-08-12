import Foundation
import SwiftData

/// Small helpers around writing to the store, so views don't repeat
/// insert/save/error handling.
enum EntryStore {

    static func insert(_ entry: FoodEntry, into context: ModelContext) {
        context.insert(entry)
        save(context)
    }

    static func delete(_ entry: FoodEntry, from context: ModelContext) {
        context.delete(entry)
        save(context)
    }

    static func insert(_ food: CustomFood, into context: ModelContext) {
        context.insert(food)
        save(context)
    }

    /// Records today's weight, replacing an earlier measurement from the same day.
    static func recordWeight(
        _ weightKg: Double,
        on date: Date = Date(),
        in context: ModelContext,
        calendar: Calendar = .current
    ) {
        let dayStart = calendar.startOfDay(for: date)
        let descriptor = FetchDescriptor<WeightEntry>(
            predicate: #Predicate { $0.dayStart == dayStart }
        )
        if let existing = try? context.fetch(descriptor), let entry = existing.first {
            entry.weightKg = weightKg
            entry.date = date
        } else {
            context.insert(WeightEntry(weightKg: weightKg, date: date, calendar: calendar))
        }
        save(context)
    }

    static func save(_ context: ModelContext) {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            // Nothing user-facing to do here: SwiftData keeps the change in the
            // context and will retry on the next save.
            assertionFailure("Nie udało się zapisać zmian: \(error)")
        }
    }
}

/// Picks the timestamp a new entry should carry.
enum EntryDate {
    /// Today keeps the current time; other days land at noon so ordering within
    /// the day stays sensible.
    static func resolve(for day: Date, now: Date = Date(), calendar: Calendar = .current) -> Date {
        if calendar.isDate(day, inSameDayAs: now) { return now }
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
    }
}
