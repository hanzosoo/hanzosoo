import Foundation
import SwiftData

/// In-memory container with a profile and a few days of entries, so SwiftUI
/// previews show a populated app instead of empty states.
enum PreviewData {

    @MainActor
    static let container: ModelContainer = {
        let schema = Schema([FoodEntry.self, CustomFood.self, UserProfile.self, WeightEntry.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        let context = container.mainContext

        let profile = UserProfile()
        profile.sex = .male
        profile.age = 31
        profile.heightCm = 182
        profile.weightKg = 84
        profile.activity = .moderate
        profile.goal = .lose
        profile.hasCompletedSetup = true
        context.insert(profile)

        let calendar = Calendar.current
        let samples: [(String, MealType, Int)] = [
            ("oats", .breakfast, 0),
            ("milk-2", .breakfast, 0),
            ("banana", .breakfast, 0),
            ("chicken-breast", .lunch, 0),
            ("rice-white", .lunch, 0),
            ("salad-chicken", .dinner, 1),
            ("pierogi-ruskie", .dinner, 1),
            ("chocolate-dark", .snack, 1),
            ("pizza-margherita", .dinner, 2)
        ]

        for (foodID, meal, daysAgo) in samples {
            guard let food = FoodDatabase.item(withID: foodID),
                  let day = calendar.date(byAdding: .day, value: -daysAgo, to: Date())
            else { continue }
            let serving = food.pickableServings[0]
            context.insert(
                FoodEntry(
                    name: food.name,
                    brand: food.brand,
                    amount: serving.grams,
                    unit: food.unit,
                    per100: food.per100,
                    meal: meal,
                    loggedAt: day,
                    sourceFoodID: food.id
                )
            )
        }

        context.insert(WeightEntry(weightKg: 84.4))
        return container
    }()
}
