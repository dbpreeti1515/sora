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
             // Spacer()
              if SessionManager.shared.isLoggedIn {
                  if !viewModel.errorMessage.isEmpty {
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
                      
                  } else if let addressModelList = viewModel.addressModel?.data, addressModelList.isEmpty {
                      NoAddressAddedView {
                          router.navigate(to: .addaddressView(addressEdit: nil, fromWare: fromWare))
                      }
                  }
              } else if SessionManager.shared.isGuest {
                  ScrollView(showsIndicators: false)  {
                      LoginRequiredView {
                          router.navigate(to: .changeAccount)
                      }
                  }
              }
              
              Spacer()
          }
          .enableSwipeBack()
          .navigationBarTitleDisplayMode(.automatic)
          .navigationTitle("") // Hide native title
          .navigationBarBackButtonHidden(false)
         .toolbar(.hidden, for: .navigationBar)
          .background(Color.white.ignoresSafeArea()) // ✅ Extend background safely
          .noInternetOverlay(onRetry: {
              try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
                 if NetworkMonitor.shared.isConnected {
                     // maybe refresh your API or UI here
                     if SessionManager.shared.isLoggedIn {
                         Task {
                             await viewModel.fetchMyAddressList()
                         }
                     }
                 }
          })
          .refreshable {
              if SessionManager.shared.isLoggedIn {
                  Task {
                      await viewModel.fetchMyAddressList()
                  }
              }
          }
          .onAppear {
              if SessionManager.shared.isLoggedIn {
                  Task {
                      await viewModel.fetchMyAddressList()
                  }
              }
              
          }
      }
   
   
    var addNewAddressButton: some View {
           HStack(alignment: .center, spacing: 8) {
               Image("imgAddAddress")
                             .font(.system(size: w * 0.045, weight: .bold))
                             //.foregroundColor(Color.brown)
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
    
    // Animation states
    @State private var showIcon = false
    @State private var showText = false
    @State private var showButton = false
    @State private var buttonScale = 1.0
    
    // Jumping and enhanced animation states
    @State private var jump = false
    @State private var shake = false
    @State private var rotate = false
    @State private var scaleEffectValue: CGFloat = 1.0
    
    // Move and jump state definitions
    @State private var moveRight = false  // Controls movement of the person (left to right)
    @State private var moveY = false      // Controls the vertical "wake up" bounce

    var body: some View {
        VStack {
            VStack(spacing: 16) {
                ZStack {
                    // Circle background (for the highway or road)
                    Circle()
                        .fill(AppColors.buttonBgLightColor)
                        .frame(width: w * 0.171, height: w * 0.171)
                        .overlay(
                            Image("imgLocation") // Replace with your image
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.094, height: w * 0.094)  // Adjust the size of the person icon
                                .scaleEffect(scaleEffectValue)  // Scale for wake-up effect
                                .rotationEffect(.degrees(rotate ? 15 : 0))  // Rotate for added dynamics
                                .offset(y: moveY ? -15 : 0) // Vertical offset for the "jumping" effect
                                .opacity(shake ? 0.8 : 1.0)  // Opacity change for the shake effect
                                .animation(
                                    Animation.easeInOut(duration: 0.9)
                                        .repeatForever(autoreverses: true), value: jump
                                )
                                .animation(
                                    Animation.easeInOut(duration: 0.5)
                                        .repeatForever(autoreverses: true), value: shake
                                )
                                .animation(
                                    Animation.easeInOut(duration: 1.0)
                                        .repeatForever(autoreverses: false), value: rotate
                                )
                        )
                }
                .opacity(showIcon ? 1 : 0)
                .scaleEffect(showIcon ? 1 : 0.5)
                .animation(.easeIn(duration: 0.8), value: showIcon)
                
                VStack(spacing: 12) {
                    MyMontserratText(text: "addressEmpty", fontSize: w * 0.043, color: .black, fontWeight: .medium, textAlign: .center)
                        .opacity(showText ? 1 : 0)
                        .animation(.easeIn(duration: 0.8).delay(0.3), value: showText)
                    
                    MyMontserratText(text: "msgAddressEmpty", fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
                        .opacity(showText ? 1 : 0)
                        .animation(.easeIn(duration: 0.8).delay(0.5), value: showText)
                }
                .padding(.horizontal, 20)
            }
            
            Button {
                addAddressAction()
            } label: {
                addNewAddressButton
            }
            .opacity(showButton ? 1 : 0)
            .animation(.easeIn(duration: 0.8).delay(0.7), value: showButton)
            .padding(.top, 30)
            Spacer() // Pushes content to the center vertically
        }
        .onAppear {
            // Triggering animations sequentially when the view appears
            withAnimation(.easeIn(duration: 0.8).delay(0.2)) {
                showIcon = true
            }
            withAnimation(.easeIn(duration: 0.8).delay(0.4)) {
                showText = true
            }
            withAnimation(.easeIn(duration: 0.8).delay(0.6)) {
                showButton = true
            }

            // Start the jumping animation when the view appears
            jump = true

            // Start the shaking animation (for extra dynamics)
            shake.toggle()
            rotate.toggle()

            // Increase scale effect for more noticeable "wake-up"
            withAnimation(Animation.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                scaleEffectValue = 1.1
            }

            // Start moving the location pin across the highway with slower speed (8 seconds for a complete cycle)
            withAnimation(Animation.easeInOut(duration: 8).repeatForever(autoreverses: false)) {
                moveRight.toggle()
            }

            // Add vertical "wake-up" bounce with a subtle effect
            withAnimation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                moveY.toggle()
            }
        }
    }

    var addNewAddressButton: some View {
        HStack(alignment: .center, spacing: 8) {
            Image("imgAddAddress")
                .font(.system(size: w * 0.045, weight: .bold))
               // .foregroundColor(Color.brown)
                .frame(width: w * 0.06, height: w * 0.06)
                .clipShape(Circle())
            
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
        .padding()
    }
}


struct NoAddressAddedView_Previews: PreviewProvider {
    static var previews: some View {
        NoAddressAddedView(addAddressAction: {})
    }
}




#Preview {
   MyAddressesView()
}
