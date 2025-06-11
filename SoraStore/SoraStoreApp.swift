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
    @StateObject private var appState = AppState()  // 1. Add AppState instance
    @StateObject var localizationManager = LocalizationManager.shared
    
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
            RootView()                    // 2. Use RootView, not SplashView directly
                .environmentObject(appState)  // 3. Inject AppState into environment
                .environmentObject(localizationManager) // 👈 Inject here
                .environment(\.managedObjectContext, CoreDataManager.shared.context)
                .environment(\.locale, Locale(identifier: localizationManager.currentLanguage))
                .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
        }
        .modelContainer(sharedModelContainer)
    }
}

//import SwiftUI
//import SwiftData
//
//@main
//struct SoraStoreApp: App {
//    var sharedModelContainer: ModelContainer = {
//        let schema = Schema([
//            Item.self,
//        ])
//        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
//
//        do {
//            return try ModelContainer(for: schema, configurations: [modelConfiguration])
//        } catch {
//            fatalError("Could not create ModelContainer: \(error)")
//        }
//    }()
//
//    var body: some Scene {
//        WindowGroup {
//            
//            SplashView()
////            ContentView()
//            
//        }
//        .modelContainer(sharedModelContainer)
//    }
//}
