
//
//  productCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 04/06/25.
//
import SwiftUI

struct ProductCard1: View {
    let product: ProductModel?
    let onHeartTap: (() -> Void)?
    let onCartTap: (() -> Void)?
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    var body: some View {
        
        VStack (alignment: .leading){
            ZStack(alignment: .topLeading) {
                // Inner ZStack centered within the outer ZStack
                ZStack(alignment: .center) {
                    ImageView(urlString: product?.background_image ?? "")
                        .frame(width: w*0.32, height: h*0.125)
                    // Product Image (centered within the background)
                    
                    AsyncImage(url: URL(string: product?.images ?? "")) { phase in
                        switch phase {
                        case .empty:
                            // Show shimmer effect while loading
                            ProgressView().tint(AppColors.primary)
                            
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: w*0.25, height: h*0.15)
                        case .failure:
                            Color.gray.opacity(0.5)  // Show a gray color if the image fails to load
                        @unknown default:
                            EmptyView()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity) // Ensure the ZStack

                Button(action: {
                    // Execute the onHeartTap callback if it's provided
                    print("Heart tapped")
                    onHeartTap?()
                }) {
                    Image(systemName: "heart.fill") // Heart icon
                        .foregroundColor(.gray)
                        .padding(w*0.018)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                }
            }

            
            
            VStack(){
                HStack {
                    MyMontserratText(text:  product?.name ?? "",fontWeight: .medium)
                    Spacer()
                }
                
                    HStack(alignment: .top) {
                           MyMontserratText(
                            text: product?.price ?? "", // Format the price as a string
                               fontSize: w * 0.025,
                               color: AppColors.primary,
                               fontWeight: .medium
                           )
                 

                    
                    Spacer()
                    Button(action: {
                        
                        print(w)
                        print(h)
                        
                        onCartTap?()
                    }) {
                        Image(systemName: "plus") // The plus icon
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.white) // Icon color
                            .padding(w*0.013)
                            .frame(width: w*0.07, height: h*0.031) // Icon size

                        // Padding around the icon
                            .background(AppColors.primary) // Background color
                            .cornerRadius(8) // Apply corner radius to make it rounded
                    }
                }
                
            
            }
            
            
            // Product Name
      
        }
        .padding(.vertical, h * 0.012) // Vertical padding adjusted based on screen height
              .padding(.horizontal, w * 0.025)        .frame(width: w * 0.43	, height: h * 0.3256) // ✅ Fixed width and height
        
 // Horizontal padding adjusted based on screen width
        
        
              .background(Color.white) // Ensure a white background behind the card
              .cornerRadius(17) // Apply corner radius to the outermost container
              .shadow(color: Color.black.opacity(0.05), radius: 9, x: 1, y: 5)

//              .shadow(color: Color.gray.opacity(0.2), radius: 7) // Optional: Add shadow for card effect
              .overlay(
                
                  RoundedRectangle(cornerRadius: 17) // Apply rounded corners to the border
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1.8)
                  // Apply border to the container
              )
    }
}

//#Preview {
//    CategoryDetailView(category: nil)
//}
struct HomeView_Previews2: PreviewProvider {
    static var previews: some View {
        // Create a state for selectedTab in the preview
        HomeView(selectedTab: .constant(0))  // Default value of 0 for selectedTab
    }
}
