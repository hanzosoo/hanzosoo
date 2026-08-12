import Foundation

/// Energy and macronutrients for some amount of food.
///
/// Values are additive, which makes it easy to fold a list of entries into a
/// daily total: `entries.reduce(.zero) { $0 + $1.nutrients }`.
struct Nutrients: Equatable, Hashable, Codable, Sendable {
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    static let zero = Nutrients(calories: 0, protein: 0, carbs: 0, fat: 0)

    init(calories: Double, protein: Double, carbs: Double, fat: Double) {
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
    }

    /// Energy computed from the macros alone (4/4/9 kcal per gram).
    var caloriesFromMacros: Double {
        protein * 4 + carbs * 4 + fat * 9
    }

    static func + (lhs: Nutrients, rhs: Nutrients) -> Nutrients {
        Nutrients(
            calories: lhs.calories + rhs.calories,
            protein: lhs.protein + rhs.protein,
            carbs: lhs.carbs + rhs.carbs,
            fat: lhs.fat + rhs.fat
        )
    }

    static func - (lhs: Nutrients, rhs: Nutrients) -> Nutrients {
        Nutrients(
            calories: lhs.calories - rhs.calories,
            protein: lhs.protein - rhs.protein,
            carbs: lhs.carbs - rhs.carbs,
            fat: lhs.fat - rhs.fat
        )
    }

    static func * (lhs: Nutrients, rhs: Double) -> Nutrients {
        Nutrients(
            calories: lhs.calories * rhs,
            protein: lhs.protein * rhs,
            carbs: lhs.carbs * rhs,
            fat: lhs.fat * rhs
        )
    }

    static func += (lhs: inout Nutrients, rhs: Nutrients) {
        lhs = lhs + rhs
    }
}

extension Sequence where Element == Nutrients {
    var total: Nutrients {
        reduce(.zero, +)
    }
}
