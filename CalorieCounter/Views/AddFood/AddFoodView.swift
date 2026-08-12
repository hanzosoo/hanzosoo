import SwiftData
import SwiftUI

/// Picker sheet: search the catalogue, re-log something recent, browse by
/// category, or create a custom food.
struct AddFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \CustomFood.createdAt, order: .reverse) private var customFoods: [CustomFood]
    @Query private var recentEntries: [FoodEntry]

    let meal: MealType
    let date: Date

    @State private var query = ""
    @State private var isCreatingCustomFood = false
    @State private var quickAddCalories = ""
    @State private var isQuickAdding = false

    init(meal: MealType, date: Date) {
        self.meal = meal
        self.date = date

        var descriptor = FetchDescriptor<FoodEntry>(
            sortBy: [SortDescriptor(\FoodEntry.loggedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 80
        _recentEntries = Query(descriptor)
    }

    /// Catalogue plus the user's own foods.
    private var allFoods: [FoodItem] {
        FoodDatabase.all + customFoods.map(\.asFoodItem)
    }

    private var searchResults: [FoodItem] {
        FoodDatabase.search(query, in: allFoods)
    }

    /// Distinct foods from the log, most recent first.
    private var recentFoods: [FoodItem] {
        var seen = Set<String>()
        var result: [FoodItem] = []
        for entry in recentEntries {
            let food = resolvedFood(for: entry)
            guard seen.insert(food.id).inserted else { continue }
            result.append(food)
            if result.count == 12 { break }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            List {
                if query.isEmpty {
                    if !recentFoods.isEmpty {
                        Section("Ostatnio jedzone") {
                            ForEach(recentFoods) { food in
                                foodRow(food)
                            }
                        }
                    }

                    Section("Kategorie") {
                        ForEach(FoodCategory.allCases) { category in
                            NavigationLink {
                                CategoryFoodList(
                                    category: category,
                                    foods: allFoods.filter { $0.category == category },
                                    meal: meal,
                                    date: date,
                                    onLogged: { dismiss() }
                                )
                            } label: {
                                Label(category.title, systemImage: category.symbolName)
                            }
                        }
                    }

                    Section {
                        Button {
                            isCreatingCustomFood = true
                        } label: {
                            Label("Dodaj własny produkt", systemImage: "plus.app")
                        }

                        Button {
                            isQuickAdding = true
                        } label: {
                            Label("Szybko dodaj kalorie", systemImage: "bolt.fill")
                        }
                    }
                } else if searchResults.isEmpty {
                    ContentUnavailableView {
                        Label("Brak wyników", systemImage: "magnifyingglass")
                    } description: {
                        Text("Nie znaleziono „\(query)”.")
                    } actions: {
                        Button("Dodaj własny produkt") {
                            isCreatingCustomFood = true
                        }
                    }
                } else {
                    Section("Wyniki") {
                        ForEach(searchResults) { food in
                            foodRow(food)
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Szukaj produktu")
            .navigationTitle(meal.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
            }
            .sheet(isPresented: $isCreatingCustomFood) {
                CustomFoodEditorView()
            }
            .alert("Szybkie dodanie", isPresented: $isQuickAdding) {
                TextField("Kalorie", text: $quickAddCalories)
                    .keyboardType(.numberPad)
                Button("Anuluj", role: .cancel) { quickAddCalories = "" }
                Button("Dodaj") { quickAdd() }
            } message: {
                Text("Wpisz liczbę kcal, jeśli nie znasz dokładnego składu.")
            }
        }
    }

    private func foodRow(_ food: FoodItem) -> some View {
        NavigationLink {
            LogFoodView(food: food, meal: meal, date: date, onLogged: { dismiss() })
        } label: {
            FoodRowLabel(food: food)
        }
    }

    /// Prefers the catalogue entry (it has proper servings) over a snapshot.
    private func resolvedFood(for entry: FoodEntry) -> FoodItem {
        if let id = entry.sourceFoodID {
            if let catalogue = FoodDatabase.item(withID: id) { return catalogue }
            if let custom = customFoods.first(where: { $0.id == id }) { return custom.asFoodItem }
        }
        return entry.asFoodItem
    }

    private func quickAdd() {
        defer { quickAddCalories = "" }
        let normalized = quickAddCalories.replacingOccurrences(of: ",", with: ".")
        guard let calories = Double(normalized), calories > 0 else { return }

        let entry = FoodEntry(
            name: "Szybkie dodanie",
            amount: 100,
            per100: Nutrients(calories: calories, protein: 0, carbs: 0, fat: 0),
            meal: meal,
            loggedAt: EntryDate.resolve(for: date)
        )
        EntryStore.insert(entry, into: modelContext)
        dismiss()
    }
}

/// Two-line label shared by every food list.
struct FoodRowLabel: View {
    let food: FoodItem

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(food.name)
                    .font(.body)
                    .lineLimit(1)
                Text(food.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if food.isCustom {
                Image(systemName: "person.crop.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Własny produkt")
            }
        }
    }
}

/// All foods of one category.
private struct CategoryFoodList: View {
    let category: FoodCategory
    let foods: [FoodItem]
    let meal: MealType
    let date: Date
    let onLogged: () -> Void

    var body: some View {
        List {
            ForEach(foods.sorted { $0.name < $1.name }) { food in
                NavigationLink {
                    LogFoodView(food: food, meal: meal, date: date, onLogged: onLogged)
                } label: {
                    FoodRowLabel(food: food)
                }
            }
        }
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension FoodEntry {
    /// Turns a logged entry back into something the pickers can re-log.
    var asFoodItem: FoodItem {
        FoodItem(
            id: sourceFoodID ?? "entry-\(name.folded)",
            name: name,
            brand: brand,
            category: .dishes,
            unit: unit,
            calories: caloriesPer100,
            protein: proteinPer100,
            carbs: carbsPer100,
            fat: fatPer100,
            servings: [
                Serving(name: "poprzednia porcja", grams: amount),
                Serving(name: "100 \(unit.abbreviation)", grams: 100)
            ],
            isCustom: sourceFoodID == nil
        )
    }
}

#Preview {
    AddFoodView(meal: .lunch, date: Date())
        .modelContainer(PreviewData.container)
}
