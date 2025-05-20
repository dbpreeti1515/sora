import SwiftUI

struct CategoryDetailView: View {
    var categoryName: String
    @State private var selectedTab = "All"
    
    let categories = ["All", "Soft & Cuddly", "Action & Adventure", "Educational"]
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    var body: some View {
        ScrollView {
            VStack{
                VStack {
                    // Top bar with category name and cart icon
                    HStack {
                        Button(action: {
                            // Action for back button
                        }) {
                            Image(ImageUtils.ProductViewImage.leftArrow)
                                .resizable()
                                .frame(width: 30, height: 30)
                                .foregroundColor(.black)
                            //                        .padding(.top, 20)
                        }
                        
                        Spacer()
                        
                        Text(categoryName)
                            .font(.title)
                            .bold()
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Button(action: {
                            // Action for cart button
                        }) {
                            Image(ImageUtils.ProductViewImage.cart)
                                .resizable()
                                .frame(width: 30, height: 30)
                                .foregroundColor(.black)
                            //                        .padding(.top, 20)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // Center image (e.g., bear icon)
                    Image(ImageUtils.HomeViewImages.tedy)
                        .resizable()
                        .frame(width: 50, height: 50)
                        .foregroundColor(.black)
                        .padding(.top, 20)
                    
                    // Scrollable tab view
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(categories, id: \.self) { category in
                                Button(action: {
                                    selectedTab = category
                                }) {
                                    Text(category)
                                        .font(TextStyle.Small10.font)
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 20)
                                        .background(selectedTab == category ? Color.white : AppColors.lightYelloColour)
                                        .cornerRadius(25)
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .padding(20)
                        .padding(.horizontal)
                    }
                    
                    
                }
                
                .padding(.top,20)
                .background(AppColors.categoryGold) // Background color to match the image
                .edgesIgnoringSafeArea(.top)
                .navigationTitle(categoryName)
                Spacer()
                
            }
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    ForEach(products, id: \.name) { product in
                        CategoryDetailItem(product: product, addToCartAction: {
                            // Handle add to cart action
                            print("\(product.name) added to cart")
                        })
                    }
                }
                .padding()
            }
        
        }
        Spacer(minLength: 30)
        
    }

//
    } 



struct CategoryDetailView_Previews: PreviewProvider {
    static var previews: some View {
        CategoryDetailView(categoryName: "Toys & Plushies")
    }
}
