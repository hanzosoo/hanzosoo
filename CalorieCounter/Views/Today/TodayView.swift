import SwiftData
import SwiftUI

/// The day screen. Owns the selected date and the sheets; the entries
/// themselves are queried by `DayContentView`, which is re-created whenever the
/// date changes so its `@Query` predicate stays in sync.
struct TodayView: View {
    @Bindable var profile: UserProfile

    @State private var selectedDate = Date()
    @State private var addingToMeal: MealType?
    @State private var editingEntry: FoodEntry?

    private let calendar = Calendar.current

    private var isToday: Bool {
        calendar.isDateInToday(selectedDate)
    }

    var body: some View {
        NavigationStack {
            DayContentView(
                date: selectedDate,
                target: profile.dailyTarget,
                onAdd: { addingToMeal = $0 },
                onSelectEntry: { editingEntry = $0 }
            )
            .background(Color(.systemGroupedBackground))
            .navigationTitle(Format.relativeDay(selectedDate))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        shiftDay(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .accessibilityLabel("Poprzedni dzień")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        shiftDay(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(isToday)
                    .accessibilityLabel("Następny dzień")
                }
            }
            .overlay(alignment: .bottomTrailing) {
                Button {
                    addingToMeal = MealType.suggested(for: Date())
                } label: {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 58, height: 58)
                        .background(Theme.calories.gradient, in: Circle())
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
                .accessibilityLabel("Dodaj posiłek")
            }
            .sheet(item: $addingToMeal) { meal in
                AddFoodView(meal: meal, date: selectedDate)
            }
            .sheet(item: $editingEntry) { entry in
                EntryDetailView(entry: entry)
            }
        }
    }

    private func shiftDay(by days: Int) {
        guard let next = calendar.date(byAdding: .day, value: days, to: selectedDate) else { return }
        // Never navigate into the future.
        guard next <= Date() || calendar.isDateInToday(next) else { return }
        withAnimation { selectedDate = next }
    }
}

/// Reads one day's entries and lays out the dashboard.
private struct DayContentView: View {
    @Environment(\.modelContext) private var context
    @Query private var entries: [FoodEntry]

    let date: Date
    let target: Nutrients
    let onAdd: (MealType) -> Void
    let onSelectEntry: (FoodEntry) -> Void

    init(
        date: Date,
        target: Nutrients,
        onAdd: @escaping (MealType) -> Void,
        onSelectEntry: @escaping (FoodEntry) -> Void
    ) {
        self.date = date
        self.target = target
        self.onAdd = onAdd
        self.onSelectEntry = onSelectEntry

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
                    CalorieRingView(summary: summary)
                    MacroSummaryView(consumed: summary.consumed, target: target)
                }
                .card()

                ForEach(DayAggregator.byMeal(entries), id: \.meal) { meal, mealEntries in
                    MealSectionView(
                        meal: meal,
                        entries: mealEntries,
                        onAdd: { onAdd(meal) },
                        onSelect: onSelectEntry,
                        onDelete: delete
                    )
                }
            }
            .padding(.horizontal)
            // Leaves room for the floating add button.
            .padding(.bottom, 96)
        }
    }

    private func delete(_ entry: FoodEntry) {
        withAnimation {
            context.delete(entry)
            try? context.save()
        }
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
