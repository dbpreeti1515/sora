//
//  MyAddreseeView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//

import SwiftUI
import ObjectMapper

struct MyAddressesView: View {

   private let h = UIScreen.main.bounds.height
   private let w = UIScreen.main.bounds.width
   @StateObject private var viewModel = MyAddressViewModel()

    @EnvironmentObject var router: AppRouter
    var fromWare:Int?
    
   
    var body: some View {
          VStack(spacing: 0) {
              HeaderView(title: "myAddresses")
                 

              if viewModel.isLoading {
                  ScrollView(showsIndicators: false) {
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
                      router.navigate(to: .addaddressView(addressEdit: nil, fromWare: fromWare))
                  }
              } else if let addressModelList = viewModel.addressModel?.data, !addressModelList.isEmpty {
                  ScrollView(showsIndicators: false) {
                      LazyVStack(spacing: 15) {
                          ForEach(addressModelList, id: \.id) { address in
                              AddressCardView(address: address, editAction: {
                                  router.navigate(to: .addaddressView(addressEdit: address,fromWare: fromWare))
                              })
                              .onTapGesture {
                                  if fromWare == 1 {
                                      let JSONString = Mapper().toJSONString(address, prettyPrint: true)

                                      NotificationCenter.default.post(
                                          name: .address, // Use the descriptive name
                                          object: nil,
                                          userInfo: ["addressJSON": JSONString ?? ""] // <--- CORRECT: Wrap the string in a dictionary
                                      )
                                      router.navigateBack()
                                  }
                              }
                          }

                          Button {
                              router.navigate(to: .addaddressView(addressEdit: nil, fromWare: fromWare))
                          } label: {
                              addNewAddressButton
                          }
                          .padding(.top,  w * 0.032)
                      }
                      .padding(.horizontal, w * 0.04)
                      .padding(.top, 16)
                  }
                  
              } else {
                  NoAddressAddedView {
                      router.navigate(to: .addaddressView(addressEdit: nil, fromWare: fromWare))
                  }
              }

              Spacer()
          }
          .enableSwipeBack()
          .navigationBarTitleDisplayMode(.automatic)
          .navigationTitle("") // Hide native title
          .navigationBarBackButtonHidden(false)
         // .navigationBarBackButtonHidden()
//          .toolbar {
//              
//                   ToolbarItem(placement: .navigationBarLeading) {
//                       HStack(spacing: 0) {
//                                 Color.clear.frame(width: 0) // Preserve system space
//                                 BackButton()
//                             }
//                   }
//              
//                ToolbarItem(placement: .principal) {
//                    HeaderTitleView(title: "myAddresses")
//                    }
//               }
               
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
                             text: "addNewAddress",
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
    
    var body: some View {
          VStack {
            VStack(spacing: 16) {
              ZStack {
                Circle()
                  .fill(AppColors.buttonBgLightColor)
                  .frame(width: w * 0.171, height: w * 0.171)
                Image("imgLocation")
                  .resizable()
                  .scaledToFit()
                  .frame(width: w * 0.094, height: w * 0.094)
                  .background(AppColors.buttonBgLightColor)
                //.clipShape(Circle())
              }
              VStack(spacing: 12) {
                MyMontserratText(text: "addressEmpty",fontSize: w * 0.043, color: .black, fontWeight: .medium, textAlign: .center)
                MyMontserratText(text: "msgAddressEmpty",fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
              }.padding(.horizontal, 20)
            }
              
              Button {
                  addAddressAction()
              } label: {
                  addNewAddressButton
              }
            Spacer() // Pushes content to the center vertically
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
                              text: "addNewAddress",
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

#Preview {
   MyAddressesView()
}
