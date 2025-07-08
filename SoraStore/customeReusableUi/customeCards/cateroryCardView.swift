//
//  cateroryCardView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 12/06/25.
//
import SwiftUI
struct CategoryCardView: View {
    let category: CartCategory
    let onTap: () -> Void
    
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width

    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Image background with dynamic height
                ImageView(urlString: category.background_image ?? "")
                    .frame(height: h * 0.15)  // Use dynamic height for background
                   // .scaleEffect(x: -1, y: 1) // Flip horizontally
                    .cornerRadius(15)
                    .clipped()
                    

                HStack {
                    // Left-side category name with dynamic width
                    VStack(alignment: .leading) {
                        Spacer()
                        Text(category.name ?? "")
                            .font(TextStyle.MediumBobble.font)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.leading)
                            .lineLimit(nil)
                            .padding(.top, 10)
                        Spacer()
                    }
                    .frame(width: w * 0.40, alignment: .leading) // Use dynamic width
                    .padding(.leading, w * 0.05)  // Dynamic padding

                    Spacer()

                    // Right-side circle with dynamic size
                    Circle()
                                        .fill(Color.white) // White background for the circle
                                        .frame(width: w * 0.22, height: w * 0.22) // Make the circle a perfect square (w * 0.25)
                                        .shadow(radius: 5) // Adding shadow to the circle
                                        .overlay(
                                            ImageView(urlString: category.icon ?? "")  // Display image inside the circle
                                                .scaledToFill()  // Scale the image to fill the circle while maintaining aspect ratio
                                                .frame(width: w * 0.22, height: w * 0.22)  // Set the image size to match the circle size
                                                .clipShape(Circle())  // Clip the image to fit within the circle
                                        )
                                        .padding(.trailing, w * 0.07)  // Dynamic padding
                    
//                    ImageView(urlString: category.icon)
                                      
//                    Circle()
//                        .fill(Color.white)
//                        .frame(width: w * 0.25, height: h * 0.6) // Dynamic width and height
//                        .overlay(
//                            ImageView(urlString: category.icon)
//                                .scaledToFit()
////                                .frame(width: w * 0.13, height: w * 0.2)  // Dynamic image size
//                        )
//                        .padding(.trailing, w * 0.05)  // Dynamic padding
                }
            }
            .frame(height: h * 0.15)  // Dynamic height for the entire card
            .padding(.horizontal, w * 0.04)  // Dynamic horizontal padding
        }
    }
}

//struct CategoryCardView: View {
//    let category: CartCategory
//    let onTap: () -> Void
//    private let h = UIScreen.main.bounds.height
//    private let w = UIScreen.main.bounds.width
//    var body: some View {
//        Button(action: onTap) {
//            ZStack {
//            
//                ImageView(urlString: category.backgroundImage)
//                  .frame(height: 150)
//                    .cornerRadius(15)
//                    .clipped()
//
//                GeometryReader { geometry in
//                    HStack {
//                        VStack(alignment: .leading) {
//                            Spacer()
//                            Text(category.name)
//                                .font(TextStyle.MediumBobble.font)
//                                .fontWeight(.bold)
//                                .foregroundColor(.black)
//                                .multilineTextAlignment(.leading)
//                                .lineLimit(nil)
//                                .padding(.top, 10)
//                            Spacer()
//                        }
//                        .frame(width: geometry.size.width * 0.40, alignment: .leading)
//                        .padding(.leading, 20)
//
//                        Spacer()
//                        
//                   
//
//                        Circle()
//                            .fill(Color.white)
//                            .frame(width: geometry.size.width * 0.25,
//                                   height: geometry.size.height * 0.6)
//                            .overlay(
//                                ImageView(urlString: category.icon)
//                                    .scaledToFit()
//                                    .frame(width: geometry.size.width * 0.13,
//                                           height: geometry.size.width * 0.2)
//                            
//                            )
//                            .padding(.trailing, 20)
//                    }
//                }
//            }
//            .frame(height: 150)
//            .padding(.horizontal, 15)
//        }
//    }
//}


#Preview {
    CategoryView()
}
