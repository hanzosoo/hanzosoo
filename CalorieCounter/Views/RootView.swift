import SwiftData
import SwiftUI

/// Owns the tab bar and guarantees exactly one `UserProfile` exists before any
/// screen tries to read targets from it.
struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    @State private var selectedTab: Tab = .today

    private enum Tab: Hashable {
        case today, history, profile
    }

    var body: some View {
        Group {
            if let profile = profiles.first {
                if profile.hasCompletedSetup {
                    tabs(for: profile)
                } else {
                    OnboardingView(profile: profile)
                        .transition(.opacity)
                }
            } else {
                ProgressView()
            }
        }
        .animation(.easeInOut, value: profiles.first?.hasCompletedSetup)
        .task { ensureProfileExists() }
    }

    private func tabs(for profile: UserProfile) -> some View {
        TabView(selection: $selectedTab) {
            TodayView(profile: profile)
                .tabItem { Label("Dziś", systemImage: "flame.fill") }
                .tag(Tab.today)

            HistoryView(profile: profile)
                .tabItem { Label("Historia", systemImage: "chart.bar.fill") }
                .tag(Tab.history)

            ProfileView(profile: profile)
                .tabItem { Label("Profil", systemImage: "person.fill") }
                .tag(Tab.profile)
        }
    }

    private func ensureProfileExists() {
        guard profiles.isEmpty else { return }
        context.insert(UserProfile())
        try? context.save()
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
