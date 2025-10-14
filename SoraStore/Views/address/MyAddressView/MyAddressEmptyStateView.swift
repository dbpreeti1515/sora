//
//  MyOrderEmptyStateView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 04/07/25.
//

import SwiftUI
// MARK: - Main FavoriteEmptyStateView
struct MyAddressEmptyStateView: View {
  // Assuming you have an AppRouter or similar for navigation
  var w = UIScreen.main.bounds.size.width
  var body: some View {
    NavigationView {
      VStack {
        VStack {
          HeaderView(title: "My Address")
          VStack(spacing: 16) {
            ZStack {
              Circle()
                .fill(AppColors.buttonBgLightColor)
                .frame(width: w * 0.171, height: w * 0.171)
              Image("locationn")
                .resizable()
                .scaledToFit()
                .frame(width: w * 0.094, height: w * 0.094)
                .background(AppColors.buttonBgLightColor)
              //.clipShape(Circle())
            }
            VStack(spacing: 12) {
              MyMontserratText(text: "You don't have any address yet",fontSize: w * 0.043, color: .black, fontWeight: .medium, textAlign: .center)
              MyMontserratText(text: "Your address helps us deliver your order",fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
            }.padding(.horizontal, 20)
          }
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
          .frame(maxWidth: .infinity, alignment: .center) // Center content horizontally
          .padding(.vertical, h * 0.023)
          .padding(.horizontal, w * 0.06)
          .background(AppColors.secondary.opacity(0.1))
          .cornerRadius(20)
          .frame(maxWidth: .infinity) // Make button fill full width
          .padding()
          Spacer() // Pushes content to the center vertically
        }
      }
    }
      .navigationBarHidden(true) // Hide the default NavigationView bar
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.white.ignoresSafeArea()) // White background for the entire screen
  }
}
// MARK: - Previews
struct MyAddressEmptyStateView_Previews: PreviewProvider {
  static var previews: some View {
    // Provide a dummy AppRouter if you're using it, or remove .environmentObject
    MyOrderEmptyStateView()
  }
}
