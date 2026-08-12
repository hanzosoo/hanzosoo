import SwiftUI

/// Shared colours and small view helpers.
enum Theme {
    static let calories = Color.accentColor
    static let protein = Color(red: 0.36, green: 0.55, blue: 0.98)
    static let carbs = Color(red: 0.98, green: 0.68, blue: 0.24)
    static let fat = Color(red: 0.94, green: 0.42, blue: 0.44)
    static let over = Color(red: 0.90, green: 0.31, blue: 0.31)

    static let cardCornerRadius: CGFloat = 20
}

/// The three macros, so bars and legends can be built from one list.
enum Macro: String, CaseIterable, Identifiable {
    case protein
    case carbs
    case fat

    var id: String { rawValue }

    var title: String {
        switch self {
        case .protein: "Białko"
        case .carbs: "Węgle"
        case .fat: "Tłuszcz"
        }
    }

    var color: Color {
        switch self {
        case .protein: Theme.protein
        case .carbs: Theme.carbs
        case .fat: Theme.fat
        }
    }

    func value(in nutrients: Nutrients) -> Double {
        switch self {
        case .protein: nutrients.protein
        case .carbs: nutrients.carbs
        case .fat: nutrients.fat
        }
    }
}

/// Rounded container used by every card on the dashboard.
struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
    }
}

extension View {
    func card() -> some View {
        modifier(CardBackground())
    }
}
