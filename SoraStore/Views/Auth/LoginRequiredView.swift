import SwiftUI

struct LoginRequiredView: View {
    
    var onLoginTap: (() -> Void)? = nil

    @State private var animate = false
    @State private var colorChange = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // 🔸 Animated System Image with bounce, rotation, color change
            ZStack {
                Circle()
                    .fill(AppColors.buttonBgLightColor)
                    .frame(width: w * 0.25, height: w * 0.25)

                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: w * 0.13, height: w * 0.13)
                    .foregroundColor(colorChange ? AppColors.primary : .green)
                    .scaleEffect(animate ? 1.0 : 0.5)
                    .rotationEffect(.degrees(animate ? 0 : -20))
                    .shadow(color: colorChange ? AppColors.primary.opacity(0.5) : .green.opacity(0.5), radius: 10, x: 0, y: 5)
                    .opacity(animate ? 1.0 : 0)
                    .animation(.interpolatingSpring(stiffness: 200, damping: 15).delay(0.1), value: animate)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true).delay(0.5), value: colorChange)
            }

            // 🔸 Headline
            Text("Please log in to continue")
                .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.045): .custom("Montserrat", size: w*0.045))
                .fontWeight(.semibold)
                .foregroundColor(.black)
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 10)
                .animation(.easeOut(duration: 0.4).delay(0.2), value: animate)

            // 🔸 Subtext
            Text("You need to be logged in to access this feature.")
                .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.037): .custom("Montserrat", size: w*0.037))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 10)
                .animation(.easeOut(duration: 0.4).delay(0.3), value: animate)

            // 🔸 Login Button
            Button(action: {
                onLoginTap?()
            }) {
                Text("Login Now")
                    .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.04): .custom("Montserrat", size: w*0.04))
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.primary)
                    .cornerRadius(12)
                    .padding(.horizontal, 40)
            }
            .opacity(animate ? 1 : 0)
            .offset(y: animate ? 0 : 10)
            .animation(.easeOut(duration: 0.4).delay(0.4), value: animate)

            Spacer()
        }
        .onAppear {
            animate = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                colorChange = true
            }
        }
    }
}
