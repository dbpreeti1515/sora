//
//  addressCardView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//
import SwiftUI

struct AddressCardView: View {
   let address: MyAddressesView.Address
   private let h = UIScreen.main.bounds.height
   private let w = UIScreen.main.bounds.width
    var editAction: () -> Void

   var body: some View {
       VStack(alignment: .leading, spacing: 10) {
           HStack () {
              
               MyMontserratText(
                   text: address.name,
                   fontSize: w * 0.0374,
                   color: .black,
                   fontWeight: .bold
               )
               Spacer()
               Button {
                   editAction()

               } label: {
                   Image("imgEditAddress")
                       .padding(10)
                       .background(AppColors.primary.opacity(0.05))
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
                       fontSize: w * 0.0374,
                       color: AppColors.threeText,
                       fontWeight: .regular
                   )
                   MyMontserratText(
                       text: "Jabriya, Hawally",
                       fontSize: w * 0.0374,
                       color: AppColors.threeText,
                       fontWeight: .regular
                   )
                   MyMontserratText(
                       text: "Kuwait",
                       fontSize: w * 0.0374,
                       color: AppColors.threeText,
                       fontWeight: .regular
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
                   fontSize: w * 0.0374,
                   color: AppColors.threeText,
                   fontWeight: .regular
               )
           }
       }
       .padding(16)
       .background(Color.white)
       .cornerRadius(16)
       .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 1)
       .overlay {
           RoundedRectangle(cornerRadius: 16)
               .stroke(AppColors.cartBorderColor, lineWidth: 1)
              
       }
   }
}
