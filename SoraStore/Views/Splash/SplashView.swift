import SwiftUI

struct SplashView: View {
    @State private var isActive = false

    var body: some View {
        if isActive {
            OnboardingView() // or MainTabView() later
        } else {
            GeometryReader { geometry in
                ZStack {
                    // Background image
                    Image("Splash") // Use the name of the image set in your asset catalog
                        .resizable()
                        .scaledToFill() // Fill the screen with the image
                        .frame(width: geometry.size.width, height: geometry.size.height) // Full screen
                        .clipped()
                        .background(Color.white)// Clip any overflowing content
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            self.isActive = true
                        }
                    }
                }
            }
        }
    }
}
