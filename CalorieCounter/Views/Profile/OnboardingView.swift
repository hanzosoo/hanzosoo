import SwiftData
import SwiftUI

/// First-run setup: collects the handful of values the targets need.
struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    @Bindable var profile: UserProfile

    @State private var step = 0

    private let lastStep = 3

    var body: some View {
        VStack(spacing: 0) {
            header

            TabView(selection: $step) {
                basicsStep.tag(0)
                bodyStep.tag(1)
                activityStep.tag(2)
                summaryStep.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            footer
        }
        .background(Color(.systemGroupedBackground))
    }

    private var header: some View {
        VStack(spacing: 12) {
            Image(systemName: "flame.fill")
                .font(.system(size: 44))
                .foregroundStyle(Theme.calories)

            Text("Kalorie")
                .font(.largeTitle.bold())

            Text("Ustawmy Twój dzienny cel")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ProgressView(value: Double(step + 1), total: Double(lastStep + 1))
                .tint(Theme.calories)
                .padding(.horizontal, 40)
        }
        .padding(.top, 40)
        .padding(.bottom, 16)
    }

    private var basicsStep: some View {
        stepContainer(title: "Podstawy", subtitle: "Potrzebne do wyliczenia przemiany materii") {
            Picker("Płeć", selection: $profile.sex) {
                ForEach(BiologicalSex.allCases) { sex in
                    Text(sex.title).tag(sex)
                }
            }
            .pickerStyle(.segmented)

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
        }
    }

    private var bodyStep: some View {
        stepContainer(title: "Sylwetka", subtitle: "Wzrost i aktualna masa ciała") {
            LabeledStepper(
                title: "Wzrost",
                value: $profile.heightCm,
                range: 120...220,
                step: 1,
                format: { "\(Int($0)) cm" }
            )

            LabeledStepper(
                title: "Waga",
                value: $profile.weightKg,
                range: 35...250,
                step: 0.5,
                format: { Format.kilograms($0) }
            )
        }
    }

    private var activityStep: some View {
        stepContainer(title: "Aktywność i cel", subtitle: "Na tej podstawie dobieramy kalorie") {
            VStack(spacing: 8) {
                ForEach(ActivityLevel.allCases) { level in
                    SelectableRow(
                        title: level.title,
                        subtitle: level.subtitle,
                        isSelected: profile.activity == level
                    ) {
                        profile.activity = level
                    }
                }
            }

            Divider().padding(.vertical, 4)

            VStack(spacing: 8) {
                ForEach(WeightGoal.allCases) { goal in
                    SelectableRow(
                        title: goal.title,
                        subtitle: goal.subtitle,
                        isSelected: profile.goal == goal
                    ) {
                        profile.goal = goal
                    }
                }
            }
        }
    }

    private var summaryStep: some View {
        stepContainer(title: "Twój cel", subtitle: "Zawsze możesz to zmienić w profilu") {
            let target = profile.dailyTarget

            VStack(spacing: 4) {
                Text(Format.calories(target.calories))
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.calories)
                Text("kcal dziennie")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)

            HStack(spacing: 12) {
                ForEach(Macro.allCases) { macro in
                    VStack(spacing: 4) {
                        Text(macro.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(Format.macro(macro.value(in: target)))
                            .font(.headline)
                            .foregroundStyle(macro.color)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                LabeledContent("Przemiana podstawowa", value: "\(Format.calories(profile.basalMetabolicRate)) kcal")
                LabeledContent("Zapotrzebowanie", value: "\(Format.calories(profile.maintenanceCalories)) kcal")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.top, 8)
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            if step > 0 {
                Button("Wstecz") {
                    withAnimation { step -= 1 }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

            Button(step == lastStep ? "Zaczynamy" : "Dalej") {
                if step == lastStep {
                    finish()
                } else {
                    withAnimation { step += 1 }
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
        }
        .padding()
    }

    private func stepContainer<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.title3.bold())
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 16, content: content)
                    .card()
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
    }

    private func finish() {
        profile.manualCalorieGoal = profile.dailyTarget.calories
        profile.hasCompletedSetup = true
        context.insert(WeightEntry(weightKg: profile.weightKg))
        try? context.save()
    }
}

/// Row with a title, a value and -/+ buttons; used all over the settings.
struct LabeledStepper: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let format: (Double) -> String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(format(value))
                    .font(.title3.bold().monospacedDigit())
            }

            Spacer()

            Stepper(title, value: $value, in: range, step: step)
                .labelsHidden()
        }
    }
}

/// Tappable option row with a checkmark.
struct SelectableRow: View {
    let title: String
    var subtitle: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(.primary)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Theme.calories : Color.secondary.opacity(0.4))
                    .font(.title3)
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView(profile: UserProfile())
        .modelContainer(PreviewData.container)
}
