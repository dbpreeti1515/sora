//
//  seeAll.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 03/07/25.
//

import SwiftUI

struct SeeAllView: View {
    let categories = ["All", "Toys", "Clothes", "Baby Essential","Cups & Mug"]
    @State private var selectedTab: String = "All" // Track selected tab
    @State private var scrollOffset: CGFloat = 0 // Track scroll offset
    @State private var lastScrollOffset: CGFloat = 0 // Previous scroll offset
    
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height
    @EnvironmentObject var router: AppRouter

    var body: some View {
        NavigationView {
            GeometryReader { geo in // Use GeometryReader to get the geometry
                VStack(spacing: 0) { // Wrap the whole content in VStack
                    // Categories scrollable buttons
                    HStack{
                        BackButton()
                        Spacer()
                        HeaderTitleView(title: "New Arrivals")
                        Spacer()
                        Button(action: {
                            router.navigate(to: .cartView(fromWare: "showBackButton"))
                        }) {
                            Image("cart")
                                .resizable() // Make the image resizable
                                .scaledToFill() // Scale the image to fill the frame
                                .clipped() // Ensure the image is clipped to the frame
                                .padding(screenWidth * 0.02)
                                .foregroundStyle(AppColors.primary)
                                .background(AppColors.primary.opacity(0.05))
                                .frame(width: screenWidth * 0.11, height: screenWidth * 0.11)
                                .clipShape(Circle()) // Clip the image into a circle
                        }
                    }
                   // .padding(.top, geo.size.height * 0.03) // Optional padding for top
                    .padding(.horizontal, geo.size.height * 0.015) // Optional padding for top
    //                .padding(.horizontal, geo.size.height * 0.02)
                    ScrollView(.horizontal, showsIndicators: false) {
                       
                        HStack(spacing: geo.size.width * 0.03) {
                            ForEach(categories, id: \.self) { category in
                                Button(action: { selectedTab = category }) {
                                    
                                    
                                    MyMontserratText(text: category, fontSize: geo.size.width * 0.028,
                                                     color: selectedTab == category ? Color.white : Color.black,fontWeight: selectedTab == category ? .bold : .medium)
                                    
                                        .padding(.vertical, geo.size.height * 0.015)
                                        .padding(.horizontal, geo.size.width * 0.04)
                                        .background(selectedTab == category ? AppColors.primary : AppColors.lightYelloColour)
                                        .cornerRadius(geo.size.height * 0.020)
                                }
                            }
                        }
                    }
                    .padding(.vertical, geo.size.height * 0.02) // Optional padding for top
                    .padding(.horizontal, geo.size.height * 0.02) // Optional padding for top
                    
                    // Products scrollable content
                    ScrollView {
                        VStack {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                                ForEach(categoryProductList, id: \.price) { product in
                                    Button{
                                        router.navigate(to: .productDetailView)
                                    } label: {
                                        ProductCard1(
                                            product: product,
                                            onHeartTap: {
                                                print("Added to cart")
                                            },
                                            onCartTap: {
                                                print("Added to cart")
                                            }
                                        )
                                        .padding(.bottom, geo.size.width * 0.012)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, geo.size.width * 0.045)
                        .padding(.top, geo.size.width * 0.03)
                        .background(
                            GeometryReader { proxy -> Color in
                                let offset = -proxy.frame(in: .named("scroll")).origin.y
                                DispatchQueue.main.async {
                                    if abs(offset - lastScrollOffset) > 5 {
                                        withAnimation(.easeInOut(duration: 0.25)) {
                                            scrollOffset = offset
                                        }
                                        lastScrollOffset = offset
                                    }
                                }
                                return Color.clear
                            }
                        )
                    }
                    .coordinateSpace(name: "scroll")
                }
            }
            //.edgesIgnoringSafeArea(.top)
        }
        
     
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}


