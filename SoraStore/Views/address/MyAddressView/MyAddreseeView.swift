//
//  MyAddreseeView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//

import SwiftUI

struct MyAddressesView: View {
   @Environment(\.presentationMode) var presentationMode
   private let h = UIScreen.main.bounds.height
   private let w = UIScreen.main.bounds.width
    @State private var isActive = false
   struct Address: Identifiable {
       let id = UUID()
       let name: String
       let address: String
       let phone: String
   }
   
   let addresses = [
       Address(name: "Leslie Alexander", address: "1234 Palm Street, Apartment 5B, Downtown Kuwait, 13001", phone: "+965 9876 5432"),
       Address(name: "Michael Thompson", address: "4321 Ocean Drive, Floor 3, Hawally, Kuwait, 15002", phone: "+965 9765 4321"),
       Address(name: "Sophia Martinez", address: "7890 Pearl Tower, Apartment 21A, Fahaheel, Kuwait, 30010", phone: "+965 9543 6789"),
     
   ]
   
   var body: some View {
      // NavigationStack {
           VStack {
               HeaderView(title: "My Addresses")
               ScrollView {
                            VStack(spacing: 15) {
                                ForEach(addresses) { address in
                                   // AddressCard(address: address)
                                    AddressCardView(address: address)
                                }
                               
                            }
                            .padding(.horizontal, w * 0.04)
                   NavigationLink {
                       AddNewAddressView()
                   } label: {
                       addNewAddressButton
                   }

                 
               } .scrollDisabled(true)
               
               Spacer()
             
           }
      
        
      // }
      // .background(Color.white.edgesIgnoringSafeArea(.all))
       .toolbar(.hidden, for: .navigationBar) // ✅ Hides nav bar in iOS 16+
       .navigationBarBackButtonHidden(true) // ✅ Optional: Hide back button
       
     
   }
   
   private var headerView: some View {
       ZStack {
           MyMontserratText(
               text: "My Addresses",
               fontSize: w * 0.05,
               fontWeight: .bold,
               textAlign: .center
           )
           
           HStack {
               Button(action: { presentationMode.wrappedValue.dismiss() }) {
                   Image(systemName: "arrow.left")
                       .foregroundColor(.black)
                       .font(.title3)
                       .padding(w * 0.03)
                       .background(Color.gray.opacity(0.15))
                       .clipShape(Circle())
               }
               Spacer()
           }
       }
   }
   
   private var addNewAddressButton: some View {
//       Button(action: {
//           print("Add new address tapped")
//           isActive = true
//       }) {
           HStack(alignment: .center, spacing: 8) {
               Image(systemName: "plus")
                             .font(.system(size: w * 0.045, weight: .bold))
                             .foregroundColor(Color.brown)
                             .font(.system(size: w * 0.04, weight: .bold))
                             .foregroundColor(AppColors.primary)
                             .frame(width: w * 0.06, height: w * 0.06)
                             .clipShape(Circle())
                             //.background(Color.brown.opacity(0.3))
                             //.clipShape(Circle())
                         
                         MyMontserratText(
                             text: "Add new address",
                             fontSize: w * 0.04,
                             color: AppColors.primary,
                             fontWeight: .bold
                         )
           }
           .frame(maxWidth: .infinity, alignment: .center)  // Center content horizontally
           .padding(.vertical, h * 0.023)
           .padding(.horizontal, w * 0.06)
           .background(AppColors.secondary.opacity(0.1))
           .cornerRadius(20)
           .frame(maxWidth: .infinity)  // Make button fill full width
           .padding()
      // }
   }

}

struct AddressCard: View {
   let address: MyAddressesView.Address
   private let h = UIScreen.main.bounds.height
   private let w = UIScreen.main.bounds.width
   
   var body: some View {
       VStack(alignment: .leading, spacing: 8) {
           MyMontserratText(
               text: address.name,
               fontSize: w * 0.042,
               fontWeight: .bold,
               maxLines: 1, isItalic: true
           )
           
           HStack(alignment: .top, spacing: 8) {
               Image(systemName: "mappin.circle.fill")
                   .foregroundColor(Color.blue)
                   .font(.system(size: w * 0.04))
                   .padding(.top, 2)
               
               MyMontserratText(
                   text: address.address,
                   fontSize: w * 0.036,
                   fontWeight: .medium,
                   isItalic: true
               )
               .fixedSize(horizontal: false, vertical: true)
           }
           
           HStack(spacing: 8) {
               Image(systemName: "phone.fill")
                   .foregroundColor(Color.green)
                   .font(.system(size: w * 0.038))
               
               MyMontserratText(
                   text: address.phone,
                   fontSize: w * 0.036,
                   fontWeight: .medium,
                   isItalic: true
               )
               
               Spacer()
               
               Button(action: {
                   print("Edit tapped for \(address.name)")
               }) {
                   Image(systemName: "pencil")
                       .foregroundColor(Color.green.opacity(0.7))
                       .padding(8)
                       .background(Color.green.opacity(0.15))
                       .clipShape(RoundedRectangle(cornerRadius: 8))
               }
               
               Button(action: {
                   print("Delete tapped for \(address.name)")
               }) {
                   Image(systemName: "trash")
                       .foregroundColor(Color.red.opacity(0.7))
                       .padding(8)
                       .background(Color.red.opacity(0.15))
                       .clipShape(RoundedRectangle(cornerRadius: 8))
               }
           }
       }
       .padding()
       .background(Color.white)
       .cornerRadius(16)
       .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 3)
   }
}


struct AddressCardView: View {
   let address: MyAddressesView.Address
   private let h = UIScreen.main.bounds.height
   private let w = UIScreen.main.bounds.width
   var body: some View {
       VStack(alignment: .leading, spacing: 10) {
           HStack () {
              
               MyMontserratText(
                   text: address.name,
                   fontSize: w * 0.042,
                   fontWeight: .bold
               )
               Spacer()
               NavigationLink {
                   AddNewAddressView()
               } label: {
                   Image("imgEditAddress")
                       .padding(10)
                       .background(AppColors.primary.opacity(0.15))
                       .clipShape(Circle())
               }
           }

           HStack(alignment: .top, spacing: 8) {
               Image("imgLocation")
                   .scaledToFit()
                   .aspectRatio(contentMode: .fill)
                   .frame(width: w * 0.05 , height: w * 0.05)
               VStack(alignment: .leading, spacing: 2) {
                   MyMontserratText(
                       text: "House 12, Street 4, Block 5",
                       fontSize: w * 0.034,
                       fontWeight: .medium
                   )
                   MyMontserratText(
                       text: "Jabriya, Hawally",
                       fontSize: w * 0.034,
                       fontWeight: .medium
                   )
                   MyMontserratText(
                       text: "Kuwait",
                       fontSize: w * 0.034,
                       fontWeight: .medium
                   )
               }
           }

           HStack(spacing: 8) {
               Image(systemName: "phone")
                   .scaledToFit()
                   .aspectRatio(contentMode: .fill)
                   .frame(width: w * 0.05 , height: w * 0.05)
                   .foregroundColor(AppColors.primary)
               MyMontserratText(
                   text: "+91 88279 04764",
                   fontSize: w * 0.034,
                   fontWeight: .medium
               )
           }
       }
       .padding()
       .background(Color.white)
       .cornerRadius(16)
       .overlay(
           RoundedRectangle(cornerRadius: 16)
               .stroke(Color(.systemGray5), lineWidth: 1)
       )
   }
}

#Preview {
   MyAddressesView()
}
