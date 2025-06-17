//
//  OTPInputView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 17/06/25.
//

import SwiftUI
import Combine // Required for Publishers in some timer setups, though Timer.scheduledTimer is used here.

// MARK: - OTPInputView
// A reusable view for displaying and managing individual OTP digit input fields.
struct OTPInputView: View {
    // Binding to an array of Strings, where each String holds one OTP digit.
    // This allows the parent view to read and write the OTP value.
    @Binding var otpCode: [String]

    // FocusState helps manage which TextField is currently active.
    // Each TextField in the ForEach loop will have its focus state bound to an element in this array.
    @FocusState private var focusedField: Int?

    // The total number of OTP digits expected (e.g., 6 for a 6-digit OTP).
    let numberOfFields: Int

    init(otpCode: Binding<[String]>, numberOfFields: Int = 6) {
        _otpCode = otpCode
        self.numberOfFields = numberOfFields
    }

    var body: some View {
        HStack(spacing: 10) { // Arrange OTP fields horizontally
            ForEach(0..<numberOfFields, id: \.self) { index in
                TextField("", text: $otpCode[index]) // Text field for a single digit
                    .font(.title2)
                    .frame(width: 40, height: 40) // Fixed size for each digit box
                    .multilineTextAlignment(.center) // Center the digit
                    .keyboardType(.numberPad) // Show numeric keyboard
                    .textContentType(.oneTimeCode) // Enable SMS auto-fill for OTP
                    // Apply a rounded rectangle border that changes color based on focus/content
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                // If the field is empty, stroke with gray. If it's focused, use blue. Otherwise, use a light gray.
                                otpCode[index].isEmpty ? Color.gray.opacity(0.5) : (focusedField == index ? Color.blue : Color.gray.opacity(0.3)),
                                lineWidth: focusedField == index ? 2 : 1 // Thicker stroke when focused
                            )
                    )
                    // Assign focus state to this TextField. When `focusedField` equals `index`, this field is focused.
                    .focused($focusedField, equals: index)
                    .tag(index) // Important for `focusedField` to distinguish text fields
                    .onChange(of: otpCode[index], { oldValue, newValue in
                        if newValue.count > 1 {
                            otpCode[index] = String(newValue.last ?? Character("")) // Take only the last character
                        }

                        // Auto-advance logic: If a character is entered and it's not the last field
                        if !newValue.isEmpty {
                            if index < numberOfFields - 1 {
                                focusedField = index + 1 // Move focus to the next field
                            } else {
                                focusedField = nil // All fields filled, dismiss keyboard
                            }
                        }
                        // Auto-backspace logic: If the field becomes empty (due to backspace) and it's not the first field
                        else if newValue.isEmpty && index > 0 {
                            focusedField = index - 1 // Move focus to the previous field
                        }
                    })
//                    // Observe changes to the current digit's text
//                    .onChange(of: otpCode[index]) { newValue in
//                        // Ensure only one character is kept if user pastes or types too quickly
//                        if newValue.count > 1 {
//                            otpCode[index] = String(newValue.last ?? Character("")) // Take only the last character
//                        }
//
//                        // Auto-advance logic: If a character is entered and it's not the last field
//                        if !newValue.isEmpty {
//                            if index < numberOfFields - 1 {
//                                focusedField = index + 1 // Move focus to the next field
//                            } else {
//                                focusedField = nil // All fields filled, dismiss keyboard
//                            }
//                        }
//                        // Auto-backspace logic: If the field becomes empty (due to backspace) and it's not the first field
//                        else if newValue.isEmpty && index > 0 {
//                            focusedField = index - 1 // Move focus to the previous field
//                        }
//                    }
                    // Handle paste events to distribute OTP across fields
                    .onReceive(Just(otpCode[index])) { _ in
                        if otpCode[index].count > 1 {
                            let pastedCode = otpCode[index]
                            for i in 0..<min(pastedCode.count, numberOfFields - index) {
                                otpCode[index + i] = String(pastedCode[pastedCode.index(pastedCode.startIndex, offsetBy: i)])
                            }
                            // Move focus to the last filled field or dismiss keyboard
                            focusedField = min(index + pastedCode.count - 1, numberOfFields - 1)
                            if (index + pastedCode.count) >= numberOfFields {
                                focusedField = nil
                            }
                        }
                    }
            }
        }
        // Set initial focus to the first field when the view appears
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { // Small delay to ensure view is ready
                focusedField = 0
            }
        }
    }
}

