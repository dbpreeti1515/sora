//
//  CartMenu.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/08/25.
//

import SwiftUI
import Combine

struct CartMenu: View {
    var iconColor:Color = AppColors.primary
    
    @ObservedObject var bottomValueUpdate: BottomViewModel
    @Binding var offsetY: CGFloat
    
    
    var body: some View {
        
        ZStack(alignment: .topTrailing) {
            Image("cart")
                .resizable()
                .scaledToFill()
                .clipped()
                .padding(w * 0.02)
                .foregroundStyle(iconColor)
                .background(AppColors.primary.opacity(0.05))
                .frame(width: w * 0.11, height: w * 0.11)
                .clipShape(Circle())
            // Cart Item Count Badge
              if bottomValueUpdate.cartItemCount > 0 {
                  Text("\(bottomValueUpdate.cartItemCount)")
                      .font(localizationManager.currentLanguage == "ar" ?
                            .custom("Rubik", size: w * 0.0214) :
                            .custom("Montserrat", size: w * 0.0214))
                      .fontWeight(.bold)
                      .foregroundColor(.white)
                      .frame(width: 18, height: 18)
                      .background(Circle().fill(iconColor))
                      .offset(x: 6, y: offsetY)
                      .scaleEffect(bottomValueUpdate.cartItemCount > 0 ? 1.2 : 1.0) // Scale the badge for animation
                      .animation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5), value: bottomValueUpdate.cartItemCount) // Apply drop animation
              }
        }
    }
}


struct CartCategoryMenu: View {
    var iconColor:Color = AppColors.primary
    var imgBgColor:Color = AppColors.primary
    
    @ObservedObject var bottomValueUpdate: BottomViewModel
    @Binding var offsetY: CGFloat
    
    
    var body: some View {
        
        ZStack(alignment: .topTrailing) {
            Image("cart")
                .resizable()
                .scaledToFill()
                .clipped()
                .padding(w * 0.02)
                .background(iconColor.opacity(0.1))
                .foregroundStyle(iconColor)
                .frame(width: w * 0.11, height: w * 0.11)
                .clipShape(Circle())
            // Cart Item Count Badge
              if bottomValueUpdate.cartItemCount > 0 {
                  Text("\(bottomValueUpdate.cartItemCount)")
                      .font(localizationManager.currentLanguage == "ar" ?
                            .custom("Rubik", size: w * 0.0214) :
                            .custom("Montserrat", size: w * 0.0214))
                      .fontWeight(.bold)
                      .foregroundColor(.white)
                      .frame(width: 18, height: 18)
                      .background(Circle().fill(iconColor))
                      .offset(x: 6, y: offsetY)
                      .scaleEffect(bottomValueUpdate.cartItemCount > 0 ? 1.2 : 1.0) // Scale the badge for animation
                      .animation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5), value: bottomValueUpdate.cartItemCount) // Apply drop animation
              }
        }
    }
}


class DebounceVM: ObservableObject {
    @Published var tapped = false
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        $tapped
            .filter { $0 }
            .debounce(for: .seconds(3), scheduler: RunLoop.main)
            .sink { _ in
                print("Debounced tap!")
            }
            .store(in: &cancellables)
    }
}
