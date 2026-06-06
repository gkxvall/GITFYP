//
//  ContentView.swift
//  GITFYP
//

import SwiftData
import SwiftUI

struct ContentView: View {
    @Query(sort: \UserPreferences.createdAt) private var preferences: [UserPreferences]

    var body: some View {
        Group {
            if let preferences = preferences.first, preferences.onboardingCompleted {
                MainTabView(preferences: preferences)
            } else {
                OnboardingView()
            }
        }
        .background(Color.gitBackground.ignoresSafeArea())
    }
}

struct MainTabView: View {
    let preferences: UserPreferences
    @State private var selectedTab: AppTab = .feed
    @StateObject private var feedRefreshSignal = FeedRefreshSignal()

    private enum AppTab: Hashable {
        case feed
        case saved
        case profile
    }

    var body: some View {
        TabView(selection: tabSelection) {
            FeedView(preferences: preferences, refreshSignal: feedRefreshSignal)
                .tabItem {
                    Label("Feed", systemImage: "house.fill")
                }
                .tag(AppTab.feed)

            SavedReposView()
                .tabItem {
                    Label("Saved", systemImage: "bookmark.fill")
                }
                .tag(AppTab.saved)

            PreferencesView(preferences: preferences)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
                .tag(AppTab.profile)
        }
        .tint(.gitAccent)
    }

    private var tabSelection: Binding<AppTab> {
        Binding {
            selectedTab
        } set: { newValue in
            if selectedTab == .feed, newValue == .feed {
                feedRefreshSignal.send()
            }
            selectedTab = newValue
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .modelContainer(SampleData.previewContainer)
    }
}
