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

    var body: some View {
        TabView {
            FeedView(preferences: preferences)
                .tabItem {
                    Label("Feed", systemImage: "sparkles.rectangle.stack")
                }

            SavedReposView()
                .tabItem {
                    Label("Saved", systemImage: "bookmark.fill")
                }

            PreferencesView(preferences: preferences)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
        .tint(.gitAccent)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .modelContainer(SampleData.previewContainer)
    }
}
