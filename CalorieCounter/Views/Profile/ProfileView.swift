import SwiftData
import SwiftUI

/// Goals, body data, custom foods and data management.
struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Bindable var profile: UserProfile

    @Query(sort: \CustomFood.createdAt, order: .reverse) private var customFoods: [CustomFood]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var isEditingWeight = false
    @State private var weightText = ""
    @State private var isCreatingCustomFood = false
    @State private var editingCustomFood: CustomFood?
    @State private var showResetConfirmation = false

    private var target: Nutrients { profile.dailyTarget }

    var body: some View {
        NavigationStack {
            Form {
                targetSection
                goalSection
                bodySection
                customFoodsSection
                dataSection
            }
            .navigationTitle("Profil")
            .sheet(isPresented: $isCreatingCustomFood) {
                CustomFoodEditorView()
            }
            .sheet(item: $editingCustomFood) { food in
                CustomFoodEditorView(existing: food)
            }
            .alert("Aktualna waga", isPresented: $isEditingWeight) {
                TextField("kg", text: $weightText)
                    .keyboardType(.decimalPad)
                Button("Anuluj", role: .cancel) { weightText = "" }
                Button("Zapisz") { saveWeight() }
            } message: {
                Text("Zapisujemy jeden pomiar dziennie.")
            }
            .confirmationDialog(
                "Usunąć całą historię posiłków?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Usuń wszystko", role: .destructive) { resetLog() }
                Button("Anuluj", role: .cancel) {}
            } message: {
                Text("Profil i własne produkty zostaną zachowane.")
            }
        }
    }

    private var targetSection: some View {
        Section("Dzienny cel") {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Format.calories(target.calories))
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.calories)
                    Text("kcal dziennie")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    ForEach(Macro.allCases) { macro in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(macro.color)
                                .frame(width: 8, height: 8)
                            Text("\(macro.title) \(Format.macro(macro.value(in: target)))")
                                .font(.caption.monospacedDigit())
                        }
                    }
                }
            }
            .padding(.vertical, 4)

            Toggle("Wyliczaj automatycznie", isOn: $profile.usesAutomaticTargets)

            if !profile.usesAutomaticTargets {
                LabeledStepper(
                    title: "Własny cel",
                    value: $profile.manualCalorieGoal,
                    range: 1000...6000,
                    step: 50,
                    format: { "\(Format.calories($0)) kcal" }
                )
            } else {
                LabeledContent("Przemiana podstawowa", value: "\(Format.calories(profile.basalMetabolicRate)) kcal")
                LabeledContent("Zapotrzebowanie", value: "\(Format.calories(profile.maintenanceCalories)) kcal")
            }
        }
    }

    private var goalSection: some View {
        Section("Cel wagowy") {
            ForEach(WeightGoal.allCases) { goal in
                SelectableRow(
                    title: goal.title,
                    subtitle: goal.subtitle,
                    isSelected: profile.goal == goal
                ) {
                    profile.goal = goal
                    EntryStore.save(context)
                }
            }
        }
    }

    private var bodySection: some View {
        Section("Twoje dane") {
            Picker("Płeć", selection: $profile.sex) {
                ForEach(BiologicalSex.allCases) { sex in
                    Text(sex.title).tag(sex)
                }
            }

            LabeledStepper(
                title: "Wiek",
                value: Binding(
                    get: { Double(profile.age) },
                    set: { profile.age = Int($0) }
                ),
                range: 14...100,
                step: 1,
                format: { "\(Int($0)) lat" }
            )

            LabeledStepper(
                title: "Wzrost",
                value: $profile.heightCm,
                range: 120...220,
                step: 1,
                format: { "\(Int($0)) cm" }
            )

            Picker("Aktywność", selection: $profile.activity) {
                ForEach(ActivityLevel.allCases) { level in
                    Text(level.title).tag(level)
                }
            }

            Button {
                weightText = Format.amount(profile.weightKg)
                isEditingWeight = true
            } label: {
                HStack {
                    Text("Waga")
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(Format.kilograms(profile.weightKg))
                        .foregroundStyle(.secondary)
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if weights.count > 1,
               let first = weights.last,
               let latest = weights.first {
                let change = latest.weightKg - first.weightKg
                LabeledContent("Zmiana od startu") {
                    Text("\(change > 0 ? "+" : "")\(Format.kilograms(change))")
                        .foregroundStyle(change > 0 ? Theme.over : Theme.calories)
                }
            }
        }
    }

    private var customFoodsSection: some View {
        Section("Własne produkty") {
            if customFoods.isEmpty {
                Text("Nie masz jeszcze własnych produktów.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(customFoods) { food in
                    Button {
                        editingCustomFood = food
                    } label: {
                        FoodRowLabel(food: food.asFoodItem)
                            .foregroundStyle(.primary)
                    }
                }
                .onDelete(perform: deleteCustomFoods)
            }

            Button {
                isCreatingCustomFood = true
            } label: {
                Label("Dodaj produkt", systemImage: "plus")
            }
        }
    }

    private var dataSection: some View {
        Section {
            Button(role: .destructive) {
                showResetConfirmation = true
            } label: {
                Label("Wyczyść historię posiłków", systemImage: "trash")
            }
        } footer: {
            Text("Wszystkie dane są przechowywane tylko na tym urządzeniu.")
        }
    }

    private func saveWeight() {
        defer { weightText = "" }
        let normalized = weightText.replacingOccurrences(of: ",", with: ".")
        guard let weight = Double(normalized), weight > 20, weight < 400 else { return }
        profile.weightKg = weight
        EntryStore.recordWeight(weight, in: context)
    }

    private func deleteCustomFoods(at offsets: IndexSet) {
        for index in offsets {
            context.delete(customFoods[index])
        }
        EntryStore.save(context)
    }

    private func resetLog() {
        do {
            try context.delete(model: FoodEntry.self)
            EntryStore.save(context)
        } catch {
            assertionFailure("Nie udało się wyczyścić historii: \(error)")
        }
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
