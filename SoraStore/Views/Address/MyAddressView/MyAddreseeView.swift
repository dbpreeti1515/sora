//
//  MyAddreseeView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//

import SwiftUI

struct MyAddressesView: View {

   private let h = UIScreen.main.bounds.height
   private let w = UIScreen.main.bounds.width
   @StateObject private var viewModel = MyAddressViewModel()

    @EnvironmentObject var router: AppRouter
    
    // The completion handler property
    var completionHandler: ((AddressModel?) -> Void)?
    
 
   
    var body: some View {
          VStack(spacing: 0) {
              HeaderView(title: "My Addresses")
                 

              if viewModel.isLoading {
                  ScrollView {
                      LazyVStack(spacing: 16) {
                          ForEach(0..<6, id: \.self) { _ in
                              AddressShimmerView()
                          }
                      }
                      .padding(.horizontal, w * 0.04)
                      .padding(.top, 16)
                  }
              } else if !viewModel.errorMessage.isEmpty {
                  NoAddressAddedView {
                      router.navigate(to: .addaddressView(addressEdit: nil))
                  }
              } else if let addressModelList = viewModel.addressModel?.data, !addressModelList.isEmpty {
                  ScrollView {
                      LazyVStack(spacing: 15) {
                          ForEach(addressModelList, id: \.id) { address in
                              
                              AddressCardView(address: address, editAction: {
                                  router.navigate(to: .addaddressView(addressEdit: address))
                              })
                              .onTapGesture {
                                  completionHandler?(address)
                              }
                          }

                          Button {
                              router.navigate(to: .addaddressView(addressEdit: nil))
                          } label: {
                              addNewAddressButton
                          }
                          .padding(.top, 24)
                      }
                      .padding(.horizontal, w * 0.04)
                      .padding(.top, 16)
                  }
              } else {
                  NoAddressAddedView {
                      router.navigate(to: .addaddressView(addressEdit: nil))
                  }
              }

              Spacer()
          }
          .navigationBarBackButtonHidden(true)
          .toolbar(.hidden, for: .navigationBar)
          .background(Color.white.ignoresSafeArea()) // ✅ Extend background safely
          .refreshable {
              Task {
                  await viewModel.fetchMyAddressList()
              }
          }
          .onAppear {
              Task {
                  await viewModel.fetchMyAddressList()
              }
          }
      }
   

   
    var addNewAddressButton: some View {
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

struct NoAddressAddedView: View {
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var addAddressAction: () -> Void
    
    // Animation states
    @State private var showIcon = false
    @State private var showText = false
    @State private var showButton = false
    @State private var buttonScale = 1.0
    
    var body: some View {
        VStack(spacing: 20) {
            // Icon for no address added with animation
            Image(systemName: "exclamationmark.triangle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray)
                .opacity(showIcon ? 1 : 0)
                .scaleEffect(showIcon ? 1 : 0.5)
                .animation(.easeIn(duration: 0.8), value: showIcon)
            
            // Message indicating no address is added with animation
            Text("No Address Added")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.gray)
                .opacity(showText ? 1 : 0)
                .animation(.easeIn(duration: 0.8).delay(0.3), value: showText)
            
            Text("Please add your address to proceed.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .opacity(showText ? 1 : 0)
                .animation(.easeIn(duration: 0.8).delay(0.5), value: showText)
            
            // Button to add address with scale effect on press
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6, blendDuration: 0.4)) {
                    addAddressAction()
                    buttonScale = 0.9 // Scale down when pressed
                }
            }) {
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
            }
            .opacity(showButton ? 1 : 0)
            .animation(.easeIn(duration: 0.8).delay(0.7), value: showButton)
            .padding(.top, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
//        .cornerRadius(16)
//        .shadow(radius: 10)
        .padding()
        .onAppear {
            // Triggering animations sequentially when the view appears
          //  withAnimation(.easeIn(duration: 0.8).delay(0.2)) {
                showIcon = true
            //}
           // withAnimation(.easeIn(duration: 0.8).delay(0.4)) {
                showText = true
           // }
           // withAnimation(.easeIn(duration: 0.8).delay(0.6)) {
                showButton = true
           // }
        }
    }
}

#Preview {
   MyAddressesView()
}
