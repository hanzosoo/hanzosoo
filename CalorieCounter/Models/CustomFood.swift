import Foundation
import SwiftData

/// A food the user defined themselves, stored alongside the built-in catalogue.
@Model
final class CustomFood {
    @Attribute(.unique) var id: String = UUID().uuidString
    var name: String = ""
    var brand: String?
    var categoryRaw: String = FoodCategory.dishes.rawValue
    var unitRaw: String = FoodUnit.grams.rawValue
    var caloriesPer100: Double = 0
    var proteinPer100: Double = 0
    var carbsPer100: Double = 0
    var fatPer100: Double = 0
    /// Optional named portion, e.g. "opakowanie" of 250 g.
    var servingName: String?
    var servingGrams: Double?
    var createdAt: Date = Date()

    init(
        name: String,
        brand: String? = nil,
        category: FoodCategory = .dishes,
        unit: FoodUnit = .grams,
        per100: Nutrients,
        servingName: String? = nil,
        servingGrams: Double? = nil
    ) {
        self.id = UUID().uuidString
        self.name = name
        self.brand = brand
        self.categoryRaw = category.rawValue
        self.unitRaw = unit.rawValue
        self.caloriesPer100 = per100.calories
        self.proteinPer100 = per100.protein
        self.carbsPer100 = per100.carbs
        self.fatPer100 = per100.fat
        self.servingName = servingName
        self.servingGrams = servingGrams
        self.createdAt = Date()
    }

    var category: FoodCategory {
        get { FoodCategory(rawValue: categoryRaw) ?? .dishes }
        set { categoryRaw = newValue.rawValue }
    }

    var unit: FoodUnit {
        get { FoodUnit(rawValue: unitRaw) ?? .grams }
        set { unitRaw = newValue.rawValue }
    }

    /// Bridges the stored model into the shape the pickers work with.
    var asFoodItem: FoodItem {
        var servings: [Serving] = []
        if let servingName, let servingGrams, servingGrams > 0 {
            servings.append(Serving(name: servingName, grams: servingGrams))
        }
        servings.append(Serving(name: "100 \(unit.abbreviation)", grams: 100))

        return FoodItem(
            id: id,
            name: name,
            brand: brand,
            category: category,
            unit: unit,
            calories: caloriesPer100,
            protein: proteinPer100,
            carbs: carbsPer100,
            fat: fatPer100,
            servings: servings,
            isCustom: true
        )
    }
}
