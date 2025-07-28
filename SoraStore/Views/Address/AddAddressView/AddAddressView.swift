//
//  AddAddressView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//

import SwiftUI
import ObjectMapper

struct AddNewAddressView: View {
    
     var addressEdit:AddressModel?
     var fromWare:Int?
    @State private var phoneNumber: String = ""
    @State private var countryCode: String = "+966"
    @EnvironmentObject var router: AppRouter

    @StateObject private var viewModel = AddAddressViewModel()
    @State private var value:CGFloat = 0
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    
    let width = UIScreen.main.bounds.width
    var body: some View {
       // NavigationStack {
            VStack {
                // Header
                HeaderView(title:addressEdit?.id == nil ? "addNewAddress" :  "editAddress")
                
                
                ZStack {
                    ScrollView {
                        VStack(spacing: 12) {
                            
                            InputField(icon: "Name",
                                       placeholder: "Full Name",
                                       fieldType: .fullName,
                                       text: $viewModel.fullname,
                                       validationMessage: $viewModel.validationMessage,
                                       validationField:  $viewModel.validationField)
                            
                                PhoneNumberView(countryCode: $countryCode,
                                                fieldType: .phoneNumber,
                                            mobPhoneNumber:  $phoneNumber,
                                            validationMessage:  $viewModel.validationMessage,
                                            validationField: $viewModel.validationField
                                    )
                            
                            DropdownTextField(
                                selectedItem:  $viewModel.govervorateCity,
                                placeholder:  "governoratecity",
                                options: viewModel.cityList ?? [""],
                                validationMessage: $viewModel.validationMessage,
                                validationField:  $viewModel.validationField,
                                fieldType: .govervorateCity
                                
                            )
                         
                            InputField(icon: "", placeholder: "area", fieldType: .area, text: $viewModel.area, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                       
                            InputField(icon: "", placeholder: "block", fieldType: .blocks, text: $viewModel.blocks, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                            
                            InputField(icon: "", placeholder: "street", fieldType: .streets, text: $viewModel.streets, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                            
                            InputField(icon: "", placeholder: "houseNo", fieldType: .housenumber, text: $viewModel.housenumber, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                            
                            InputField(icon: "", placeholder: "anyAdditionalDetails", fieldType: .additionalDetails, text: $viewModel.additionalDetails, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                   
                            
                            CustomButton(title:addressEdit?.id == nil ? "Save" : "update"  , height: width * 0.16 , fontWeight: .bold) {
                                viewModel.countryCodes = countryCode
                                viewModel.mobNumber = phoneNumber
                                ValidationManager.shared.hideKeyboard()
                                viewModel.isLoading = true
                                overlayOpacity = 0.8
                                
                                
                                Task {
                                    viewModel.isErrorAlert = false
                                    guard viewModel.validateFields() else {
                                        viewModel.isErrorAlert = true
                                            return // Do not proceed if validation fails
                                    }
                                    
                                    if SessionManager.shared.isGuest {
                                     
                                        var addressParams = [String:Any]()
                                        addressParams["id"] = 0
                                        addressParams["name"] = viewModel.fullname
                                        addressParams["country_code"] = countryCode
                                        addressParams["phone_number"] = phoneNumber
                                        addressParams["city"] = viewModel.govervorateCity
                                        addressParams["area"] = viewModel.area
                                        addressParams["block"] = viewModel.blocks
                                        addressParams["street"] = viewModel.streets
                                        addressParams["house_no"] = viewModel.housenumber
                                        addressParams["additional_details"] = viewModel.additionalDetails
                              
                                         let JSONString = addressParams.toJSONString()
                                            NotificationCenter.default.post(
                                                name: .address, // Use the descriptive name
                                                object: nil,
                                                userInfo: ["addressJSON": JSONString ?? ""] // <--- CORRECT: Wrap the string in a dictionary
                                            )
                                            router.navigateBack()
                                      
                                    } else {
                                        
                                        if fromWare == 1 {
                                            var addressParams = [String:Any]()
                                            addressParams["id"] = 0
                                            addressParams["name"] = viewModel.fullname
                                            addressParams["country_code"] = countryCode
                                            addressParams["phone_number"] = phoneNumber
                                            addressParams["city"] = viewModel.govervorateCity
                                            addressParams["area"] = viewModel.area
                                            addressParams["block"] = viewModel.blocks
                                            addressParams["street"] = viewModel.streets
                                            addressParams["house_no"] = viewModel.housenumber
                                            addressParams["additional_details"] = viewModel.additionalDetails
                                  
                                             let JSONString = addressParams.toJSONString()

                                            NotificationCenter.default.post(
                                                name: .address, // Use the descriptive name
                                                object: nil,
                                                userInfo: ["addressJSON": JSONString ?? ""] // <--- CORRECT: Wrap the string in a dictionary
                                            )
                                            if addressEdit?.id == nil  {
                                                await viewModel.saveAddress { status, response in
                                                    if status {
                                                        var addressParams = [String:Any]()
                                                        addressParams["id"] = response?.data?.addressId
                                                        addressParams["name"] = viewModel.fullname
                                                        addressParams["country_code"] = countryCode
                                                        addressParams["phone_number"] = phoneNumber
                                                        addressParams["city"] = viewModel.govervorateCity
                                                        addressParams["area"] = viewModel.area
                                                        addressParams["block"] = viewModel.blocks
                                                        addressParams["street"] = viewModel.streets
                                                        addressParams["house_no"] = viewModel.housenumber
                                                        addressParams["additional_details"] = viewModel.additionalDetails
                                              
                                                         let JSONString = addressParams.toJSONString()

                                                        NotificationCenter.default.post(
                                                            name: .address, // Use the descriptive name
                                                            object: nil,
                                                            userInfo: ["addressJSON": JSONString ?? ""] // <--- CORRECT: Wrap the string in a dictionary
                                                        )
                                                    }
                                                }
                                            } else {
                                                await viewModel.updateAddress(addressId: "\(addressEdit?.id ?? 0)") { status in
                                                    if status {
                                                       // router.navigateBack()
                                                    }
                                                }
                                            }
                                            
                                            router.navigationNumberOfBack(index: 2)
                                            
                                        } else {
                                            if addressEdit?.id == nil  {
                                                await viewModel.saveAddress { status,response  in
                                                    if status {
                                                        router.navigateBack()
                                                    }
                                                }
                                            } else {
                                                await viewModel.updateAddress(addressId: "\(addressEdit?.id ?? 0)") { status in
                                                    if status {
                                                        router.navigateBack()
                                                    }
                                                }
                                            }
                                        }
                                        
                                     
                                    }
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                                        withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                                            overlayOpacity = 0.0 // Start the fade-out animation
                                        }

                                        // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                                        // This duration should match or be slightly longer than the 'withAnimation' duration.
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                                            viewModel.isLoading = false // Remove the loader entirely
                                        }
                                    }
                                }
                            }
                            .padding(.top, 10)
                           
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

              
                    }
                    .scrollDismissesKeyboard(.interactively)
//                    if viewModel.isLoading {
//                        Color.white
//                            .ignoresSafeArea()
//                            .opacity(overlayOpacity) // Apply opacity to the entire overlay
//                            .overlay(
//                                VStack {
//                                    LottieView1("loading_animation")
//                                        .frame(width: 180, height: 180) .transition(.opacity) // This transition applies when 'newLoader' changes
//                                       
//                                }
//                            )
//                            .transition(.opacity) // This transition applies when 'newLoader' changes
//                            .zIndex(1)
//                    }
                    
                }
                
            }
            .enableSwipeBack()
           // .toast(message: viewModel.errorMessage , isShowing: $viewModel.isErrorAlert)
            .onAppear(perform: {
                // update address
                if addressEdit?.id != nil {
                    viewModel.fullname = addressEdit?.name ?? ""
                    countryCode = addressEdit?.country_code ?? ""
                    phoneNumber = addressEdit?.phone_number ?? ""
                    viewModel.govervorateCity = addressEdit?.city ?? ""
                    viewModel.area = addressEdit?.area ?? ""
                    viewModel.blocks = addressEdit?.block ?? ""
                    viewModel.streets = addressEdit?.street ?? ""
                    viewModel.housenumber = addressEdit?.house_no ?? ""
                    viewModel.additionalDetails = addressEdit?.additional_details ?? ""
                }
                Task {
                    await viewModel.getcities()
                }
            })
            .background(Color.white)
            //.edgesIgnoringSafeArea(.bottom)
          //  .toolbar(.hidden, for: .navigationBar) // ✅ Hides nav bar in iOS 16+
           .navigationBarBackButtonHidden(true) // ✅ Optional: Hide back button
         
       // }
        
      
    }
}

struct AddNewAddressView_Previews: PreviewProvider {
    static var previews: some View {
        AddNewAddressView()
    }
}

