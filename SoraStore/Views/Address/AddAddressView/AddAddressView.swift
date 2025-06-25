//
//  AddAddressView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//

import SwiftUI

struct AddNewAddressView: View {
    
    var addressEdit:AddressModel?
    
    
    @State private var phoneNumber: String = ""
    @State private var countryCode: String = ""
    @EnvironmentObject var router: AppRouter

    @StateObject private var viewModel = AddAddressViewModel()
    @State private var value:CGFloat = 0
    
    let width = UIScreen.main.bounds.width
    var body: some View {
       // NavigationStack {
            VStack {
                // Header
                HeaderView(title:addressEdit?.id == nil ? "Add New Address" :  "Edit Address")

                
                ZStack {
                    ScrollView {
                        VStack(spacing: 15) {
                            RoundedTextField(placeholder: "Name", text: $viewModel.fullname)
                            PhoneNumberView(countryCode: $countryCode, mobPhoneNumber:  $phoneNumber)
                            
                            DropdownTextField(
                                selectedItem:  $viewModel.govervorateCity,
                                placeholder:   "Governorate (City)",
                                options: ["Kuwait City", "Hawally", "Salmiya", "Farwaniya"]
                            )
                            DropdownTextField(
                                selectedItem: $viewModel.area,
                                placeholder: "Area",
                                options: ["Kuwait City", "Hawally", "Salmiya", "Farwaniya"]
                            )
                            RoundedTextField(placeholder: "Block", text: $viewModel.blocks)
                            RoundedTextField(placeholder: "Street", text: $viewModel.streets)
                            RoundedTextField(placeholder: "House No", text: $viewModel.housenumber)
                            RoundedTextField(placeholder: "Any additional details", text: $viewModel.additionalDetails)
                            
                            CustomButton(title:addressEdit?.id == nil ? "Save" : "Update"  , height: width * 0.16 , fontWeight: .bold) {
                                viewModel.countryCodes = countryCode
                                viewModel.mobNumber = phoneNumber
                                Task {
                                    
                                    if addressEdit?.id == nil  {
                                        await viewModel.saveAddress()
                                        router.navigateBack()
                                    } else {
                                        await viewModel.updateAddress(addressId: "\(addressEdit?.id ?? 0)")
                                        router.navigateBack()
                                    }
                                }
                            }
                            .padding(.top, 10)
                           
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

              
                    }
                    .scrollDismissesKeyboard(.interactively)
                    
                    if viewModel.isLoading {
                        LoaderView()
                    }
                }
                
            }
            .toast(message: viewModel.errorMessage , isShowing: $viewModel.isErrorAlert)
            .onAppear(perform: {
                // update address
                if addressEdit?.id != nil {
                    viewModel.fullname = addressEdit?.name ?? ""
                    countryCode = addressEdit?.countryCode ?? ""
                    phoneNumber = addressEdit?.phoneNumber ?? ""
                    viewModel.govervorateCity = addressEdit?.city ?? ""
                    viewModel.area = addressEdit?.area ?? ""
                    viewModel.blocks = addressEdit?.block ?? ""
                    viewModel.streets = addressEdit?.street ?? ""
                    viewModel.housenumber = addressEdit?.houseNo ?? ""
                    viewModel.additionalDetails = addressEdit?.additionalDetails ?? ""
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

