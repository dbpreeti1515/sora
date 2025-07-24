//
//  AddressSectionView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 10/07/25.
//
import SwiftUI
import Combine
import ObjectMapper

struct AddressSectionView: View {
    // State to simulate adding/editing an address
     @State private var showingAddEditAddressSheet = false
    @Binding var addressToEdit: AddressModel?
    private let w = UIScreen.main.bounds.width
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var router: AppRouter
    @State private var cancellables = Set<AnyCancellable>()
    var body: some View {
        VStack(alignment: .leading) {
            MyMontserratText(text: "Address", fontSize: w * 0.043, color: TextStyle.Medium24.color, fontWeight: .bold , textAlign: .leading)
              

            if let address = addressToEdit {
            
                AddressCardView(address: address, editAction: {
                    if SessionManager.shared.isGuest {
                        router.navigate(to: .addaddressView(addressEdit: address, fromWare: 0))
                    } else {
                        router.navigate(to: .myAddressView(fromWare: 1))
                    }
                  
                })
            } else {
                CustomButton(title: "AddYourAddress",titleColor: AppColors.primary,backgroundColor: AppColors.buttonBgLightColor,fontWeight: .bold ,imageName:"imgLocation") {
                    if SessionManager.shared.isGuest {
                        router.navigate(to: .addaddressView(addressEdit: nil, fromWare: 0))
                    } else {
                        router.navigate(to: .myAddressView(fromWare: 1))
                    }
                }
            }
        }
        .onAppear {
            // Observe the notification when the view appears
            NotificationCenter.default.publisher(for: .address)
                       .sink { notification in
                           // Extract data from userInfo
                           if let userInfo = notification.userInfo,
                              let address = userInfo["addressJSON"] as? String {
                               let responseModel = Mapper<AddressModel>().map(JSONString: address)
                               addressToEdit = responseModel
                           } else {
                               print("Received unknown product add notification.")
                           }
                        
                }
            .store(in: &cancellables)
        }
    }
}
