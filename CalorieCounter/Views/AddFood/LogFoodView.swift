import SwiftData
import SwiftUI

/// Portion picker: choose a serving or type an amount, see the resulting
/// nutrition live, then log it.
struct LogFoodView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let food: FoodItem
    let date: Date
    /// Called instead of `dismiss()` when the caller needs to close a whole
    /// sheet rather than just pop this screen.
    var onLogged: (() -> Void)?

    @State private var amountText: String
    @State private var selectedServing: Serving?
    @State private var meal: MealType

    init(food: FoodItem, meal: MealType, date: Date, onLogged: (() -> Void)? = nil) {
        self.food = food
        self.date = date
        self.onLogged = onLogged
        let defaultServing = food.pickableServings.first
        _selectedServing = State(initialValue: defaultServing)
        _amountText = State(initialValue: Format.amount(defaultServing?.grams ?? 100))
        _meal = State(initialValue: meal)
    }

    private var amount: Double {
        Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    private var nutrients: Nutrients {
        food.nutrients(forAmount: amount)
    }

    private var canSave: Bool {
        amount > 0
    }

    var body: some View {
        Form {
            Section {
                VStack(spacing: 12) {
                    Text(Format.calories(nutrients.calories))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .foregroundStyle(Theme.calories)

                    Text("kcal")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 0) {
                        ForEach(Macro.allCases) { macro in
                            VStack(spacing: 2) {
                                Text(macro.title)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(Format.macro(macro.value(in: nutrients)))
                                    .font(.subheadline.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(macro.color)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .animation(.snappy, value: nutrients)
            }

            Section("Porcja") {
                if !food.pickableServings.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(food.pickableServings) { serving in
                                ServingChip(
                                    serving: serving,
                                    isSelected: selectedServing == serving
                                ) {
                                    selectedServing = serving
                                    amountText = Format.amount(serving.grams)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }

                HStack {
                    Text("Ilość")
                    Spacer()
                    TextField("0", text: $amountText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 100)
                        .onChange(of: amountText) { _, _ in
                            // Typing a custom amount clears the chip selection.
                            if let serving = selectedServing,
                               Format.amount(serving.grams) != amountText {
                                selectedServing = nil
                            }
                        }
                    Text(food.unit.abbreviation)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Posiłek") {
                Picker("Posiłek", selection: $meal) {
                    ForEach(MealType.allCases) { type in
                        Text(type.title).tag(type)
                    }
                }
                .pickerStyle(.menu)
            }

            Section("Wartości \(food.unit.per100Label)") {
                LabeledContent("Kalorie", value: "\(Format.calories(food.per100.calories)) kcal")
                LabeledContent("Białko", value: Format.macro(food.per100.protein))
                LabeledContent("Węglowodany", value: Format.macro(food.per100.carbs))
                LabeledContent("Tłuszcz", value: Format.macro(food.per100.fat))
            }
        }
        .navigationTitle(food.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Dodaj", action: save)
                    .disabled(!canSave)
            }
        }
    }

    private func save() {
        let entry = FoodEntry(
            name: food.name,
            brand: food.brand,
            amount: amount,
            unit: food.unit,
            per100: food.per100,
            meal: meal,
            loggedAt: EntryDate.resolve(for: date),
            sourceFoodID: food.id
        )
        EntryStore.insert(entry, into: context)

        if let onLogged {
            onLogged()
        } else {
            dismiss()
        }
    }
}

/// One tappable serving suggestion.
struct ServingChip: View {
    let serving: Serving
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(serving.label)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(isSelected ? Theme.calories : Color(.tertiarySystemFill))
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        LogFoodView(food: FoodDatabase.all[0], meal: .breakfast, date: Date())
    }
    .modelContainer(PreviewData.container)
}
