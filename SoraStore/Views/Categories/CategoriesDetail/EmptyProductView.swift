import SwiftUI

struct EmptyProductView: View {
    @Binding var colors: Color
    @State private var iconDrop = false
    @State private var glowPulse = false
    @State private var showText = false

    var body: some View {
        VStack(spacing: 25) {
            ZStack {
                // Glowing Pulse Ring
                Circle()
                    .stroke(colors.opacity(glowPulse ? 0.3 : 0.1), lineWidth: 10)
                    .frame(width: 80, height: 80)
                    .blur(radius: 12)
                    .scaleEffect(glowPulse ? 1.1 : 0.9)
                    .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: glowPulse)

                // Base Circle
                Circle()
                    .fill(colors.opacity(0.1))
                    .frame(width: 80, height: 80)

                // Bag Icon with Drop Bounce
                Image(systemName: "bag.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 38, height: 38)
                    .foregroundColor(colors)
                    .offset(y: iconDrop ? 0 : -100)
                    .animation(.interpolatingSpring(stiffness: 100, damping: 12).delay(0.2), value: iconDrop)
            }

            // Text Section
            VStack(spacing: 6) {
                MyMontserratText(text: "No Products Yet",fontSize: w * 0.04, color: .primary, fontWeight: .bold)
                    .opacity(showText ? 1 : 0)
                    .offset(y: showText ? 0 : 10)
                    .animation(.easeOut(duration: 0.5).delay(0.4), value: showText)

                MyMontserratText(text: "There are no items to show right now. Try adding or refreshing.",fontSize: w * 0.032, color: .gray, fontWeight: .bold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .opacity(showText ? 1 : 0)
                    .offset(y: showText ? 0 : 10)
                    .animation(.easeOut(duration: 0.5).delay(0.55), value: showText)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .padding(.horizontal, 32)
        .onAppear {
            iconDrop = true
            glowPulse = true
            showText = true
        }
    }
}

// Preview with a random color
struct EmptyProductView_Previews: PreviewProvider {
    static var previews: some View {
        EmptyProductView(colors: .constant(.red))
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
