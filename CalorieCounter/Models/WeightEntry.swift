import Foundation
import SwiftData

/// A body-weight measurement, one per day at most.
@Model
final class WeightEntry {
    var weightKg: Double = 0
    var date: Date = Date()
    var dayStart: Date = Date()

    init(weightKg: Double, date: Date = Date(), calendar: Calendar = .current) {
        self.weightKg = weightKg
        self.date = date
        self.dayStart = calendar.startOfDay(for: date)
    }
}
