import Foundation

/// Whether a food is measured by weight or by volume. Nutrition is always
/// stored per 100 g / 100 ml, so the unit only affects labels.
enum FoodUnit: String, Codable, Sendable {
    case grams
    case milliliters

    var abbreviation: String {
        switch self {
        case .grams: "g"
        case .milliliters: "ml"
        }
    }

    var per100Label: String {
        "na 100 \(abbreviation)"
    }
}

/// A named portion, e.g. "kromka" weighing 35 g.
struct Serving: Identifiable, Hashable, Codable, Sendable {
    var name: String
    var grams: Double

    var id: String { "\(name)-\(grams)" }

    var label: String {
        "\(name) (\(Format.grams(grams)))"
    }
}

/// Broad grouping used to browse the built-in catalogue.
enum FoodCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case fruitsVegetables
    case grains
    case meatFish
    case dairy
    case fats
    case sweetsSnacks
    case drinks
    case dishes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fruitsVegetables: "Owoce i warzywa"
        case .grains: "Produkty zbożowe"
        case .meatFish: "Mięso i ryby"
        case .dairy: "Nabiał i jaja"
        case .fats: "Tłuszcze i orzechy"
        case .sweetsSnacks: "Słodycze i przekąski"
        case .drinks: "Napoje"
        case .dishes: "Dania gotowe"
        }
    }

    var symbolName: String {
        switch self {
        case .fruitsVegetables: "leaf.fill"
        case .grains: "birthday.cake.fill"
        case .meatFish: "fish.fill"
        case .dairy: "cup.and.saucer.fill"
        case .fats: "drop.fill"
        case .sweetsSnacks: "takeoutbag.and.cup.and.straw.fill"
        case .drinks: "waterbottle.fill"
        case .dishes: "fork.knife"
        }
    }
}

/// One food in the catalogue the user picks from. This is a value type: the
/// built-in list ships with the app, and user-created foods (`CustomFood`) are
/// converted into this shape before being shown.
struct FoodItem: Identifiable, Hashable, Sendable {
    var id: String
    var name: String
    var brand: String?
    var category: FoodCategory
    var unit: FoodUnit
    /// Energy and macros per 100 g / 100 ml.
    var per100: Nutrients
    var servings: [Serving]
    /// True for foods the user added themselves.
    var isCustom: Bool

    init(
        id: String,
        name: String,
        brand: String? = nil,
        category: FoodCategory,
        unit: FoodUnit = .grams,
        calories: Double,
        protein: Double,
        carbs: Double,
        fat: Double,
        servings: [Serving] = [],
        isCustom: Bool = false
    ) {
        self.id = id
        self.name = name
        self.brand = brand
        self.category = category
        self.unit = unit
        self.per100 = Nutrients(calories: calories, protein: protein, carbs: carbs, fat: fat)
        self.servings = servings
        self.isCustom = isCustom
    }

    /// Nutrition for an arbitrary amount, in the food's own unit.
    func nutrients(forAmount amount: Double) -> Nutrients {
        per100 * (amount / 100)
    }

    /// Portions offered in the amount picker: the food's own servings plus a
    /// 100 unit fallback so there is always something to tap.
    var pickableServings: [Serving] {
        servings.isEmpty ? [Serving(name: "porcja", grams: 100)] : servings
    }

    var subtitle: String {
        let energy = Format.calories(per100.calories)
        if let brand, !brand.isEmpty {
            return "\(brand) · \(energy) kcal \(unit.per100Label)"
        }
        return "\(energy) kcal \(unit.per100Label)"
    }
}
