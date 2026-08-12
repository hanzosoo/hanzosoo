import SwiftUI

/// Big progress ring: consumed vs. target calories, with the remaining amount
/// in the middle. Goes red once the target is passed.
struct CalorieRingView: View {
    let summary: DaySummary
    var lineWidth: CGFloat = 18

    private var isOver: Bool { summary.isOverTarget }

    private var ringColor: Color {
        isOver ? Theme.over : Theme.calories
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.15), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(summary.calorieProgress, 0.001))
                .stroke(
                    ringColor.gradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.snappy, value: summary.calorieProgress)

            VStack(spacing: 2) {
                Text(Format.calories(abs(summary.remainingCalories)))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(isOver ? Theme.over : .primary)

                Text(isOver ? "kcal ponad cel" : "kcal do celu")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("\(Format.calories(summary.consumed.calories)) / \(Format.calories(summary.target.calories))")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
        .frame(width: 190, height: 190)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Kalorie")
        .accessibilityValue(
            "\(Format.calories(summary.consumed.calories)) z \(Format.calories(summary.target.calories)) kilokalorii"
        )
    }
}

/// Horizontal macro bar with the consumed/target numbers underneath.
struct MacroProgressBar: View {
    let macro: Macro
    let consumed: Double
    let target: Double

    private var progress: Double {
        NutritionCalculator.progress(consumed: consumed, target: target)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(macro.title)
                    .font(.caption.weight(.medium))
                Spacer()
                Text("\(Format.macro(consumed)) / \(Format.macro(target))")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(macro.color.opacity(0.18))
                    Capsule()
                        .fill(macro.color)
                        .frame(width: geometry.size.width * progress)
                        .animation(.snappy, value: progress)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
    }
}

/// The three macro bars stacked together.
struct MacroSummaryView: View {
    let consumed: Nutrients
    let target: Nutrients

    var body: some View {
        VStack(spacing: 14) {
            ForEach(Macro.allCases) { macro in
                MacroProgressBar(
                    macro: macro,
                    consumed: macro.value(in: consumed),
                    target: macro.value(in: target)
                )
            }
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        CalorieRingView(
            summary: DaySummary(
                date: Date(),
                consumed: Nutrients(calories: 1420, protein: 96, carbs: 150, fat: 48),
                target: Nutrients(calories: 2100, protein: 160, carbs: 210, fat: 65),
                entryCount: 6
            )
        )
        MacroSummaryView(
            consumed: Nutrients(calories: 1420, protein: 96, carbs: 150, fat: 48),
            target: Nutrients(calories: 2100, protein: 160, carbs: 210, fat: 65)
        )
        .card()
        .padding()
    }
}
