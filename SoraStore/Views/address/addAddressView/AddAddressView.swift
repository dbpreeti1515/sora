//
//  AddAddressView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//

import SwiftUI

struct AddNewAddressView: View {
    @State private var name: String = "Faisal Alajmi"
    @State private var phoneNumber: String = ""
    @State private var governorate: String = ""
    @State private var area: String = ""
    @State private var block: String = ""
    @State private var houseNo: String = ""
    @State private var additionalDetails: String = ""
    @State private var selectedItem:String = ""
    @State private var value:CGFloat = 0
    let width = UIScreen.main.bounds.width
    var body: some View {
       // NavigationStack {
            VStack {
                // Header
                HeaderView(title: "Add New Address")

                ScrollView {
                    VStack(spacing: 15) {
                        RoundedTextField(placeholder: "Name", text: $name)
                        RoundedTextField(placeholder: "Phone number", text: $phoneNumber)

                        DropdownTextField(
                            selectedItem: $selectedItem,
                            placeholder:     "Governorate (City)",
                            options: ["Kuwait City", "Hawally", "Salmiya", "Farwaniya"]
                        )
                        DropdownTextField(
                            selectedItem: $selectedItem,
                            placeholder: "Area",
                            options: ["Kuwait City", "Hawally", "Salmiya", "Farwaniya"]
                        )
                        RoundedTextField(placeholder: "Block", text: $block)
                        RoundedTextField(placeholder: "House No", text: $houseNo)
                        RoundedTextField(placeholder: "Any additional details", text: $additionalDetails)
                        
                        CustomButton(title: "Save" , height: width * 0.16 ) {
                      
                        
                                
                        }
                        .padding(.top, 10)
                       
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

          
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .background(Color.white)
            .edgesIgnoringSafeArea(.bottom)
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

