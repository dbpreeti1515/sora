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
    @StateObject var localizationManager = LocalizationManager.shared
    @StateObject private var appRouter = AppRouter()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Item.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ZStack {
                NavigationStack(path: $appRouter.path) {
                    appRouter.view(for: appRouter.currentRoot)
                        .navigationDestination(for: AppRoute.self) { route in
                            appRouter.view(for: route)
                        }
                        .sheet(item: $appRouter.sheetRoute) { route in
                            appRouter.view(for: route)
                        }
                        .fullScreenCover(item: $appRouter.fullScreenCoverRoute) { route in
                            appRouter.view(for: route)
                        }
                }
                .environmentObject(appRouter)
                .environmentObject(localizationManager)
                .environment(\.managedObjectContext, CoreDataManager.shared.context)
                .environment(\.locale, Locale(identifier: localizationManager.currentLanguage))
                .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)

                /// 🔥 This now overlays over the entire ZStack — not just NavigationStack
                ///
                
                
                AppSnackBarView()
                
                GlobalLoaderView()
            }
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
