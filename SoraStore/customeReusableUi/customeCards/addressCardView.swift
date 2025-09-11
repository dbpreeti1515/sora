//
//  addressCardView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//
import SwiftUI

struct AddressCardView: View {
    var address: AddressModel?
    var editAction: () -> Void
    @State private var houseNo = "House"
    @State private var street = "Street"
    @State private var block = "Block"
    

   var body: some View {
       VStack(alignment: .leading, spacing: 10) {
           HStack () {
              
               MyMontserratText(
                text: address?.name ?? "",
                   fontSize:  w * 0.0374,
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
           //, \(block) \(address?.block ?? "")"
           HStack(alignment: .top, spacing: 8) {
               Image("imgLocation")
                   .scaledToFit()
                   .aspectRatio(contentMode: .fill)
                   .frame(width: w * 0.05 , height: w * 0.05)
               VStack(alignment: .leading, spacing: 2) {
                   MyMontserratText(
                    text: "\(houseNo) \(address?.house_no ?? ""), \(street) \(address?.street ?? ""), \(block) \(address?.block ?? "")",
                    fontSize: w * 0.0374,
                    color: AppColors.threeText,
                    fontWeight: .regular
                   )
                   MyMontserratText(
                    text: address?.area ?? "",
                    fontSize: w * 0.0374,
                    color: AppColors.threeText,
                    fontWeight: .regular
                   )
                   MyMontserratText(
                    text: address?.city ?? "",
                    fontSize: w * 0.0374,
                    color: AppColors.threeText,
                    fontWeight: .regular
                   )
                   MyMontserratText(
                    text: address?.additional_details ?? "",
                    fontSize: w * 0.0374,
                    color: AppColors.threeText,
                    fontWeight: .regular
                   )
               }
           }
           .onAppear {
               houseNo = Bundle.localizedString(forKey: "houseNo")
               street = Bundle.localizedString(forKey: "street")
               block = Bundle.localizedString(forKey: "block")
           }

           HStack(spacing: 8) {
               Image("phone")
                   .scaledToFit()
                   .aspectRatio(contentMode: .fill)
                   .frame(width: w * 0.05 , height: w * 0.05)
                   .foregroundColor(AppColors.primary)
               MyMontserratText(
                text: "\(address?.country_code ?? "") \(address?.phone_number ?? "")",
                fontSize: w * 0.0374,
                color: AppColors.threeText,
                fontWeight: .regular
               )
           }
       }
       .padding(w * 0.0427)
       .background(Color.white)
       .cornerRadius(w * 0.0427)
       .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 1)
       .overlay {
           RoundedRectangle(cornerRadius: w * 0.0427)
               .stroke(AppColors.cartBorderColor, lineWidth: 1)
              
       }
   }
}


struct AddressShimmerView: View {
    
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
