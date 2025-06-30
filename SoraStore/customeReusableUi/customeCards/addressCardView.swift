//
//  addressCardView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//
import SwiftUI

struct AddressCardView: View {
    var address: AddressModel?
   private let h = UIScreen.main.bounds.height
   private let w = UIScreen.main.bounds.width
    var editAction: () -> Void

   var body: some View {
       VStack(alignment: .leading, spacing: 10) {
           HStack () {
              
               MyMontserratText(
                text: address?.name ?? "",
                   fontSize: w * 0.042,
                   fontWeight: .bold
               )
               Spacer()
               Button {
                   editAction()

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
                    text: "House \(address?.house_no ?? ""), Street \(address?.street ?? ""), Block \(address?.block ?? "")",
                       fontSize: w * 0.034,
                       fontWeight: .medium
                   )
                   MyMontserratText(
                    text: address?.area ?? "",
                       fontSize: w * 0.034,
                       fontWeight: .medium
                   )
                   MyMontserratText(
                    text: address?.city ?? "",
                       fontSize: w * 0.034,
                       fontWeight: .medium
                   )
                   MyMontserratText(
                    text: address?.additional_details ?? "",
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
                text: "\(address?.country_code ?? "") \(address?.phone_number ?? "")",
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


struct AddressShimmerView: View {
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        VStack {
            // Shimmer Effect for Name
            HStack {
                ShimmerView().frame(width:  w * 0.5, height: 20)
                Spacer()
                ShimmerView().frame(width:  30, height: 30)
                    .clipShape(Circle())
            }
            
            // Shimmer Effect for Address and Phone Number
            VStack(spacing: 8) {
                ShimmerView().frame(width: w * 0.7, height: 15)
                ShimmerView().frame(width: w * 0.7, height: 15)
                ShimmerView().frame(width: w * 0.5, height: 15)
            }
            
            ShimmerView().frame(width: w * 0.5, height: 15)
                .padding(.top, 8)
        }
        .padding()
    }
}
