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
            HStack(alignment: .top, spacing: w * 0.04) {
                // Product Image with background shape
                ImageView(urlString: detail?.images ?? "")
                        .scaledToFit()
                        .frame(width: w * 0.25, height: w * 0.3)
               
                VStack(alignment: .leading, spacing: h * 0.007) {
                    
                    HStack {
                        MyMontserratText(text: "Order",fontSize: w*0.046,fontWeight: .bold)
                        MyMontserratText(text: detail?.orderNumber ?? "",fontSize: w*0.046,fontWeight: .bold)
                    }
                    HStack {
                        MyMontserratText(text: "Items",fontSize: w*0.0365,color: .gray,fontWeight: .regular)
                        MyMontserratText(text: "\(detail?.items ?? 0)",fontSize: w*0.0365,color: .gray,fontWeight: .regular)
                    }
                    
                   
                    MyMontserratText(text: detail?.amount ?? "0.0",fontSize: w*0.0365,color: .gray,fontWeight: .regular)
                    
                    MyMontserratText(text: detail?.status ?? "",fontSize: w*0.0365,color: .white,fontWeight: .bold)
                        .padding(.horizontal, w * 0.04)
                        .padding(.vertical, h * 0.008)
                        .background(Color.red)
                        .cornerRadius(w * 0.04)
                 
                }
                Spacer()
            }
        }
        .padding(.vertical, h * 0.012)
          .padding(.horizontal, w * 0.025)
          .background(Color.white) // Ensure a white background behind the card
          .cornerRadius(17) // Apply corner radius to the outermost container
          .shadow(color: Color.black.opacity(0.05), radius: 9, x: 1, y: 5)
          .overlay(
              RoundedRectangle(cornerRadius: 17) // Apply rounded corners to the border
                .stroke(Color.gray.opacity(0.2), lineWidth: 1.8)
              // Apply border to the container
          )
    }
}

enum OrderStatus: String {
    case processing = "Processing"
    case shipped = "Shipped"
    case delivered = "Delivered"
    case returned = "Returned"
    case Canceled = "Canceled"
    
    var color: Color {
        switch self {
        case .processing: return Color(#colorLiteral(red: 0.95, green: 0.84, blue: 0.71, alpha: 1))
        case .shipped: return .blue.opacity(0.2)
        case .delivered: return .green.opacity(0.2)
        case .returned: return .gray.opacity(0.2)
        case .Canceled:
            return .red.opacity(0.2)
        }
    }

    var textColor: Color {
        switch self {
        case .processing: return .brown
        case .shipped: return .blue
        case .delivered: return .green
        case .returned: return .gray
        case .Canceled: return .red
        }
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
