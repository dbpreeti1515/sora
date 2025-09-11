import SwiftUI

struct EmptyStateHomeView: View {
    @State private var imageScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0.0
    @State private var pulse = false
    @State private var float = false

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                // Pulsing background
                Circle()
                    .fill(AppColors.buttonBgLightColor)
                    .frame(width: 120, height: 120)
                    .scaleEffect(pulse ? 1.1 : 1.0)
                    .opacity(pulse ? 0.6 : 1.0)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)
                    .shadow(color: .gray.opacity(0.2), radius: 10, x: 0, y: 4)

                // Floating tray icon
                Image(systemName: "tray.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .foregroundColor(AppColors.primary)
                    .offset(y: float ? -5 : 5)
                    .scaleEffect(imageScale)
                    .animation(.interpolatingSpring(stiffness: 120, damping: 10), value: imageScale)
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: float)
            }

            // Animated Text
            VStack(spacing: 8) {
                Text("No Data Found")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .opacity(textOpacity)
                    .offset(y: textOpacity == 1 ? 0 : 10)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: textOpacity)

                Text("Pull to refresh or check back later.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .opacity(textOpacity)
                    .offset(y: textOpacity == 1 ? 0 : 10)
                    .animation(.easeOut(duration: 0.6).delay(0.5), value: textOpacity)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .onAppear {
            withAnimation {
                imageScale = 1.0
            }
            textOpacity = 1.0
            pulse = true
            float = true
        }
    }
}

#Preview {
    EmptyStateHomeView()
}
