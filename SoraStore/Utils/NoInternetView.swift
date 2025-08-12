import SwiftUI
struct NoInternetView: View {
    var retryAction: (() -> Void)?

    @State private var animatePulse = false
    @State private var animateRotate = false
    @State private var animateWaves = false
    @State private var animateText = false
    @State private var animateButton = false
    @State private var animateBackground = false

    var body: some View {
        ZStack {
            // Background fade
            Color(.systemBackground)
                .opacity(animateBackground ? 1 : 0)
                .animation(.easeIn(duration: 0.5), value: animateBackground)

            // Background waves
            Circle()
                .stroke(Color.gray.opacity(0.25), lineWidth: 2)
                .frame(width: 200, height: 200)
                .scaleEffect(animateWaves ? 1.5 : 1)
                .opacity(animateWaves ? 0 : 1)
                .animation(.easeOut(duration: 1.5).repeatForever(autoreverses: false), value: animateWaves)

            Circle()
                .stroke(Color.gray.opacity(0.15), lineWidth: 2)
                .frame(width: 260, height: 260)
                .scaleEffect(animateWaves ? 1.8 : 1.2)
                .opacity(animateWaves ? 0 : 1)
                .animation(.easeOut(duration: 2).repeatForever(autoreverses: false).delay(0.7), value: animateWaves)

            VStack(spacing: 20) {
                // Pulsing + rotating Wi-Fi icon
                Image(systemName: "wifi.exclamationmark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.gray)
                    .scaleEffect(animatePulse ? 1.1 : 1.0)
                    .rotationEffect(.degrees(animateRotate ? 360 : 0))
                    .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: animatePulse)
                    .animation(.linear(duration: 8).repeatForever(autoreverses: false), value: animateRotate)

                // Sliding in title
                Text("No Internet Connection")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .offset(y: animateText ? 0 : 20)
                    .opacity(animateText ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4), value: animateText)

                // Sliding in subtitle
                Text("Please check your connection and try again.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 40)
                    .offset(y: animateText ? 0 : 20)
                    .opacity(animateText ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: animateText)

                // Bouncing retry button
                Button(action: { retryAction?() }) {
                    Text("Retry")
                        .font(.headline)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .shadow(radius: 4)
                        .scaleEffect(animateButton ? 1.05 : 1)
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: animateButton)
                }
                .padding(.top, 10)
                .opacity(animateText ? 1 : 0)
            }
        }
        .onAppear {
            animateBackground = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { animateWaves = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { animatePulse = true; animateRotate = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { animateText = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { animateButton = true }
        }
    }
}
