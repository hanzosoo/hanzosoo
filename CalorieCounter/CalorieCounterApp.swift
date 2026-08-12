import SwiftData
import SwiftUI

@main
struct CalorieCounterApp: App {

    /// One store for the whole app: the log, custom foods, the profile and weight.
    let container: ModelContainer = {
        let schema = Schema([
            FoodEntry.self,
            CustomFood.self,
            UserProfile.self,
            WeightEntry.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // A store we cannot open is unrecoverable at launch; fall back to an
            // in-memory one so the app still runs instead of crashing on start.
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try! ModelContainer(for: schema, configurations: [fallback])
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}
