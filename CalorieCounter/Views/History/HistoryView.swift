import Charts
import SwiftData
import SwiftUI

/// Trends over the last week/month plus a list of logged days.
struct HistoryView: View {
    @Bindable var profile: UserProfile

    @Query(sort: \FoodEntry.loggedAt, order: .reverse) private var entries: [FoodEntry]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var period: Period = .week

    enum Period: String, CaseIterable, Identifiable {
        case week, month

        var id: String { rawValue }

        var days: Int {
            switch self {
            case .week: 7
            case .month: 30
            }
        }

        var title: String {
            switch self {
            case .week: "7 dni"
            case .month: "30 dni"
            }
        }
    }

    private var target: Nutrients { profile.dailyTarget }

    private var summaries: [DaySummary] {
        DayAggregator.trailingDays(period.days, entries: entries, target: target)
    }

    private var loggedDays: [DaySummary] {
        DayAggregator.summaries(entries: entries, target: target)
    }

    private var averageCalories: Double {
        DayAggregator.averageCalories(summaries)
    }

    private var streak: Int {
        DayAggregator.streak(entries: entries)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Zakres", selection: $period) {
                        ForEach(Period.allCases) { period in
                            Text(period.title).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)

                    if entries.isEmpty {
                        ContentUnavailableView(
                            "Brak historii",
                            systemImage: "chart.bar",
                            description: Text("Dodaj pierwszy posiłek, żeby zobaczyć statystyki.")
                        )
                        .padding(.top, 60)
                    } else {
                        statsRow
                        caloriesChart
                        macroChart
                        if weights.count > 1 {
                            weightChart
                        }
                        daysList
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Historia")
        }
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatTile(
                title: "Średnio",
                value: Format.calories(averageCalories),
                unit: "kcal/dzień",
                symbol: "chart.line.uptrend.xyaxis"
            )
            StatTile(
                title: "Cel",
                value: Format.calories(target.calories),
                unit: "kcal/dzień",
                symbol: "target"
            )
            StatTile(
                title: "Seria",
                value: "\(streak)",
                unit: streak == 1 ? "dzień" : "dni",
                symbol: "flame.fill"
            )
        }
    }

    private var caloriesChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Kalorie")
                .font(.headline)

            Chart {
                ForEach(summaries) { summary in
                    BarMark(
                        x: .value("Dzień", summary.date, unit: .day),
                        y: .value("Kalorie", summary.consumed.calories)
                    )
                    .foregroundStyle(summary.isOverTarget ? Theme.over : Theme.calories)
                    .cornerRadius(4)
                }

                RuleMark(y: .value("Cel", target.calories))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .foregroundStyle(.secondary)
                    .annotation(position: .top, alignment: .leading) {
                        Text("cel \(Format.calories(target.calories))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: period == .week ? 1 : 7)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(period == .week ? Format.weekdayInitial(date) : date.formatted(.dateTime.day().month(.narrow)))
                        }
                    }
                }
            }
            .frame(height: 200)
        }
        .card()
    }

    private var macroChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Makroskładniki")
                .font(.headline)

            Chart {
                ForEach(summaries) { summary in
                    ForEach(Macro.allCases) { macro in
                        BarMark(
                            x: .value("Dzień", summary.date, unit: .day),
                            y: .value("Gramy", macro.value(in: summary.consumed))
                        )
                        .foregroundStyle(by: .value("Makro", macro.title))
                    }
                }
            }
            .chartForegroundStyleScale([
                Macro.protein.title: Macro.protein.color,
                Macro.carbs.title: Macro.carbs.color,
                Macro.fat.title: Macro.fat.color
            ])
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: period == .week ? 1 : 7)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(period == .week ? Format.weekdayInitial(date) : date.formatted(.dateTime.day().month(.narrow)))
                        }
                    }
                }
            }
            .frame(height: 180)
        }
        .card()
    }

    private var weightChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Waga")
                    .font(.headline)
                Spacer()
                if let latest = weights.first {
                    Text(Format.kilograms(latest.weightKg))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }

            Chart(weights.reversed()) { entry in
                LineMark(
                    x: .value("Data", entry.date, unit: .day),
                    y: .value("Waga", entry.weightKg)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(Theme.protein)

                PointMark(
                    x: .value("Data", entry.date, unit: .day),
                    y: .value("Waga", entry.weightKg)
                )
                .foregroundStyle(Theme.protein)
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .frame(height: 160)
        }
        .card()
    }

    private var daysList: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Dni")
                .font(.headline)
                .padding(.bottom, 8)

            ForEach(Array(loggedDays.prefix(30).enumerated()), id: \.element.id) { index, summary in
                if index > 0 { Divider() }
                NavigationLink {
                    DayDetailView(date: summary.date, target: target)
                } label: {
                    DayRow(summary: summary)
                }
                .buttonStyle(.plain)
            }
        }
        .card()
    }
}

/// Compact number tile used in the stats row.
struct StatTile: View {
    let title: String
    let value: String
    let unit: String
    let symbol: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.caption)
                .foregroundStyle(Theme.calories)
            Text(value)
                .font(.title3.bold().monospacedDigit())
            Text(title)
                .font(.caption.weight(.medium))
            Text(unit)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

/// One row in the "days" list: date, totals and a slim progress bar.
struct DayRow: View {
    let summary: DaySummary

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Format.relativeDay(summary.date))
                    .font(.subheadline.weight(.medium))

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.secondary.opacity(0.15))
                        Capsule()
                            .fill(summary.isOverTarget ? Theme.over : Theme.calories)
                            .frame(width: geometry.size.width * summary.calorieProgress)
                    }
                }
                .frame(height: 6)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Format.calories(summary.consumed.calories)) kcal")
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                Text(summary.isOverTarget
                     ? "+\(Format.calories(-summary.remainingCalories))"
                     : "-\(Format.calories(summary.remainingCalories))")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(summary.isOverTarget ? Theme.over : .secondary)
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
