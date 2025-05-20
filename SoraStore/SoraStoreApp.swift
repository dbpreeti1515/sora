//
//  SoraStoreApp.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 21/04/25.
//

import SwiftUI
import SwiftData

@main
struct SoraStoreApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            
            SplashView()
//            ContentView()
            
        }
        .modelContainer(sharedModelContainer)
    }
}
