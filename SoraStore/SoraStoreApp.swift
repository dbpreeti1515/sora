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
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Item.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
//    @ObservedObject  private var router   = NavigationManager()
    @StateObject private var appRouter = AppRouter()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $appRouter.path) {
                      // The root view is determined by the appRouter's currentRoot state
                      appRouter.view(for: appRouter.currentRoot)
                          // This modifier defines how the `path` elements (AppRoute.self)
                          // are mapped to actual views when pushed.
                          .navigationDestination(for: AppRoute.self) { route in
                              appRouter.view(for: route)
                          }
                  }
                    .navigationBarBackButtonHidden(true)
                      .navigationBarHidden(true)
               
                  // Make the router available throughout your view hierarchy
                  .environmentObject(appRouter)

                  // Handle modal presentations (sheets, fullScreenCovers) for the entire app
                  .sheet(item: $appRouter.sheetRoute) { route in
                      appRouter.view(for: route)
                  }
                  .fullScreenCover(item: $appRouter.fullScreenCoverRoute) { route in
                      appRouter.view(for: route)
                  }
                  // Add other global modifiers like .onOpenURL for deep linking here
              
//            NavigationStack(path: $router.navPath){
//                SplashView()
//                    .navigationDestination(for: NavigationManager.AppRoute.self){
//                        destination in
//                        switch destination {
//                        case .onboarding:
//                            OnboardingView()
//                        case .changeAccount:
//                            ChangeAccount()
//                        case .login:
//                            LoginScreen()
//                        case .signup:
//                            CreateAccountView()
//                        case .bottomView:
//                            BottomSheetView()
//                        }
//                    }
//                    .environmentObject(router)  // 3. Inject AppState into environment
//                    .environmentObject(localizationManager) // 👈 Inject here
//                    .environment(\.locale, Locale(identifier: localizationManager.currentLanguage))
//                    .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
//            }
            
            
//            RootView()                    // 2. Use RootView, not SplashView directly
//                .environmentObject(appState)  // 3. Inject AppState into environment
//                .environmentObject(localizationManager) // 👈 Inject here
//                .environment(\.locale, Locale(identifier: localizationManager.currentLanguage))
//                .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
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
