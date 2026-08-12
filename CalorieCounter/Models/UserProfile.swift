import Foundation
import SwiftData

enum BiologicalSex: String, CaseIterable, Codable, Identifiable, Sendable {
    case female
    case male

    var id: String { rawValue }

    var title: String {
        switch self {
        case .female: "Kobieta"
        case .male: "Mężczyzna"
        }
    }
}

/// Activity multipliers applied to BMR (Harris–Benedict style factors).
enum ActivityLevel: String, CaseIterable, Codable, Identifiable, Sendable {
    case sedentary
    case light
    case moderate
    case active
    case veryActive

    var id: String { rawValue }

    var multiplier: Double {
        switch self {
        case .sedentary: 1.2
        case .light: 1.375
        case .moderate: 1.55
        case .active: 1.725
        case .veryActive: 1.9
        }
    }

    var title: String {
        switch self {
        case .sedentary: "Siedzący"
        case .light: "Lekko aktywny"
        case .moderate: "Umiarkowanie aktywny"
        case .active: "Aktywny"
        case .veryActive: "Bardzo aktywny"
        }
    }

    var subtitle: String {
        switch self {
        case .sedentary: "Praca biurowa, brak treningów"
        case .light: "Trening 1–3 razy w tygodniu"
        case .moderate: "Trening 3–5 razy w tygodniu"
        case .active: "Trening 6–7 razy w tygodniu"
        case .veryActive: "Praca fizyczna lub dwa treningi dziennie"
        }
    }
}

/// What the user wants their weight to do, expressed as a change to TDEE.
enum WeightGoal: String, CaseIterable, Codable, Identifiable, Sendable {
    case lose
    case maintain
    case gain

    var id: String { rawValue }

    /// Multiplier applied to maintenance calories.
    var calorieFactor: Double {
        switch self {
        case .lose: 0.80
        case .maintain: 1.0
        case .gain: 1.12
        }
    }

    var title: String {
        switch self {
        case .lose: "Redukcja"
        case .maintain: "Utrzymanie"
        case .gain: "Masa"
        }
    }

    var subtitle: String {
        switch self {
        case .lose: "Deficyt ok. 20%"
        case .maintain: "Zapotrzebowanie bez zmian"
        case .gain: "Nadwyżka ok. 12%"
        }
    }

    /// Protein target in grams per kilogram of body weight.
    var proteinPerKilogram: Double {
        switch self {
        case .lose: 2.0
        case .maintain: 1.6
        case .gain: 1.8
        }
    }

    /// Share of calories coming from fat.
    var fatShare: Double {
        switch self {
        case .lose: 0.28
        case .maintain: 0.30
        case .gain: 0.27
        }
    }
}

/// The single stored profile. Everything the targets depend on lives here.
@Model
final class UserProfile {
    var sexRaw: String = BiologicalSex.female.rawValue
    var age: Int = 30
    var heightCm: Double = 170
    var weightKg: Double = 70
    var activityRaw: String = ActivityLevel.light.rawValue
    var goalRaw: String = WeightGoal.maintain.rawValue
    /// When false, `manualCalorieGoal` wins over the computed target.
    var usesAutomaticTargets: Bool = true
    var manualCalorieGoal: Double = 2000
    /// Set once the user has been through the welcome screen.
    var hasCompletedSetup: Bool = false
    var createdAt: Date = Date()

    init() {}

    var sex: BiologicalSex {
        get { BiologicalSex(rawValue: sexRaw) ?? .female }
        set { sexRaw = newValue.rawValue }
    }

    var activity: ActivityLevel {
        get { ActivityLevel(rawValue: activityRaw) ?? .light }
        set { activityRaw = newValue.rawValue }
    }

    var goal: WeightGoal {
        get { WeightGoal(rawValue: goalRaw) ?? .maintain }
        set { goalRaw = newValue.rawValue }
    }

    /// Basal metabolic rate (Mifflin–St Jeor).
    var basalMetabolicRate: Double {
        NutritionCalculator.basalMetabolicRate(
            sex: sex,
            age: age,
            heightCm: heightCm,
            weightKg: weightKg
        )
    }

    /// Maintenance calories: BMR scaled by the activity level.
    var maintenanceCalories: Double {
        basalMetabolicRate * activity.multiplier
    }

    /// Calories and macros the day is measured against.
    var dailyTarget: Nutrients {
        NutritionCalculator.dailyTarget(for: self)
    }
}
