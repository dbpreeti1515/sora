import SwiftUI
import SwiftUI
import SwiftUI

struct OTPVerificationView: View {
    @State private var otpFields: [String] = ["", "", "", ""]
    @FocusState private var focusedIndex: Int?

    var body: some View {
        VStack(spacing: 20) {
            Text("Verification")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color(red: 0.54, green: 0.31, blue: 0.27)) // brown color
            
            Text("Please enter the verification code sent to your mobile number ")
                + Text("(308) 555-0121.")
                .bold()
            
            HStack(spacing: 15) {
                ForEach(0..<4) { index in
                    OTPDigitView(digit: $otpFields[index])
                        .frame(width: 55, height: 55)
                        .background(otpFields[index].isEmpty ? Color(.systemGray6) : Color(red: 0.85, green: 0.60, blue: 0.55)) // salmon color for filled box
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .focused($focusedIndex, equals: index)
                        .onChange(of: otpFields[index]) { newValue in
                            // Allow digits only
                            let filtered = newValue.filter { $0.isNumber }
                            if filtered != newValue {
                                otpFields[index] = filtered
                                return
                            }
                            // Limit to 1 digit max
                            if filtered.count > 1 {
                                otpFields[index] = String(filtered.last!)
                            }
                            // Move focus forward if current filled and not last
                            if !otpFields[index].isEmpty && index < 3 {
                                focusedIndex = index + 1
                            }
                            // Move focus backward if current empty and not first
                            if otpFields[index].isEmpty && index > 0 {
                                focusedIndex = index - 1
                            }
                        }
                        .onTapGesture {
                            focusedIndex = index
                        }
                }
            }
            .padding(.vertical)
            
            
            
            CustomButton(title: "Verify") {
                        print("OTP entered: \(otpFields.joined())")
            }
            
//            
//            Button(action: {
//                // Verify OTP action here
//                print("OTP entered: \(otpFields.joined())")
//            }) {
//                Text("Verify")
//                    .foregroundColor(.white)
//                    .fontWeight(.semibold)
//                    .frame(maxWidth: .infinity)
//                    .padding()
//                    .background(Color(red: 0.54, green: 0.31, blue: 0.27))
//                    .cornerRadius(30)
//            }
            
            Button(action: {
                // Back action here
            }) {
                Text("Back")
                    .fontWeight(.medium)
                    .foregroundColor(.black)
            }
            
            HStack {
                Spacer()
                
                
                
                
                Button(action: {
                    // Resend OTP action here
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.clockwise")
                        Text("Resend")
                            .fontWeight(.medium)
                    }
                    .foregroundColor(Color.gray)
                }
            }
            .padding(.top, 10)
        }
        .padding(30)
        .background(Color.white)
        .cornerRadius(30)
        .padding()
        .onAppear {
            focusedIndex = 0
        }
    }
}

struct OTPDigitView: View {
    @Binding var digit: String

    var body: some View {
        TextField("", text: $digit)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(.system(size: 26, weight: .bold))
            .foregroundColor(.black)
            .disableAutocorrection(true)
            .textContentType(.oneTimeCode)
    }
}


//struct OTPVerificationView: View {
//    @State private var otpFields: [String] = ["", "", "", ""]
//    @FocusState private var focusedIndex: Int?
//
//    var body: some View {
//        VStack(spacing: 20) {
//            Text("Verification")
//                .font(.system(size: 28, weight: .bold))
//                .foregroundColor(Color(red: 0.54, green: 0.31, blue: 0.27)) // brown color
//            
//            Text("Please enter the verification code sent to your mobile number ")
//                + Text("(308) 555-0121.")
//                .bold()
//            
//            HStack(spacing: 15) {
//                ForEach(0..<4) { index in
//                    OTPDigitView(digit: $otpFields[index])
//                        .frame(width: 55, height: 55)
//                        .background(otpFields[index].isEmpty ? Color(.systemGray6) : Color(red: 0.85, green: 0.60, blue: 0.55)) // salmon color for filled box
//                        .cornerRadius(12)
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 12)
//                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
//                        )
//                        .focused($focusedIndex, equals: index)
//                        .onChange(of: otpFields[index]) { newValue in
//                            if newValue.count > 1 {
//                                otpFields[index] = String(newValue.last!)
//                            }
//                            if !newValue.isEmpty && index < 3 {
//                                focusedIndex = index + 1
//                            }
//                            if newValue.isEmpty && index > 0 {
//                                focusedIndex = index - 1
//                            }
//                        }
//                        .onTapGesture {
//                            focusedIndex = index
//                        }
//                }
//            }
//            .padding(.vertical)
//            
//            Button(action: {
//                // Verify OTP action here
//                print("OTP entered: \(otpFields.joined())")
//            }) {
//                Text("Verify")
//                    .foregroundColor(.white)
//                    .fontWeight(.semibold)
//                    .frame(maxWidth: .infinity)
//                    .padding()
//                    .background(Color(red: 0.54, green: 0.31, blue: 0.27))
//                    .cornerRadius(30)
//            }
//            
//            Button(action: {
//                // Back action here
//            }) {
//                Text("Back")
//                    .fontWeight(.medium)
//                    .foregroundColor(.black)
//            }
//            
//            HStack {
//                Spacer()
//                Button(action: {
//                    // Resend OTP action here
//                }) {
//                    HStack(spacing: 5) {
//                        Image(systemName: "arrow.clockwise")
//                        Text("Resend")
//                            .fontWeight(.medium)
//                    }
//                    .foregroundColor(Color.gray)
//                }
//            }
//            .padding(.top, 10)
//        }
//        .padding(30)
//        .background(Color.white)
//        .cornerRadius(30)
//        .shadow(radius: 15)
//        .padding()
//        .onAppear {
//            focusedIndex = 0
//        }
//    }
//}
//
//struct OTPDigitView: View {
//    @Binding var digit: String
//
//    var body: some View {
//        TextField("", text: $digit)
//            .keyboardType(.numberPad)
//            .multilineTextAlignment(.center)
//            .font(.system(size: 26, weight: .bold))
//            .foregroundColor(.black)
//            .disableAutocorrection(true)
//            .textContentType(.oneTimeCode)
//    }
//}
//
//struct OTPVerificationView_Previews: PreviewProvider {
//    static var previews: some View {
//        OTPVerificationView()
//    }
//}

