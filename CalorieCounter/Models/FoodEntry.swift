import Foundation
import SwiftData

/// A single food logged by the user at a point in time.
///
/// Nutrition is snapshotted per 100 g at the moment of logging, so editing a
/// custom food later never rewrites history.
@Model
final class FoodEntry {
    var name: String = ""
    var brand: String?
    /// Amount eaten, in the entry's unit (g or ml).
    var amount: Double = 0
    var unitRaw: String = FoodUnit.grams.rawValue
    var caloriesPer100: Double = 0
    var proteinPer100: Double = 0
    var carbsPer100: Double = 0
    var fatPer100: Double = 0
    var mealRaw: String = MealType.snack.rawValue
    var loggedAt: Date = Date()
    /// Start of the day the entry belongs to; keeps day queries cheap.
    var dayStart: Date = Date()
    /// Identifier of the catalogue food this came from, when there was one.
    var sourceFoodID: String?

    init(
        name: String,
        brand: String? = nil,
        amount: Double,
        unit: FoodUnit = .grams,
        per100: Nutrients,
        meal: MealType,
        loggedAt: Date = Date(),
        sourceFoodID: String? = nil,
        calendar: Calendar = .current
    ) {
        self.name = name
        self.brand = brand
        self.amount = amount
        self.unitRaw = unit.rawValue
        self.caloriesPer100 = per100.calories
        self.proteinPer100 = per100.protein
        self.carbsPer100 = per100.carbs
        self.fatPer100 = per100.fat
        self.mealRaw = meal.rawValue
        self.loggedAt = loggedAt
        self.dayStart = calendar.startOfDay(for: loggedAt)
        self.sourceFoodID = sourceFoodID
    }

    var unit: FoodUnit {
        get { FoodUnit(rawValue: unitRaw) ?? .grams }
        set { unitRaw = newValue.rawValue }
    }

    var meal: MealType {
        get { MealType(rawValue: mealRaw) ?? .snack }
        set { mealRaw = newValue.rawValue }
    }

    var per100: Nutrients {
        Nutrients(
            calories: caloriesPer100,
            protein: proteinPer100,
            carbs: carbsPer100,
            fat: fatPer100
        )
    }

    /// Nutrition actually consumed, i.e. scaled by the logged amount.
    var nutrients: Nutrients {
        per100 * (amount / 100)
    }

    var amountLabel: String {
        "\(Format.amount(amount)) \(unit.abbreviation)"
    }

    /// Moves the entry to another day/time, keeping `dayStart` consistent.
    func reschedule(to date: Date, calendar: Calendar = .current) {
        loggedAt = date
        dayStart = calendar.startOfDay(for: date)
    }
}
