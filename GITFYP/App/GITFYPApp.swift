//
//  GITFYPApp.swift
//  GITFYP
//

import SwiftData
import SwiftUI

@main
struct GITFYPApp: App {
    private let modelContainer: ModelContainer

    init() {
        let schema = Schema([
            UserPreferences.self,
            SavedRepository.self,
            RepoInteraction.self
        ])

        do {
            modelContainer = try ModelContainer(
                for: schema,
                configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            )
        } catch {
            fatalError("Unable to create SwiftData container: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(modelContainer)
    }
}
