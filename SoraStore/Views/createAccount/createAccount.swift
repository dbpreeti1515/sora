//
//  createAccount.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 15/05/25.
//
import UIKit
import SwiftUI
struct createAccount: View {
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phoneNumber: String = ""
    @State private var address1: String = ""
    @State private var address2: String = ""
    //    @State private var selectedCountry: String = "Select Country"
    @State private var zipCode: String = ""
    @State private var city: String = ""
    //    @State private var selectedState: String = "Select State"
    @State private var selecteCountry: String = "Select Country"
    @State private var selected: StateOptionItem? = nil

    @State private var selectedOption: DropdownOption? = nil
    @State private var showingImagePicker = false
    @State private var inputImage: UIImage? = nil
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    @Environment(\.presentationMode) var presentationMode
    @State private var showOTPVerification = false

    @State private var navigateToLogin = false

    let optionList = [
        StateOptionItem(name: "Option 1"),
        StateOptionItem(name: "Option 2"),
        StateOptionItem(name: "Option 3"),
        StateOptionItem(name: "Option 4"),
    ]

    var body: some View {

        NavigationView{

            ZStack {
                Image(ImageUtils.paymentSuccessImages.paymentBackground)
                    .resizable()
                    .scaledToFit()
                    .frame(width: w, height: h)
                
                VStack {
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(ImageUtils.ProductViewImage.leftArrow)
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.07, height: h * 0.04)
                                .padding(5)
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        Text("Account Details")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        Spacer()
                    }
                    .padding(.top, h / 15)
                    .padding(.horizontal, w / 20)
                    
                    //                    Spacer()
                    ScrollView {

                        VStack{
                            
                            ProfileImageView(defaultImageName: ImageUtils.wellcomeImages.dummy, size: 130, image: inputImage) {
                                showingImagePicker = true
                                print("Image Picker Clicked")
                            }
                            CustomProfileTextField(
                                icon: Image(ImageUtils.wellcomeImages.profileName),
                                placeholder: "Leslie Alexander",
                                text: $name
                            )
                            .padding(.horizontal,10)
                            .padding(.top,10)
                            CustomProfileTextField(
                                icon: Image(ImageUtils.wellcomeImages.sms),
                                placeholder: "lesliealexandar@mail.com",
                                text: $email
                            )
                            .padding(.horizontal,10)
                            .padding(.top,5)
                            CustomProfileTextField(
                                //                        icon: Image(ImageUtils.wellcomeImages.phone),
                                placeholder: "Phone Number",
                                text: $name
                            )
                            .padding(.horizontal,10)
                            .padding(.top,5)
                            CustomProfileTextField(
                                //                        icon: Image(ImageUtils.wellcomeImages.phone),
                                placeholder: "Address 1",
                                text: $name
                            )
                            .padding(.horizontal,10)
                            .padding(.top,5)
                            CustomProfileTextField(
                                //                        icon: Image(ImageUtils.wellcomeImages.phone),
                                placeholder: "Address 2",
                                text: $name
                            )
                            .padding(.horizontal,10)
                            .padding(.top,5)
                            CustomProfileTextField(
                                //                        icon: Image(ImageUtils.wellcomeImages.phone),
                                placeholder: "Enter Zip Code",
                                text: $name
                            )
                            .padding(.horizontal,10)
                            .padding(.top,5)
                            CustomProfileTextField(
                                //                        icon: Image(ImageUtils.wellcomeImages.phone),
                                placeholder: "Enter City",
                                text: $name
                            )
                            .padding(.horizontal,10)
                            .padding(.top,5)
                            
                            DropdownViewProfile(
                                selectedOption: $selected,
                                options: optionList ,
                                label: "Select State",
                                optionDisplay: { $0.name }  // example property
                                //                            icon: Image(systemName: "list.bullet")
                            )
                            .padding(.horizontal,10)
                            .padding(.top,5)
                            
                            TermsCheckboxView()
                            
                            ReusableButton(label: "Continue", action: {
                                // Your continue action logic here
                                showOTPVerification = true
//                                print("Login Button Pressed")
                            },  height: h/25
                            ) .padding(.horizontal)
                            
                                .sheet(isPresented: $showOTPVerification) {
                                    OTPVerificationView(
                                        
                                        phoneNumber: "(308) 555-0121")
                                    {
                                        showOTPVerification = false
                                        navigateToLogin = true
                                    }
                                    
                                        .presentationDetents([.height(UIScreen.main.bounds.height / 2)]) // iOS 16+
                                        .presentationDragIndicator(.visible)
                                }
                            
                            
                            Spacer()
                            
                        }
                        Spacer()
                            .sheet(isPresented: $showingImagePicker) {
                                ImagePicker(image: $inputImage)
                            }
                    }
                }
                .ignoresSafeArea(.all)
                NavigationLink(destination: LoginScreen(), isActive: $navigateToLogin) {
                               EmptyView()
                           }
            }
        }
     
        .navigationBarHidden(true)

    }
}

    #Preview {
        createAccount()
    }
    
    
  
