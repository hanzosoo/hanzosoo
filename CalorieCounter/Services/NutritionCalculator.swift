import Foundation

/// Energy and macro maths, kept free of SwiftUI and SwiftData so it can be
/// reasoned about (and tested) on its own.
enum NutritionCalculator {

    /// Mifflin–St Jeor basal metabolic rate, in kcal per day.
    static func basalMetabolicRate(
        sex: BiologicalSex,
        age: Int,
        heightCm: Double,
        weightKg: Double
    ) -> Double {
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(age)
        let offset: Double = switch sex {
        case .male: 5
        case .female: -161
        }
        return max(0, base + offset)
    }

    /// Total daily energy expenditure: BMR scaled by activity.
    static func maintenanceCalories(
        bmr: Double,
        activity: ActivityLevel
    ) -> Double {
        bmr * activity.multiplier
    }

    /// The calorie goal before macros are split out of it.
    static func calorieTarget(for profile: UserProfile) -> Double {
        guard profile.usesAutomaticTargets else {
            return max(1000, profile.manualCalorieGoal)
        }
        let target = profile.maintenanceCalories * profile.goal.calorieFactor
        // Never recommend an aggressively low intake.
        let floor = profile.sex == .male ? 1500.0 : 1200.0
        return max(floor, target.rounded())
    }

    /// Calories plus a protein/fat/carb split.
    ///
    /// Protein is anchored to body weight, fat takes a share of the calories,
    /// and carbohydrates absorb whatever energy is left.
    static func dailyTarget(for profile: UserProfile) -> Nutrients {
        let calories = calorieTarget(for: profile)
        let goal = profile.goal

        let protein = (profile.weightKg * goal.proteinPerKilogram).rounded()
        let fat = (calories * goal.fatShare / 9).rounded()

        let remaining = calories - protein * 4 - fat * 9
        let carbs = max(0, remaining / 4).rounded()

        return Nutrients(calories: calories, protein: protein, carbs: carbs, fat: fat)
    }

    /// Fraction of a target that has been consumed, clamped for display.
    /// Returns 0 when there is no target to divide by.
    static func progress(consumed: Double, target: Double) -> Double {
        guard target > 0 else { return 0 }
        return min(max(consumed / target, 0), 1)
    }

    /// Share of total energy contributed by each macro, useful for the split bar.
    /// Falls back to an even split when nothing has been logged yet.
    static func macroShares(_ nutrients: Nutrients) -> (protein: Double, carbs: Double, fat: Double) {
        let energy = nutrients.caloriesFromMacros
        guard energy > 0 else { return (0, 0, 0) }
        return (
            nutrients.protein * 4 / energy,
            nutrients.carbs * 4 / energy,
            nutrients.fat * 9 / energy
        )
    }
}
