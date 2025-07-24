import SwiftUI
import Lottie

struct SplashView: View {
    
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var localizationManager: LocalizationManager
    @State private var isLoggedIn = SessionManager.shared.isLoggedIn
    @State private var isSplashFinished = false
    
    var body: some View {
        Group {
            if self.isSplashFinished  {
                if SessionManager.shared.isLoggedIn {
                    BottomNavBar()
                      
                       
                } else if SessionManager.shared.isGuest {
                    BottomNavBar()
                } else {
                    if SessionManager.shared.isfirstTimeInstall {
                        ChangeAccount() .preferredColorScheme(.light)
                       
                    } else {
                        OnboardingView() .preferredColorScheme(.light)
                    }
                }
            } else {
                GeometryReader {  geometry in
                    VStack {
                        Spacer()
                        LottieView("splaceJ") // Replace with your Lottie animation file name
                            .frame(width: geometry.size.width, height: geometry.size.height)
                        Spacer()
                    }
                    
                }
               
                .background(Color.white) // Background color of the splash screen
                .edgesIgnoringSafeArea(.all)
                .environmentObject(localizationManager)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                              SessionManager.shared.tabBarViewColor = "#8A4C3D"
                            withAnimation {
                                self.isSplashFinished = true
                            }
                        if localizationManager.currentLanguage != "" {
                            if localizationManager.currentLanguage == "ar" {
                                localizationManager.changeLanguage(to: "ar")
                            } else {
                                localizationManager.changeLanguage(to: "en")
                            }
                        } else {
                            if Locale.current.language.languageCode?.identifier == "ar" {
                                localizationManager.changeLanguage(to: "ar")
                            } else {
                                localizationManager.changeLanguage(to: "en")
                            }
                        }
                        
                        setAppBadge(count: 0)
                       
                    }
                }
            }
        }
       
    }
    
    func setAppBadge(count: Int) {
        if #available(iOS 17.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(count) { error in
                if let error = error {
                    print("⚠️ Failed to set badge count: \(error.localizedDescription)")
                } else {
                    print("✅ Badge count set to \(count)")
                }
            }
        } else {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
    }

}





struct LottieView: UIViewRepresentable {
    let animationName: String
    
        init(_ animationName: String) {
            self.animationName = animationName
        }
    func makeUIView(context: Context) -> LottieAnimationView {
        let animationView = LottieAnimationView(name: animationName)
        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = .loop
        animationView.play()
        return animationView
    }
    
    func updateUIView(_ uiView: LottieAnimationView, context: Context) {
        
    }
}
