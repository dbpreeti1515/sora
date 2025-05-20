import SwiftUI

struct RoundedCorners: Shape {
    var radius: CGFloat = 30
    var corners: UIRectCorner = [.topLeft, .topRight]
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct OTPVerificationView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var otpDigits: [String] = ["", "", "", ""] // 4 digits

    var phoneNumber: String
    var onVerified: () -> Void
    // Focus state for keyboard navigation (iOS 15+)
    enum OTPField: Int, CaseIterable {
        case field1, field2, field3, field4
    }
    @State private var navigateToLogin = false
    @FocusState private var focusedField: OTPField?
    let boxWidth: CGFloat = 50
    let boxHeight: CGFloat = 60
   
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    var body: some View {
        NavigationView{
            VStack(spacing: 20) {
                // Your content here (same as before)
                Text("Verification")
                    .font(TextStyle.black30.font)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
                
                Text("Please enter the verification code sent to your mobile number ")
                    .font(TextStyle.small14.font)
                + Text(phoneNumber)
                    .font(TextStyle.small14.font)
                    .bold()
                    .foregroundColor(.black)
                
                HStack(spacing: 15) {
                    ForEach(0..<4) { index in
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(index == 0 && otpDigits[index] != "" ? Color.brown : Color(.systemGray6))
                                .frame(width: 50, height: 60)
                            Text(otpDigits[index])
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(index == 0 && otpDigits[index] != "" ? .black : .gray)
                        }
                    }
                }
                
                
                
                HStack {
                    Spacer()
                    Button(action: {
                        // Handle resend OTP action
                    }) {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.clockwise")
                            Text("Resend")
                        }
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 40)
                
                ReusableButton(label: "Verify", action: {
                    // Your continue action logic here
                    presentationMode.wrappedValue.dismiss()
                    onVerified()
//                    navigateToLogin = true
                    print("Verify Button Pressed")
                },  height: h/25
                ) .padding(.horizontal)
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Back")
                        .font(TextStyle.small14.font)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                }
                .padding(.top, 10)
                
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .frame(height: UIScreen.main.bounds.height / 2) // Half screen height
            .background(Color.white)
            .clipShape(RoundedCorners(radius: 60, corners: [.topLeft, .topRight]))
            .edgesIgnoringSafeArea(.all)
        }
    }
}


