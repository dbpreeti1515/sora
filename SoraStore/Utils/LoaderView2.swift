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
                self.overlayOpacity = 0.5
                self.animateScale = true
            }
        }
    }

    func hide() {
  
            withAnimation(.easeInOut(duration: 0.3)) { // Adjusted fade-out duration
                self.overlayOpacity = 0.0
                self.animateScale = true// Start the fade-out animation
                self.isLoading = false
            }

    }
}

struct GlobalLoaderView2: View {
    @ObservedObject var loader = LoaderManager2.shared

    var body: some View {
        Group {
            if loader.isLoading {
                ZStack {
                    Color.white
                        .background(ignoresSafeAreaEdges: .top)
                        .padding(.top, w * 0.13)
                        .opacity(loader.overlayOpacity)

                    VStack {
                        LottieView1("loading_animation")
                            .frame(width: 220, height: 220)
                    }
                }
                .transition(.opacity)
                .zIndex(1000)
                .animation(.easeInOut(duration: 0.4), value: loader.isLoading)
            }
               
        }
        
    }
    
}


