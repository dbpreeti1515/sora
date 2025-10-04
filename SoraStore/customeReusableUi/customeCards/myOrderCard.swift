//
//  myOrderCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 23/05/25.
//
import SwiftUI

struct MyOrderCard: View {
    let detail: MyOrderModels?
//    let addToCartAction: () -> Void
    
    // Screen width and height for responsive sizing
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
 
  
    
    var body: some View {
        VStack(alignment: .leading) { // spacing responsive
            // Top Row
            HStack(alignment: .center, spacing: w * 0.04) {
                // Product Image with background shape
                
                // Product Image with background shape
                ZStack {
                  RoundedRectangle(cornerRadius: w * 0.030)
                    .fill(AppColors.primaryLight) // Your custom background color
                    .frame(width: w * 0.20, height: w * 0.19) // Adjust size as needed
                  //
                    ImageView(urlString: detail?.images ?? "")
                            .scaledToFit()
                            .cornerRadius(12)
                            .clipped()
                    .frame(width: w * 0.15, height: w * 0.15)
                }
                .clipped()
                
                
               
                VStack(alignment: .leading, spacing: h * 0.007) {
                    
                    HStack {
                        MyMontserratText(text: "order",fontSize: w*0.038,fontWeight: .medium)
                        MyMontserratText(text: detail?.orderNumber ?? "",fontSize: w*0.038,fontWeight: .medium)
                    }
                    
                    HStack {
                        MyMontserratText(text: "Items",fontSize: w*0.0267,color: AppColors.threeText,fontWeight: .regular)
                        MyMontserratText(text: "\(detail?.items ?? 0)",fontSize: w*0.0267,color: AppColors.threeText,fontWeight: .regular)
                    }
                    
                   
                    MyMontserratText(text: detail?.amount ?? "0.0",fontSize: w*0.0267,color: AppColors.threeText,fontWeight: .regular)
                    
                    if let statusString = detail?.status?.lowercased(),
                       let orderStatus = OrderStatus(caseInsensitive: statusString) {
                        MyMontserratText(
                            text: orderStatus.localizedName,
                            fontSize: w * 0.032,
                            color: orderStatus.textColor,
                            fontWeight: .regular
                        )
                        .padding(.horizontal, w * 0.04)
                        .padding(.vertical, h * 0.008)
                        .background(orderStatus.color)
                        .cornerRadius(w * 0.4)
                    }
                }
                Spacer()
            }
            .padding(.vertical,10)
        }
        .padding(.horizontal,10)
        .background(Color.white)
        .cornerRadius(w * 0.04)
        .overlay( // Use overlay for adding a border with rounded corners
          RoundedRectangle(cornerRadius: w * 0.045)
            .stroke(AppColors.cartBorderColor, lineWidth: 1) )
          
         .shadow(color: Color.black.opacity(0.05), radius: w * 0.04, x: 4, y: 12)    }
}

enum OrderStatus: String, CaseIterable {
    case processing = "Processing"
    case shipped = "Shipped"
    case delivered = "Delivered"
    case returned = "Returned"
    case canceled = "Cancelled"
    case confirmed = "Confirmed"
    
    var localizedName: String {
        switch self {
           case .processing:
               return localizationManager.currentLanguage == "en" ? "Processing" : "قيد المعالجة"
           case .shipped:
               return localizationManager.currentLanguage == "en" ? "Shipped" : "تم الشحن"
           case .delivered:
               return localizationManager.currentLanguage == "en" ? "Delivered" : "تم التوصيل"
           case .returned:
               return localizationManager.currentLanguage == "en" ? "Returned" : "تم الإرجاع"
           case .canceled:
               return localizationManager.currentLanguage == "en" ? "Canceled" : "تم الإلغاء"
           case .confirmed:
               return localizationManager.currentLanguage == "en" ? "Confirmed" : "تم التأكيد"
           }
      }
    
    var color: Color {
        switch self {
        case .processing: return Color(#colorLiteral(red: 0.95, green: 0.84, blue: 0.71, alpha: 1))
        case .shipped: return .blue.opacity(0.2)
        case .delivered: return .green.opacity(0.2)
        case .returned: return .gray.opacity(0.2)
        case .canceled:
            return .red.opacity(0.2)
        case .confirmed:
            return .blue.opacity(0.2)
        }
    }

    var textColor: Color {
        switch self {
        case .processing: return .brown
        case .shipped: return .blue
        case .delivered: return .green
        case .returned: return .gray
        case .canceled: return .red
        case .confirmed:
            return   .blue
        }
    }
}

extension OrderStatus {
    init?(caseInsensitive value: String) {
        self.init(rawValue: OrderStatus.allCases.first {
            $0.rawValue.lowercased() == value.lowercased()
        }?.rawValue ?? "")
    }
}
struct MyOrderCardShimmer: View {
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height

    var body: some View {
        VStack(alignment: .leading) {
            // Top row shimmer capsules
            HStack {
                Capsule()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: w * 0.35, height: h * 0.03)
                    .shimmer()

                Capsule()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: w * 0.35, height: h * 0.03)
                    .shimmer()
            }

            Spacer().frame(height: h * 0.015)

            HStack(alignment: .center, spacing: w * 0.04) {
                // Image shimmer
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: w * 0.25, height: w * 0.3)
                    .shimmer()

                VStack(alignment: .leading, spacing: h * 0.01) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: w * 0.5, height: h * 0.02)
                        .shimmer()

                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: w * 0.4, height: h * 0.018)
                        .shimmer()

                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: w * 0.25, height: h * 0.03)
                        .shimmer()
                }

                Spacer()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(w * 0.075)
        .shadow(color: Color.black.opacity(0.1), radius: 9, x: 1, y: 5)
    }
}

#Preview {
    MyOrderView()
}
