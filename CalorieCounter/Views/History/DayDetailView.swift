import SwiftData
import SwiftUI

/// Read-back of a single past day: totals, macros and every entry by meal.
struct DayDetailView: View {
    @Environment(\.modelContext) private var context
    @Query private var entries: [FoodEntry]

    let date: Date
    let target: Nutrients

    @State private var editingEntry: FoodEntry?

    init(date: Date, target: Nutrients) {
        self.date = date
        self.target = target

        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        _entries = Query(
            filter: #Predicate<FoodEntry> { $0.loggedAt >= start && $0.loggedAt < end },
            sort: [SortDescriptor(\FoodEntry.loggedAt)]
        )
    }

    private var summary: DaySummary {
        DaySummary(
            date: date,
            consumed: entries.map(\.nutrients).total,
            target: target,
            entryCount: entries.count
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 20) {
                    CalorieRingView(summary: summary, lineWidth: 14)
                    MacroSummaryView(consumed: summary.consumed, target: target)
                }
                .card()

                ForEach(DayAggregator.byMeal(entries), id: \.meal) { meal, mealEntries in
                    if !mealEntries.isEmpty {
                        MealSectionView(
                            meal: meal,
                            entries: mealEntries,
                            allowsAdding: false,
                            onAdd: {},
                            onSelect: { editingEntry = $0 },
                            onDelete: { entry in
                                withAnimation { EntryStore.delete(entry, from: context) }
                            }
                        )
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(Format.relativeDay(date))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editingEntry) { entry in
            EntryDetailView(entry: entry)
        }
    }
}
