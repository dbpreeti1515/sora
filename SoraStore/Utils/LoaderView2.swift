// LoaderView.swift

import SwiftUI

final class LoaderManager2: ObservableObject {
    static let shared = LoaderManager2()

    @Published var isLoading: Bool = false
    @Published var message: String = "loader"
    @Published var overlayOpacity: Double = 1.0
    @Published var animateScale: Bool = false

    private init() {}

    func show(message: String = "loader") {
        DispatchQueue.main.async {
            self.message = message
            self.isLoading = true
           
            // Animate opacity and scale
            withAnimation(.easeInOut(duration: 0.3)) {
                self.overlayOpacity = 0.75
                self.animateScale = true
            }
        }
    }

    func hide() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { // Increased initial delay
            withAnimation(.easeInOut(duration: 0.1)) { // Adjusted fade-out duration
                self.overlayOpacity = 0.0 // Start the fade-out animation
                self.animateScale = true// Start the fade-out animation
                self.isLoading = false
            }
        }
        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) { // Matches fade-out duration
//            withAnimation {
//                self.overlayOpacity = 0.0
//                self.isLoading = false
//            }
//        }

    }
}

struct GlobalLoaderView2: View {
    @ObservedObject var loader = LoaderManager2.shared

    var body: some View {
        Group {
            if loader.isLoading {
                ZStack {
                    Color.white
                       // .background(ignoresSafeAreaEdges: .top)
                       // .padding(.top, w * 0.13)
                       

                    VStack {
                        LottieView1(localizationManager.currentLanguage == "ar" ? "loaderArabic" : "loading_animation")
                            .frame(width: 220, height: 220)
                    }
                }
                .transition(.opacity)
                .ignoresSafeArea(edges: .all)
                .opacity(loader.overlayOpacity)
                .zIndex(1000)
                .animation(.easeInOut(duration: 0.4), value: loader.isLoading)
            }
               
        }
        
    }
    
}


