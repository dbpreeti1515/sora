import SwiftUI

struct GuestProfilerView: View {
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width

    @EnvironmentObject var router: AppRouter

    var body: some View {
        VStack {
            HStack(spacing: w * 0.05) {
                // ✅ Centered system image inside a circle
                ZStack {
                    Circle()
                        .stroke(AppColors.primary, lineWidth: 2)
                        .frame(width: w * 0.18, height: w * 0.18)

                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.14, height: w * 0.14)
                        .foregroundColor(.gray.opacity(0.7))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Your Profile")
                        .font(TextStyle.Small18.font)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)

                    Text("(+000) 000-0000")
                        .font(TextStyle.Small12.font)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                }

                Spacer()

                Button(action: {
                    router.navigate(to: .signup)
                }) {
                    Text("Create Account")
                        .font(TextStyle.Small12.font)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                }
            }
            .padding(.horizontal, w * 0.04)
        }
    }
}
