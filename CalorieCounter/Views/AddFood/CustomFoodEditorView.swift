import SwiftData
import SwiftUI

/// Create or edit a user-defined food. Values are entered per 100 g/ml, the
/// same basis the rest of the app uses.
struct CustomFoodEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    /// Nil when creating a new food.
    var existing: CustomFood?

    @State private var name = ""
    @State private var brand = ""
    @State private var category: FoodCategory = .dishes
    @State private var unit: FoodUnit = .grams
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var servingName = ""
    @State private var servingGrams = ""

    private var enteredNutrients: Nutrients {
        Nutrients(
            calories: number(calories),
            protein: number(protein),
            carbs: number(carbs),
            fat: number(fat)
        )
    }

    /// Energy implied by the macros, shown as a sanity check.
    private var macroCalories: Double {
        enteredNutrients.caloriesFromMacros
    }

    private var isMismatched: Bool {
        let stated = enteredNutrients.calories
        guard stated > 0, macroCalories > 0 else { return false }
        return abs(stated - macroCalories) > max(30, stated * 0.15)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && enteredNutrients.calories >= 0
            && (enteredNutrients.calories > 0 || macroCalories > 0)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Produkt") {
                    TextField("Nazwa", text: $name)
                    TextField("Marka (opcjonalnie)", text: $brand)

                    Picker("Kategoria", selection: $category) {
                        ForEach(FoodCategory.allCases) { category in
                            Text(category.title).tag(category)
                        }
                    }

                    Picker("Jednostka", selection: $unit) {
                        Text("gramy").tag(FoodUnit.grams)
                        Text("mililitry").tag(FoodUnit.milliliters)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Wartości \(unit.per100Label)") {
                    nutrientField("Kalorie (kcal)", text: $calories)
                    nutrientField("Białko (g)", text: $protein)
                    nutrientField("Węglowodany (g)", text: $carbs)
                    nutrientField("Tłuszcz (g)", text: $fat)

                    if isMismatched {
                        Label(
                            "Z makroskładników wychodzi \(Format.calories(macroCalories)) kcal — sprawdź wartości.",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.footnote)
                        .foregroundStyle(.orange)
                    }
                }

                Section {
                    TextField("Nazwa porcji, np. opakowanie", text: $servingName)
                    HStack {
                        TextField("Waga porcji", text: $servingGrams)
                            .keyboardType(.decimalPad)
                        Text(unit.abbreviation)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Porcja (opcjonalnie)")
                } footer: {
                    Text("Ułatwia dodawanie — zamiast wpisywać gramy, wybierzesz gotową porcję.")
                }
            }
            .navigationTitle(existing == nil ? "Nowy produkt" : "Edytuj produkt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz", action: save)
                        .disabled(!canSave)
                }
            }
            .onAppear(perform: loadExisting)
        }
    }

    private func nutrientField(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
        }
    }

    private func number(_ text: String) -> Double {
        max(0, Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0)
    }

    private func loadExisting() {
        guard let existing, name.isEmpty else { return }
        name = existing.name
        brand = existing.brand ?? ""
        category = existing.category
        unit = existing.unit
        calories = Format.amount(existing.caloriesPer100)
        protein = Format.amount(existing.proteinPer100)
        carbs = Format.amount(existing.carbsPer100)
        fat = Format.amount(existing.fatPer100)
        servingName = existing.servingName ?? ""
        if let grams = existing.servingGrams {
            servingGrams = Format.amount(grams)
        }
    }

    private func save() {
        var nutrients = enteredNutrients
        // If only macros were filled in, derive the energy from them.
        if nutrients.calories == 0 && macroCalories > 0 {
            nutrients.calories = macroCalories.rounded()
        }

        let trimmedBrand = brand.trimmingCharacters(in: .whitespaces)
        let trimmedServing = servingName.trimmingCharacters(in: .whitespaces)
        let servingWeight = number(servingGrams)

        if let existing {
            existing.name = name.trimmingCharacters(in: .whitespaces)
            existing.brand = trimmedBrand.isEmpty ? nil : trimmedBrand
            existing.category = category
            existing.unit = unit
            existing.caloriesPer100 = nutrients.calories
            existing.proteinPer100 = nutrients.protein
            existing.carbsPer100 = nutrients.carbs
            existing.fatPer100 = nutrients.fat
            existing.servingName = trimmedServing.isEmpty ? nil : trimmedServing
            existing.servingGrams = servingWeight > 0 ? servingWeight : nil
            EntryStore.save(context)
        } else {
            let food = CustomFood(
                name: name.trimmingCharacters(in: .whitespaces),
                brand: trimmedBrand.isEmpty ? nil : trimmedBrand,
                category: category,
                unit: unit,
                per100: nutrients,
                servingName: trimmedServing.isEmpty ? nil : trimmedServing,
                servingGrams: servingWeight > 0 ? servingWeight : nil
            )
            EntryStore.insert(food, into: context)
        }

        dismiss()
    }
}

#Preview {
    CustomFoodEditorView()
        .modelContainer(PreviewData.container)
}