// MARK: - OTPVerificationView
// The main screen for OTP verification
struct OTPVerificationView: View {
    // State to hold the individual OTP digits
    var email:String?
    
    
    @State private var otpCode: [String] = Array(repeating: "", count: 6) // 6 empty strings for 6 digits

    // State for UI feedback during verification
    @State private var isLoading = false
    @State private var errorMessage: String? = nil

    // State for the resend OTP timer
    @State private var resendCountdown = 30 // Initial countdown in seconds
    @State private var isResendActive = false // True when timer is running, disables resend button
    @State private var timer: Timer? = nil // Holds the timer instance
    
    @EnvironmentObject var router : AppRouter
    @StateObject private var viewModel = ForgotPasswordViewModel()

    // Computed property to get the full OTP string
    var fullOTP: String {
        otpCode.joined()
    }

    // Computed property to check if the OTP is complete and valid (6 digits, all numbers)
    var isOTPComplete: Bool {
        fullOTP.count == 6 && fullOTP.allSatisfy { $0.isNumber }
    }

    // Function to start or restart the resend countdown timer
    func startResendTimer() {
        isResendActive = true // Disable the resend button
        resendCountdown = 30 // Reset countdown time
        timer?.invalidate() // Invalidate any existing timer to prevent multiple timers running

        // Schedule a new timer to update every second
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if resendCountdown > 0 {
                resendCountdown -= 1 // Decrement countdown
            } else {
                timer?.invalidate() // Stop the timer when countdown reaches zero
                isResendActive = false // Enable the resend button
            }
        }
    }

    // Function to simulate OTP verification (e.g., calling an API)
    func verifyOTP() {

        viewModel.email = email ?? ""
        Task {
            await viewModel.forgotVerifyotp(otp: fullOTP)
            
            if viewModel.responseForgetPassword?.status ?? false {
                router.navigate(to: .resetPasswordView(email: email))
            }
        }
       

    }

    // Function to simulate resending OTP (e.g., calling an API)
    func resendOTP() {
        Task {
            viewModel.email = email ?? ""
            await viewModel.forgetPassword()
        }
        startResendTimer() // Start the timer again
    }

    var body: some View {
        
        ZStack {
            Image("imgLoginBg")
                .resizable()
                .ignoresSafeArea()
            VStack(spacing: 30) {
                HeaderView(title: "OTP Verification")
               
                Text(email ?? "")
                    .font(.body)
                    .fontWeight(.bold)
                    .padding(.top, 50) // Padding from the top of the screen

                Text("Enter the 6-digit code sent to your registered email.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40) // Horizontal padding for the description text

                // OTP Input Fields using the custom OTPInputView
                OTPInputView(otpCode: $otpCode, numberOfFields: 6)
                    .padding(.horizontal)

                // Display error message if present
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                // Verify Button
                CustomButton(title: "Verify", backgroundColor: isOTPComplete ? AppColors.primary : Color.gray, fontWeight: .bold) {
                    verifyOTP()
                }
                .padding(.horizontal, 40)
                // Button is disabled if OTP is not complete or verification is in progress
                .disabled(!isOTPComplete || isLoading)
                
                // Resend Code Button/Timer display
                Button(action: resendOTP) {
                    Text(isResendActive ? "Resend code in \(resendCountdown)s" : "Resend Code")
                }
                .font(.subheadline)
                // Text color changes based on timer activity
                .foregroundColor(isResendActive ? .gray : .blue)
                // Button is disabled when timer is active
                .disabled(isResendActive)
                .padding(.horizontal)

                Spacer() // Pushes all content to the top
                
             
            }
            
            .alert(isPresented: $viewModel.showAlert) {
                Alert(title: Text(TextUtils.kNotice), message: Text(viewModel.errorMessage), dismissButton: .default(Text("OK")))
            }
            .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true).safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                    Color.clear
                      .frame(height: 0)
                      .background(Color.white)
            }
            // Start the timer when the view appears
            .onAppear {
                startResendTimer()
            }
            // Invalidate the timer when the view disappears to prevent retain cycles
            .onDisappear {
                timer?.invalidate()
            }
            .padding(.bottom) // Add some padding at the bottom
            
            if viewModel.isLoading {
                LoaderView()
            }
        }
        
    
    }
}

// MARK: - Preview Provider
struct OTPVerificationView_Previews: PreviewProvider {
    static var previews: some View {
        OTPVerificationView()
    }
}
