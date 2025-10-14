import SwiftUI
import Lottie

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


struct SplashView: View {
    @State private var isSplashFinished = false // Track if splash screen is finished
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        
        Group {
            if self.isSplashFinished  {
                OnboardingView()
                    .preferredColorScheme(.light)
            } else {
                // Show Splash screen
                GeometryReader { geometry in
                    VStack {
                        Spacer()
                        LottieView("splaceJ") // Replace with your Lottie animation file name
                            .frame(width: geometry.size.width, height: geometry.size.height)
                        Spacer()
                    }
                }
                .background(Color.white) // Background color of the splash screen
                .edgesIgnoringSafeArea(.all)
                
                .onAppear {
                    
                    // Ensure the action runs only if it hasn't before
                                   if !isSplashFinished {
                                      
                                       DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                                           // Change to main view after 3.5 seconds
                                         //  withAnimation {
                                               SessionManager.shared.tabBarViewColor = "#8A4C3D"
                                             //  router.navigate(to: .onboarding)
                                           self.isSplashFinished = true
                                          // }
                                       }
                                   }
            }
        }
     
           
        }
        
    }
}



#Preview {
    SplashView()
}






//struct GifImageView: UIViewRepresentable {
//    private let name: String
//    
//    init(_ name: String) {
//        self.name = name
//    }
//    
//    func makeUIView(context: Context) -> UIImageView {
//        let imageView = UIImageView()
//   
//        do {
//            let gif = try UIImage(gifName: name)
//            
//            imageView.setGifImage(gif)
//        } catch {
//            print("Error loading GIF: \(error)")
//        }
//        return imageView
//    }
//    
//    func updateUIView(_ uiView: UIImageView, context: Context) {}
//}
