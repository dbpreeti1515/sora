
import SwiftUI

struct AddNewAddressView: View {
    
    var addressEdit:String?
    
    
    @State private var phoneNumber: String = ""
    @State private var countryCode: String = "+966"
    @EnvironmentObject var router: AppRouter

    @StateObject private var viewModel = AddAddressViewModel()
    @State private var value:CGFloat = 0
    
    let width = UIScreen.main.bounds.width
    var body: some View {
       // NavigationStack {
            VStack {
                // Header
                HeaderView(title:addressEdit == nil ? "Add New Address" :  "Edit Address")

                
                ZStack {
                    ScrollView {
                        VStack(spacing: 12) {
                            
                            InputField(icon: "Name", placeholder: "Name", fieldType: .fullName, text: $viewModel.fullname, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                            
                                PhoneNumberView(countryCode: $countryCode,
                                                fieldType: .phoneNumber,
                                            mobPhoneNumber:  $phoneNumber,
                                            validationMessage:  $viewModel.validationMessage,
                                            validationField: $viewModel.validationField
                                    )
                            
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
                       
                            InputField(icon: "", placeholder: "Block", fieldType: .blocks, text: $viewModel.blocks, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                            
                            InputField(icon: "", placeholder: "Street", fieldType: .streets, text: $viewModel.streets, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                            
                            InputField(icon: "", placeholder: "House No", fieldType: .housenumber, text: $viewModel.housenumber, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                            
                            InputField(icon: "", placeholder: "Any additional details", fieldType: .additionalDetails, text: $viewModel.additionalDetails, validationMessage: $viewModel.validationMessage, validationField:  $viewModel.validationField)
                   
                            
                            CustomButton(title:addressEdit == nil ? "Save" : "Update"  , height: width * 0.16 , fontWeight: .bold) {
                                viewModel.countryCodes = countryCode
                                viewModel.mobNumber = phoneNumber
                                Task {
                                    
                                    router.navigateBack()
                                }
                            }
                            .padding(.top, 10)
                           
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

              
                    }
                    .scrollDismissesKeyboard(.interactively)
                    
                }
                
            }
           // .toast(message: viewModel.errorMessage , isShowing: $viewModel.isErrorAlert)
            .onAppear(perform: {
                // update address
             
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

