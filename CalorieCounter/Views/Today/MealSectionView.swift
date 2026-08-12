import SwiftUI

/// One meal on the day screen: header with its calorie total, the entries, and
/// a button to add something to that meal.
struct MealSectionView: View {
    let meal: MealType
    let entries: [FoodEntry]
    /// Past days are read-back only, so the add affordances can be hidden.
    var allowsAdding = true
    let onAdd: () -> Void
    let onSelect: (FoodEntry) -> Void
    let onDelete: (FoodEntry) -> Void

    private var total: Nutrients {
        entries.map(\.nutrients).total
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            if entries.isEmpty && allowsAdding {
                Button(action: onAdd) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text("Dodaj produkt")
                        Spacer()
                    }
                    .font(.subheadline)
                    .foregroundStyle(Theme.calories)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                ForEach(entries) { entry in
                    Divider()
                    entryRow(entry)
                }
            }
        }
        .card()
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: meal.symbolName)
                .foregroundStyle(Theme.calories)
                .frame(width: 24)

            Text(meal.title)
                .font(.headline)

            Spacer()

            Text("\(Format.calories(total.calories)) kcal")
                .font(.subheadline.weight(.medium).monospacedDigit())
                .foregroundStyle(.secondary)

            if allowsAdding {
                Button(action: onAdd) {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.semibold))
                        .frame(width: 28, height: 28)
                        .background(Theme.calories.opacity(0.15), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dodaj do: \(meal.title)")
            }
        }
        .padding(.bottom, entries.isEmpty ? 0 : 4)
    }

    private func entryRow(_ entry: FoodEntry) -> some View {
        Button {
            onSelect(entry)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(entry.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text("\(entry.amountLabel) · B \(Format.macro(entry.nutrients.protein)) · W \(Format.macro(entry.nutrients.carbs)) · T \(Format.macro(entry.nutrients.fat))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Text(Format.calories(entry.nutrients.calories))
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.primary)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Cards live in a ScrollView, not a List, so deletion is offered through
        // the context menu and the detail sheet rather than a swipe action.
        .contextMenu {
            Button(role: .destructive) {
                onDelete(entry)
            } label: {
                Label("Usuń", systemImage: "trash")
            }
        }
    }
}
