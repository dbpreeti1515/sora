//
//  createAccount.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 15/05/25.
//
import UIKit
//

import SwiftUI

struct CreateAccountView: View {
    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var phoneNumber: String = ""
    @State private var countryCode: String = "+49" // Default to Germany
    let width = UIScreen.main.bounds.width

    var body: some View {
       
            VStack {
                // Header
                HeaderView(title: "Create account")

                VStack(alignment: .leading, spacing: 16) {

                    // Input Fields
                    VStack(spacing: 16) {
                        InputField(icon: "imgUserName", placeholder: "Full Name", text: $fullName)
                        InputField(icon: "imgEmail", placeholder: "Email", text: $email)

                        PhoneNumberView(countryCode: countryCode, mobPhoneNumber: phoneNumber)
                    }
                    .padding(.top, 10)

                    // Continue Button
                    NavigationLink(destination: OTPVerificationView()) {
                        CustomButton(
                            title: "Continue",
                            height: width * 0.16,
                            fontWeight: .bold
                        ) {}
                    }

                    Spacer()
                }
                .padding()
            } .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
        
    }
}


// MARK: - InputField View
struct InputField: View {
    var icon: String
    var placeholder: String
    @Binding var text: String
    var fontSize: CGFloat = 16
    let width = UIScreen.main.bounds.width
    

    var body: some View {
        HStack {
            TextField(placeholder, text: $text)
                .font(.custom("Montserrat", size: width  * 0.04))
                .fontWeight(.medium)
                .padding()
            Image(icon)
                .foregroundColor(AppColors.primary)
                .scaledToFit()
                .frame(width: width * 0.054, height: width * 0.054)
                .padding(.trailing, 12)
        }
        .background(AppColors.textFieldBgColor)
        .frame(height: width * 0.16)
        .cornerRadius(20)
    }
}

struct PhoneNumberField: View {
    @State private var selectedCountry: String = "🇩🇪" // Germany flag emoji
    @State private var phoneNumber: String = ""

    var body: some View {
        HStack(spacing: 8) {
            // Country Flag with Dropdown Indicator
            Menu {
                Button("🇮🇳 India", action: { selectedCountry = "🇮🇳" })
                Button("🇺🇸 USA", action: { selectedCountry = "🇺🇸" })
                Button("🇩🇪 Germany", action: { selectedCountry = "🇩🇪" })
            } label: {
                HStack(spacing: 4) {
                    Text(selectedCountry)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 8)
            }

            Divider()
                .frame(height: 24)
                .background(Color.gray.opacity(0.5))

            // Phone Number TextField
            TextField("(308) 555-0121", text: $phoneNumber)
                .keyboardType(.phonePad)
                .padding(.vertical, 12)
        }
        .padding(.horizontal)
        .background(Color(.systemGray6))
        .cornerRadius(14)
        .padding(.horizontal)
    }
}



#Preview("NewSCreen") {
    CreateAccountView()
}

//
//#Preview ("OldScreen") {
//    createAccount()
//}
//    
//    
//  
//import SwiftUI
//struct createAccount: View {
//    @State private var name: String = ""
//    @State private var email: String = ""
//    @State private var phoneNumber: String = ""
//    @State private var address1: String = ""
//    @State private var address2: String = ""
//    //    @State private var selectedCountry: String = "Select Country"
//    @State private var zipCode: String = ""
//    @State private var city: String = ""
//    //    @State private var selectedState: String = "Select State"
//    @State private var selecteCountry: String = "Select Country"
//    @State private var selected: StateOptionItem? = nil
//
//    @State private var selectedOption: DropdownOption? = nil
//    @State private var showingImagePicker = false
//    @State private var inputImage: UIImage? = nil
//    let w = UIScreen.main.bounds.width
//    let h = UIScreen.main.bounds.height
//    @Environment(\.presentationMode) var presentationMode
//    @State private var showOTPVerification = false
//
//    @State private var navigateToLogin = false
//
//    let optionList = [
//        StateOptionItem(name: "Option 1"),
//        StateOptionItem(name: "Option 2"),
//        StateOptionItem(name: "Option 3"),
//        StateOptionItem(name: "Option 4"),
//    ]
//
//    var body: some View {
//
//        NavigationView{
//
//            VStack {
//                HeaderView(title: "Create Account")
//                .padding(.top, h / 15)
//                //.padding(.horizontal, w / 20)
//
//
//
//                //                    Spacer()
//                ScrollView {
//
//                    VStack{
//
//                        ProfileImageView(defaultImageName: ImageUtils.wellcomeImages.dummy, size: 130, image: inputImage) {
//                            showingImagePicker = true
//                            print("Image Picker Clicked")
//                        }
//                        CustomProfileTextField(
//                            icon: Image(ImageUtils.wellcomeImages.profileName),
//                            placeholder: "Leslie Alexander",
//                            text: $name
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,10)
//                        CustomProfileTextField(
//                            icon: Image(ImageUtils.wellcomeImages.sms),
//                            placeholder: "lesliealexandar@mail.com",
//                            text: $email
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,5)
//                        CustomProfileTextField(
//                            //                        icon: Image(ImageUtils.wellcomeImages.phone),
//                            placeholder: "Phone Number",
//                            text: $name
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,5)
//                        CustomProfileTextField(
//                            //                        icon: Image(ImageUtils.wellcomeImages.phone),
//                            placeholder: "Address 1",
//                            text: $name
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,5)
//                        CustomProfileTextField(
//                            //                        icon: Image(ImageUtils.wellcomeImages.phone),
//                            placeholder: "Address 2",
//                            text: $name
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,5)
//                        CustomProfileTextField(
//                            //                        icon: Image(ImageUtils.wellcomeImages.phone),
//                            placeholder: "Enter Zip Code",
//                            text: $name
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,5)
//                        CustomProfileTextField(
//                            //                        icon: Image(ImageUtils.wellcomeImages.phone),
//                            placeholder: "Enter City",
//                            text: $name
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,5)
//
//                        DropdownViewProfile(
//                            selectedOption: $selected,
//                            options: optionList ,
//                            label: "Select State",
//                            optionDisplay: { $0.name }  // example property
//                            //                            icon: Image(systemName: "list.bullet")
//                        )
//                        .padding(.horizontal,10)
//                        .padding(.top,5)
//
//                        TermsCheckboxView()
//
//                        ReusableButton(label: "Continue", action: {
//                            // Your continue action logic here
//                            showOTPVerification = true
////                                print("Login Button Pressed")
//                        },  height: h/25
//                        ) .padding(.horizontal)
//
//                            .sheet(isPresented: $showOTPVerification) {
//                                       OTPVerificationView()
//                                           .presentationDetents([.height(UIScreen.main.bounds.height / 2)]) // iOS 16+
//                                           .presentationDragIndicator(.visible)
//                                   }
//
//
//
//                        Spacer()
//
//                    }
//                    Spacer()
//                        .sheet(isPresented: $showingImagePicker) {
//                            ImagePicker(image: $inputImage)
//                        }
//                }
//            }
//            .ignoresSafeArea(.all)
//            NavigationLink(destination: LoginScreen(), isActive: $navigateToLogin) {
//                           EmptyView()
//                       }
//        }
//
//        .navigationBarHidden(true)
//
//    }
//}
