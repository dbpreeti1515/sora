import SwiftUI

final class LoaderManager: ObservableObject {
    static let shared = LoaderManager()

    @Published var isLoading: Bool = false
    @Published var message: String = "loader"
    @Published var overlayOpacity: Double = 0.0
    @Published var scaleEffect: CGFloat = 0.8

    private init() {}

    func show(message: String = "loader") {
        DispatchQueue.main.async {
            self.message = message
            self.isLoading = true
           // withAnimation(.easeInOut(duration: 0.4)) { // Smooth fade-in
                self.overlayOpacity = 0.8
                self.scaleEffect = 1.0
           // }
        }
    }

    func hide() {
        DispatchQueue.main.async {
            //  DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // withAnimation(.easeInOut(duration: 0.4)) { // Smooth fade-out
            self.overlayOpacity = 0.0
            self.scaleEffect = 0.9
            self.isLoading = false
            // }
            //  }
        }
    }
}

struct GlobalLoaderView: View {
    @ObservedObject var loader = LoaderManager.shared

    var body: some View {
        Group {
            if loader.isLoading {
                ZStack {
                    Color.white
                        .ignoresSafeArea()
                        .opacity(loader.overlayOpacity)

                    VStack {
                        LottieView1(localizationManager.currentLanguage == "ar" ? "loaderArabic" : "loading_animation")
                          //  .offset(x:30)
                            .frame(width: 220, height: 220)
                            .scaleEffect(loader.scaleEffect)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .zIndex(1)
            }
        }
        .animation(.easeInOut, value: loader.overlayOpacity)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: loader.scaleEffect)
    }
}
