//
//  CouponInputView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 10/07/25.
//
import SwiftUI


// MARK: - CouponInputView (The component for the coupon section)
struct CouponInputView: View {
    // State to hold the coupon code entered by the user
    @Binding  var couponCode: String
    @Binding  var couponApplied: Bool
    var calculation: CartCalculationsModel?
   
    var completionHandle: () -> Void
    
      // State to hold the saved amount for the success message

    private let w = UIScreen.main.bounds.width

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // MARK: Coupon Title
            MyMontserratText(
                text: "Coupon",
                fontSize: w * 0.043, // Adjust font size as needed
                color: AppColors.primary,
                fontWeight: .bold
            )
           // Add horizontal padding to align with the input field

            // MARK: Coupon Input Field and Apply Button
            HStack(spacing: 0) { // Set spacing to 0 to make them abut each other
                // Text Field with Icon
                HStack(spacing: 8) {
                    Image("imgTag") // SF Symbol for tag icon
                        .font(.body) // Adjust size if needed

                    TextField(text: $couponCode) {
                            MyMontserratText(
                                text: "Code (Optional)",
                                fontSize: w * 0.038,
                                color: AppColors.threeText,
                                fontWeight: .medium
                            )
                        }
                        .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.038): .custom("Montserrat", size: w*0.038))
                        .fontWeight(.medium)
                    // Assuming Montserrat font for TextField input
                        .foregroundColor(.black) // Color of typed text
                        .frame(height: w * 0.1)
                        .disabled(couponApplied)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .background(AppColors.textFieldBgColor)
                .cornerRadius(12, corners: [.topLeft, .bottomLeft]) // Rounded left corners

                // Apply Button
                Group {
                    if couponApplied {
                        HStack {
                            Image("imgCheckMark") // Filled checkmark circle
                                   .font(.title2) // Adjust size
                                  
                            Button {
                                couponCode = ""
                                completionHandle()
                                couponApplied = false

                            } label: {
                                Image("imgremoveCoupne") // Filled checkmark circle
                                       .font(.title2) // Adjust size
                                       .foregroundStyle(AppColors.primary)
                                       
                            }

                        }
                        .frame(minWidth: w * 0.24)
                        .frame(height: w * 0.1)
                        .padding(.vertical, 12)
                        .background(AppColors.textFieldBgColor)
                        .cornerRadius(12, corners: [.topRight, .bottomRight])
                       
                    } else {
                        Button(action: {
                            // Action when Apply button is tapped
                            print("Apply button tapped for coupon: \(couponCode)")
                            ValidationManager.shared.hideKeyboard()
                            if SessionManager.shared.isLoggedIn {
                                if !couponCode.isEmpty {
                                       // Simulate success after a short delay
                                    completionHandle()
                                } else {
                                    SnackBarManager.shared.show(
                                           title: "MissingCouponCode",
                                           message: "msgCoupon",
                                           type: .warning
                                       )
                                }
                            } else if SessionManager.shared.isGuest {
                                couponCode = ""
                                SnackBarManager.shared.show(
                                    title: "Log in",
                                    message: "msgLoginfeature",
                                    type: .warning
                                )
                                return
                            }
                        // Add your coupon application logic here
                        }) {
                            MyMontserratText(
                                text: "Apply",
                                fontSize: w * 0.043,
                                color: .white, // White text color
                                fontWeight: .bold
                            )
                            .frame(minWidth: w * 0.24) // Minimum width for the button
                            .frame(height: w * 0.1)
                            .padding(.vertical, 12)
                            .background(AppColors.primary)
                            .cornerRadius(12, corners: [.topRight, .bottomRight]) // Rounded right corners
                        }

                    }
                }
                
                
            }
            .cornerRadius(20)
            
            // MARK: Success Message
             if couponApplied {
                 MyMontserratText(
                    text: calculation?.discountMessage ?? "",
                     fontSize: w * 0.032,
                     color: AppColors.buttonwhatsAppColor,
                     fontWeight: .bold
                 )
                 .padding(.horizontal) // Match padding of the input field
                 .transition(.opacity.animation(.easeIn(duration: 0.3))) // Smooth transition
             }
        }
    }
}