//struct OTPVerificationView: View {
//    @Environment(\.presentationMode) var presentationMode
//    @State private var otpCode: String = ""
//    
//    var phoneNumber: String
//    var onVerified: () -> Void
//
//    let otpLength = 4
//    
//    let w = UIScreen.main.bounds.width
//    let h = UIScreen.main.bounds.height
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 20) {
//                Text("Verification")
//                    .font(.system(size: 30, weight: .bold))
//                    .foregroundColor(AppColors.primary)
//                
//                Text("Please enter the verification code sent to your mobile number ")
//                    .font(.system(size: 14))
//                + Text(phoneNumber)
//                    .font(.system(size: 14, weight: .bold))
//                    .foregroundColor(.black)
//
//                ZStack {
//                    // Hidden textfield that captures input
//                    TextField("", text: $otpCode)
//                        .keyboardType(.numberPad)
//                        .textContentType(.oneTimeCode) // enable SMS autofill
//                        .accentColor(.clear)
//                        .foregroundColor(.clear)
//                        .disableAutocorrection(true)
//                        .frame(width: 0, height: 0) // Hide it completely
//                        .onChange(of: otpCode) { newValue in
//                            if newValue.count > otpLength {
//                                otpCode = String(newValue.prefix(otpLength))
//                            }
//                        }
//                        .onAppear {
//                            // Autofocus on appear
//                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                                UIApplication.shared.sendAction(#selector(UIResponder.becomeFirstResponder), to: nil, from: nil, for: nil)
//                            }
//                        }
//
//                    // Display OTP boxes
//                    HStack(spacing: 15) {
//                        ForEach(0..<otpLength, id: \.self) { index in
//                            ZStack {
//                                RoundedRectangle(cornerRadius: 10)
//                                    .stroke(index == otpCode.count ? AppColors.primary : Color.gray.opacity(0.4), lineWidth: 2)
//                                    .background(
//                                        RoundedRectangle(cornerRadius: 10)
//                                            .fill(Color(.systemGray6))
//                                    )
//                                    .frame(width: 50, height: 60)
//
//                                // Show digit or placeholder
//                                Text(digit(at: index))
//                                    .font(.title)
//                                    .fontWeight(.bold)
//                                    .foregroundColor(.black)
//                            }
//                        }
//                    }
//                    .contentShape(Rectangle())
//                    // Tapping on boxes focuses hidden textfield
//                    .onTapGesture {
//                        // Bring up keyboard
//                        UIApplication.shared.sendAction(#selector(UIResponder.becomeFirstResponder), to: nil, from: nil, for: nil)
//                    }
//                }
//                .padding(.top)
//
//                HStack {
//                    Spacer()
//                    Button(action: {
//                        // Handle resend OTP action here
//                    }) {
//                        HStack(spacing: 5) {
//                            Image(systemName: "arrow.clockwise")
//                            Text("Resend")
//                        }
//                        .font(.subheadline)
//                        .foregroundColor(.gray)
//                    }
//                }
//                .padding(.horizontal, 40)
//
//                Button(action: {
//                    if otpCode.count == otpLength {
//                        print("Entered OTP: \(otpCode)")
//                        presentationMode.wrappedValue.dismiss()
//                        onVerified()
//                    } else {
//                        // Show error or shake animation (optional)
//                        print("Incomplete OTP")
//                    }
//                }) {
//                    Text("Verify")
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                        .background(otpCode.count == otpLength ? AppColors.primary : Color.gray)
//                        .foregroundColor(.white)
//                        .cornerRadius(8)
//                }
//                .padding(.horizontal)
//                .disabled(otpCode.count != otpLength)
//
//                Button(action: {
//                    otpCode = ""
//                    presentationMode.wrappedValue.dismiss()
//                }) {
//                    Text("Back")
//                        .font(.system(size: 14, weight: .bold))
//                        .foregroundColor(.black)
//                }
//                .padding(.top, 10)
//
//                Spacer()
//            }
//            .padding()
//            .frame(maxWidth: .infinity)
//            .frame(height: h / 2)
//            .background(Color.white)
//            .edgesIgnoringSafeArea(.all)
//        }
//    }
//    
//    // Helper to get digit character at position or empty string
//    private func digit(at index: Int) -> String {
//        guard index < otpCode.count else { return "" }
//        let stringIndex = otpCode.index(otpCode.startIndex, offsetBy: index)
//        return String(otpCode[stringIndex])
//    }
//}

//struct RoundedCorners: Shape {
//    var radius: CGFloat = 30
//    var corners: UIRectCorner = [.topLeft, .topRight]
//    
//    func path(in rect: CGRect) -> Path {
//        let path = UIBezierPath(
//            roundedRect: rect,
//            byRoundingCorners: corners,
//            cornerRadii: CGSize(width: radius, height: radius)
//        )
//        return Path(path.cgPath)
//    }
//}
//
//struct OTPVerificationView: View {
//    @Environment(\.presentationMode) var presentationMode
//    @State private var otpDigits: [String] = ["", "", "", ""] // 4 digits
//
//    var phoneNumber: String
//    var onVerified: () -> Void
//    // Focus state for keyboard navigation (iOS 15+)
//    enum OTPField: Int, CaseIterable {
//        case field1, field2, field3, field4
//    }
//    @State private var navigateToLogin = false
//    @FocusState private var focusedField: OTPField?
//    let boxWidth: CGFloat = 50
//    let boxHeight: CGFloat = 60
//   
//    let w = UIScreen.main.bounds.width
//    let h = UIScreen.main.bounds.height
//    var body: some View {
//        NavigationView{
//            VStack(spacing: 20) {
//                // Your content here (same as before)
//                Text("Verification")
//                    .font(TextStyle.black30.font)
//                    .fontWeight(.bold)
//                    .foregroundColor(AppColors.primary)
//                
//                Text("Please enter the verification code sent to your mobile number ")
//                    .font(TextStyle.small14.font)
//                + Text(phoneNumber)
//                    .font(TextStyle.small14.font)
//                    .bold()
//                    .foregroundColor(.black)
//                
//                HStack(spacing: 15) {
//                    ForEach(0..<4) { index in
//                        ZStack {
//                            RoundedRectangle(cornerRadius: 10)
//                                .fill(index == 0 && otpDigits[index] != "" ? Color.brown : Color(.systemGray6))
//                                .frame(width: 50, height: 60)
//                            Text(otpDigits[index])
//                                .font(.title)
//                                .fontWeight(.bold)
//                                .foregroundColor(index == 0 && otpDigits[index] != "" ? .black : .gray)
//                        }
//                    }
//                }
//                
//                
//                
//                HStack {
//                    Spacer()
//                    Button(action: {
//                        // Handle resend OTP action
//                    }) {
//                        HStack(spacing: 5) {
//                            Image(systemName: "arrow.clockwise")
//                            Text("Resend")
//                        }
//                        .font(.subheadline)
//                        .foregroundColor(.gray)
//                    }
//                }
//                .padding(.horizontal, 40)
//                
//                ReusableButton(label: "Verify", action: {
//                    // Your continue action logic here
//                    presentationMode.wrappedValue.dismiss()
//                    onVerified()
////                    navigateToLogin = true
//                    print("Verify Button Pressed")
//                },  height: h/25
//                ) .padding(.horizontal)
//                Button(action: {
//                    presentationMode.wrappedValue.dismiss()
//                }) {
//                    Text("Back")
//                        .font(TextStyle.small14.font)
//                        .fontWeight(.bold)
//                        .foregroundColor(.black)
//                }
//                .padding(.top, 10)
//                
//                Spacer()
//            }
//            .padding()
//            .frame(maxWidth: .infinity)
//            .frame(height: UIScreen.main.bounds.height / 2) // Half screen height
//            .background(Color.white)
//            .clipShape(RoundedCorners(radius: 60, corners: [.topLeft, .topRight]))
//            .edgesIgnoringSafeArea(.all)
//        }
//    }
//}

//
//#Preview {
//    createAccount()
//}
