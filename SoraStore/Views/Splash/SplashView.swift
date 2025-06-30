import SwiftUI
struct SplashView: View {
    
    
    @EnvironmentObject var router: AppRouter
    
    @State private var isLoggedIn = SessionManager.shared.isLoggedIn
    
    var body: some View {
        ZStack {
            Image("Splash")
                .resizable()
                .scaledToFill()
                .clipped()
                .background(Color.white)
            
        }
        
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                
                if SessionManager.shared.isLoggedIn {
                    router.setRoot(.mainApp)
                } else if SessionManager.shared.isGuest {
                    router.setRoot(.mainApp)
                } else {
                    if SessionManager.shared.isfirstTimeInstall {
                        router.setRoot(.changeAccount)
                    } else {
                        router.setRoot(.onboarding)
                       
                    }
                   
                }
                withAnimation {
                    
                }
            }
        }
        
    
        .ignoresSafeArea()

    }

}


//
//init() {
//        updateRouteBasedOnSession()
//    }
//
//func updateRouteBasedOnSession() {
//  
// }



//struct SplashView: View {
//    @State private var isActive = false
//    @EnvironmentObject var appState: AppState
//
//    var body: some View {
//        if isActive {
//            OnboardingView() // or MainTabView() later
//        } else {
//            GeometryReader { geometry in
//                ZStack {
//                    // Background image
//                    Image("Splash") // Use the name of the image set in your asset catalog
//                        .resizable()
//                        .scaledToFill() // Fill the screen with the image
//                        .frame(width: geometry.size.width, height: geometry.size.height) // Full screen
//                        .clipped()
//                        .background(Color.white)// Clip any overflowing content
//                }
//                .onAppear {
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
//                        withAnimation {
//                            self.isActive = true
//                        }
//                    }
//                }
//            }
//        }
//    }
//}
