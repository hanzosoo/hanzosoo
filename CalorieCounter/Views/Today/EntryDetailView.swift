import SwiftData
import SwiftUI

/// Edit a logged entry: amount, meal and time — or delete it.
struct EntryDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Bindable var entry: FoodEntry

    @State private var amountText: String = ""
    @State private var showDeleteConfirmation = false

    private var amount: Double {
        Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    private var preview: Nutrients {
        entry.per100 * (amount / 100)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 10) {
                        Text(Format.calories(preview.calories))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                            .foregroundStyle(Theme.calories)

                        HStack(spacing: 0) {
                            ForEach(Macro.allCases) { macro in
                                VStack(spacing: 2) {
                                    Text(macro.title)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(Format.macro(macro.value(in: preview)))
                                        .font(.subheadline.weight(.semibold).monospacedDigit())
                                        .foregroundStyle(macro.color)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .animation(.snappy, value: preview)
                }

                Section("Ilość") {
                    HStack {
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                        Text(entry.unit.abbreviation)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Szczegóły") {
                    Picker("Posiłek", selection: $entry.meal) {
                        ForEach(MealType.allCases) { meal in
                            Text(meal.title).tag(meal)
                        }
                    }

                    DatePicker(
                        "Godzina",
                        selection: Binding(
                            get: { entry.loggedAt },
                            set: { entry.reschedule(to: $0) }
                        ),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Usuń wpis", systemImage: "trash")
                    }
                }
            }
            .navigationTitle(entry.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zamknij") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz", action: save)
                        .disabled(amount <= 0)
                }
            }
            .onAppear {
                if amountText.isEmpty {
                    amountText = Format.amount(entry.amount)
                }
            }
            .confirmationDialog(
                "Usunąć ten wpis?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Usuń", role: .destructive) {
                    EntryStore.delete(entry, from: context)
                    dismiss()
                }
                Button("Anuluj", role: .cancel) {}
            }
        }
    }

    private func save() {
        entry.amount = amount
        EntryStore.save(context)
        dismiss()
    }
}
