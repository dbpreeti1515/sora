//
//  Model.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 30/04/25.
//

import SwiftUI

let h = UIScreen.main.bounds.height
let w = UIScreen.main.bounds.width

// MARK: - Category Model
struct Category: Identifiable {
    let id = UUID()
    let name: String
    let iconName: String
    let backgroundColor: Color
}

// MARK: - Dummy Data
let categories: [Category] = [
    Category(name: "Toys & Plushies", iconName: ImageUtils.HomeViewImages.tedy, backgroundColor: AppColors.categoryGold),
    Category(name: "Clothing Product", iconName: ImageUtils.HomeViewImages.cloth, backgroundColor: AppColors.categoryPurple),
    Category(name: "Baby Essentials", iconName: ImageUtils.HomeViewImages.shampoo, backgroundColor: AppColors.categoryPink),
    Category(name: "Cups & Mugs", iconName: ImageUtils.HomeViewImages.tea, backgroundColor: AppColors.categoryGreen),
    Category(name: "Accessories", iconName: ImageUtils.HomeViewImages.asesories, backgroundColor: AppColors.categoryLavender),
    
]


// MARK: - Category Item View
struct CategoryItem: View {
    let category: Category
    let action: () -> Void // Action closure
    let w = UIScreen.main.bounds.width
    var body: some View {
     
        
        VStack(spacing: 0) {
            Button(action: {
                action() // Execute the action when tapped
                print(w * 0.152)
            }) {
                ZStack {
                    // Circle with fixed height of 70px
                    Circle()
                        .fill(category.backgroundColor)
                        .frame(width: w * 0.152, height: w * 0.152) // Fixed size for the circle

                    Image(category.iconName)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.white)
                        .frame(width: w * 0.08, height: w * 0.08) // Fixed size for the icon
                }
            }

            // Text below the circle, with fixed height of 30px
            MyMontserratText(
                text: category.name,
                fontSize: w * 0.025,
                textAlign: .center
            ).frame(maxWidth: .infinity,alignment: .center)
                .foregroundColor(Color.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .frame(width: w * 0.152, height: w * 0.26)
    }

}
struct Product: Identifiable {
    let id = UUID()
    let name: String
    let image: String
    let backgroundImage: String
    let price: Double
    var quantity: Int?
    let status: String?
    let statusTextColour: Color?
    var statusColour: Color?

    // Initializer
    init(name: String, image: String, backgroundImage: String, price: Double, quantity: Int? = nil, status: String? = nil, statusColour: Color? = nil,statusTextColour: Color?) {
        self.name = name
        self.image = image
        self.backgroundImage = backgroundImage
        self.price = price
        self.quantity = quantity
        self.status = status
        self.statusColour = statusColour
        self.statusTextColour = statusTextColour
    }
}


let products: [Product] = [
    Product(name: "Soft Plush Bear Toy", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.50, quantity: nil, status: "Processing", statusColour: AppColors.primaryLight,
            statusTextColour: AppColors.primary),
    Product(name: "Stainless Steel Water Bottle", image: ImageUtils.HomeViewImages.bottle, backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 2.50, quantity: nil, status: "Shipped", statusColour: AppColors.extralightBlue,  statusTextColour: AppColors.lightblue), // Example color for "Shipped"
    Product(name: "Cloth Shopping Bag", image: ImageUtils.HomeViewImages.sunglass, backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: nil, status: "Delivered", statusColour: AppColors.lightgreen,  statusTextColour: AppColors.successColour), // Example color for "Delivered"
    Product(name: "Cloth", image: ImageUtils.HomeViewImages.sunglass, backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: nil, status: "Returned", statusColour: Color.gray.opacity(0.5),  statusTextColour: Color.black), // Example color for "Returned"
    Product(name: "Cloth Shopping", image: ImageUtils.HomeViewImages.sunglass, backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: nil, status: "Processing", statusColour: AppColors.primaryLight,  statusTextColour: AppColors.primary) // Using primaryLight for Processing
]
//struct NewArrivalItem: View {
//    let product: Product
//    let addToCartAction: () -> Void
//    
//    var body: some View {
//        // Wrap the whole view with NavigationLink
//        NavigationLink(destination: ProductView(notificationAction: {
//            print("Notification icon clicked")
//        },
//        searchAction: {
//            print("Search icon clicked")
//        })) {
//            VStack {
//                // Container with background, shadow, and border
//                ZStack {
//                    // Background Image (like the blue square in the image)
//                    Image(product.backgroundImage)
//                        .resizable()
//                        .frame(width: 120, height: 100)
//                    
//                    // Like Button (Heart Icon) in the top-left corner
//                    Button(action: {
//                        // Action to handle the like button click (e.g., add to favorites)
//                    }) {
//                        Image(systemName: "heart.fill") // Heart icon
//                            .foregroundColor(.gray)
//                            .padding(6)
//                            .background(AppColors.primaryLight)
//                            .clipShape(Circle())
//                            .offset(x: -50, y: -50) // Position it in the top-left corner
//                    }
//                    
//                    // Product Image (centered within the background)
//                    Image(product.image)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: 90, height: 130)
//                }
//                
//                // Product Name
//                HStack {
//                    Text(product.name)
//                        .font(TextStyle.Small15.font)
//                        .foregroundColor(.black)
//                        .lineLimit(2)
//                        .multilineTextAlignment(.leading) // Align the text to the left
//                        .padding(.leading, 8)
//                    Spacer()
//                }
//                .frame(width: 140, alignment: .leading) // Left-align the text container
//                
//                // Product Price (Left-aligned)
//                HStack {
//                    Text("KD \(product.price, specifier: "%.2f")")
//                        .font(TextStyle.SmallBold10.font)
//                        .foregroundColor(TextStyle.SmallBold10.color)
//                        .padding(.leading, 8)
//                        .padding(.top, 1)
//                    Spacer()
//                }
//                .frame(width: 140, alignment: .leading) // Left-align the text container
//                
//                // Add to Cart Button
//                HStack {
//                    Spacer() // Push the button to the right
//                    Button(action: addToCartAction) {
//                        Image(systemName: "plus") // The plus icon
//                            .resizable()
//                            .scaledToFit()
//                            .frame(width: 18, height: 18) // Icon size
//                            .foregroundColor(.white) // Icon color
//                            .padding(10) // Padding around the icon
//                            .background(AppColors.primary) // Background color
//                            .cornerRadius(15) // Apply corner radius to make it rounded
//                    }
//                    .frame(width: 50, height: 30) // Set the width and height of the button
//                    .padding(.trailing, 10) // Optional, adjust spacing
//                }
//            }
//            .padding(.vertical)
//            .padding(.horizontal, 5)
//            .border(Color.gray.opacity(0.2), width: 1)
//            .cornerRadius(5) // Ensure rounded corners for the container
//        }
//        .buttonStyle(PlainButtonStyle()) // Remove the default button style
//    }
//}
let brands: [Brand] = [
    Brand(brand: "LEGO", iconName: ImageUtils.HomeViewImages.Lego),
    Brand(brand: "Mattel", iconName: ImageUtils.HomeViewImages.Mattel),
    Brand(brand: "Hasbro", iconName: ImageUtils.HomeViewImages.Hasburg),
]
struct CategoryDetailItem: View {
    let product: Product
    let addToCartAction: () -> Void
    
    var body: some View {
        VStack {
            // Container with background, shadow, and border
            ZStack {
                // Background Image (like the blue square in the image)
                Image(product.backgroundImage)
                    .resizable()
                    .frame(width: 120, height: 100)
                
                // Like Button (Heart Icon) in the top-left corner
                Button(action: {
                    // Action to handle the like button click (e.g., add to favorites)
                }) {
                    Image(systemName: "heart.fill") // Heart icon
                        .foregroundColor(.gray)
                        .padding(6)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                        .offset(x: -50, y: -50) // Position it in the top-left corner
                }
                
                // Product Image (centered within the background)
                Image(product.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 130)
            }
            
            // Product Name
            HStack {
                Text(product.name)
                    .font(TextStyle.Small15.font)
                    .foregroundColor(.black)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading) // Align the text to the left
                    .padding(.leading, 8)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            // Product Price (Left-aligned)
            HStack {
                Text("KD \(product.price, specifier: "%.2f")")
                    .font(TextStyle.SmallBold10.font)
                    .foregroundColor(TextStyle.SmallBold10.color)
                    .padding(.leading, 8)
                    .padding(.top, 1)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            // Add to Cart Button
            HStack {
                Spacer() // Push the button to the right
                Button(action: addToCartAction) {
                    Image(systemName: "plus") // The plus icon
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18) // Icon size
                        .foregroundColor(.white) // Icon color
                        .padding(10) // Padding around the icon
                        .background(AppColors.primary) // Background color
                        .cornerRadius(15) // Apply corner radius to make it rounded
                }
                .frame(width: 50, height: 30) // Set the width and height of the button
                .padding(.trailing, 10) // Optional, adjust spacing
            }
        }
        .padding(.vertical)
        .padding(.horizontal, 5)
        .border(Color.gray.opacity(0.2), width: 1)
        .cornerRadius(5) // Ensure rounded corners for the container
    }
}


struct FavoriteItem: View {
    let product: Product
    let addToCartAction: () -> Void
    
    var body: some View {
        VStack {
            // Container with background, shadow, and border
            ZStack {
                // Background Image (like the blue square in the image)
                Image(product.backgroundImage)
                    .resizable()
                    .frame(width: 120, height: 120)
                
                // Like Button (Heart Icon) in the top-left corner
                Button(action: {
                    // Action to handle the like button click (e.g., add to favorites)
                }) {
                    Image(systemName: "heart.fill") // Heart icon
                        .foregroundColor(AppColors.primary)
                        .padding(6)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                        .offset(x: -70, y: -70) // Position it in the top-left corner
                }
                
                // Product Image (centered within the background)
                Image(product.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 150)
            }
            .padding(.horizontal,20)
//            .background(Color.accentColor)
            
            // Product Name
            HStack {
                Text(product.name)
                    .font(TextStyle.small14.font)
                    .fontWeight(TextStyle.small14.weight)
                    .foregroundColor(.black)
                    .lineLimit(2)
//                    .multilineTextAlignment(.leading) // Align the text to the left
//                    .padding(.leading, 8)
                Spacer()
            }
            .frame(width: w * 0.37, alignment: .leading)
//            .background(Color.blue)
            // Left-align the text container
            
            // Product Price (Left-aligned)
            HStack {
                           Text("KD \(product.price, specifier: "%.3f")")
                               .font(TextStyle.SmallBold10.font)
                               .foregroundColor(AppColors.primary)
                           
                           Spacer()
                           
                           Button(action: addToCartAction) {
                               Image(systemName: "plus")
                                   .resizable()
                                   .scaledToFit()
                                   .frame(width: 18, height: 18)
                                   .foregroundColor(.white)
                                   .padding(10)
                                   .background(AppColors.primary)
                                   .cornerRadius(15)
                           }
                           .frame(width: 30, height: 15)
                       }
//                       .frame(width: w * 0.44)
            .padding(.horizontal)
                   }
        
                .frame(width: w * 0.45, height: h * 0.33)
                .background(Color.white)
                .cornerRadius(35)
                .shadow(color: Color.black.opacity(0.1), radius: 9, x: 1, y: 5)
//                .border(Color.black.opacity(0.1))
    }
}



let cloth: [Product] = [
    Product(name: "Brown Men Full T-shirt", image: ImageUtils.HomeViewImages.tshirt, backgroundImage: ImageUtils.HomeViewImages.clothbg, price: 1.50, quantity: nil, status: "Available", statusColour: Color.green,  statusTextColour: AppColors.primary),
    Product(name: "Stainless Steel Water Bottle", image: ImageUtils.HomeViewImages.tshirt2, backgroundImage: ImageUtils.HomeViewImages.clothbg2, price: 2.50, quantity: nil, status: "Out of Stock", statusColour: Color.red,  statusTextColour: AppColors.primary),
    Product(name: "Cloth Shopping Bag", image: ImageUtils.HomeViewImages.tshirt2, backgroundImage: ImageUtils.HomeViewImages.clothbg3, price: 3.00, quantity: nil, status: "Available", statusColour: Color.green,  statusTextColour: AppColors.primary)
]
struct ClothItem: View {
    let cloth: Product
    
    let addToCartAction: () -> Void
    
    var body: some View {
        VStack {
            // Container with background, shadow, and border
            ZStack {
                // Background Image (like the blue square in the image)
                Image(cloth.backgroundImage)
                    .resizable()
                //                    .scaledToFill()
                    .frame(width: 120, height: 100)
//                    .cornerRadius(15) // Rounded corners
//                    .shadow(radius: 5) // Adding shadow
                
                // Like Button (Heart Icon) in the top-left corner
                Button(action: {
                    // Action to handle the like button click (e.g., add to favorites)
                }) {
                    Image(systemName: "heart.fill") // Heart icon
                        .foregroundColor(.gray)
                        .padding(6)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                        .offset(x: -50, y: -50) // Position it in the top-left corner
                }
                
                // Product Image (centered within the background)
                Image(cloth.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 130)
                // White border around the product image
            }
//            .frame(width: 150, height: 150)
//            .frame(width: 150, height: 150)
                         // Add subtle border around the card
                        
            
            // Product Name
            HStack {
                Text(cloth.name)
                    .font(TextStyle.Small15.font)
                    .foregroundColor(.black)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading) // Align the text to the left
                    .padding(.leading,8)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            // Product Price (Left-aligned)
            HStack {
                Text("KD \(cloth.price, specifier: "%.2f")")
                    .font(TextStyle.SmallBold10.font)
                    .foregroundColor(TextStyle.SmallBold10.color)
                    .padding(.leading, 8)
                    .padding(.top, 1)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            
            // Add to Cart Button
            HStack {
                Spacer() // Push the button to the right
                Button(action: addToCartAction) {
                    Image(systemName: "plus") // The plus icon
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18) // Icon size
                        .foregroundColor(.white) // Icon color
                        .padding(10) // Padding around the icon
                        .background(AppColors.primary) // Background color
                        .cornerRadius(15) // Apply corner radius to make it rounded
                }
                .frame(width: 50, height: 30) // Set the width and height of the button
                .padding(.trailing, 10) // Optional, adjust spacing
            }
//            .frame(width: 150, height: 50) // Button size
        }
            //        container
        .padding(.vertical)
        .padding(.horizontal ,5)
            .border(Color.gray.opacity(0.2), width: 1)// Add border to the
            //        container
            .cornerRadius(5) // Ensure rounded corners for the container
            
        }
    }
let towel: [Product] = [
    Product(name: "Basket of clean towels", image: ImageUtils.HomeViewImages.towel, backgroundImage: ImageUtils.HomeViewImages.towelbg, price: 1.50, quantity: nil, status: "Available", statusColour: Color.green,  statusTextColour: AppColors.primary),
    Product(name: "Stack of Soft Bath Towels 5 Set", image: ImageUtils.HomeViewImages.towel2, backgroundImage: ImageUtils.HomeViewImages.towelbg2, price: 2.50, quantity: nil, status: "Out of Stock", statusColour: Color.red,  statusTextColour: AppColors.primary),
    Product(name: "Classic Round Sunglasses", image: ImageUtils.HomeViewImages.towel2, backgroundImage: ImageUtils.HomeViewImages.towelbg3, price: 3.00, quantity: nil, status: "Available", statusColour: Color.green,  statusTextColour: AppColors.primary)
]




struct TowelItem: View {
    let towel: Product
    
    let addToCartAction: () -> Void
    
    var body: some View {
        VStack {
            // Container with background, shadow, and border
            ZStack {
                // Background Image (like the blue square in the image)
                Image(towel.backgroundImage)
                    .resizable()
                //                    .scaledToFill()
                    .frame(width: 120, height: 100)
//                    .cornerRadius(15) // Rounded corners
//                    .shadow(radius: 5) // Adding shadow
                
                // Like Button (Heart Icon) in the top-left corner
                Button(action: {
                    // Action to handle the like button click (e.g., add to favorites)
                }) {
                    Image(systemName: "heart.fill") // Heart icon
                        .foregroundColor(.gray)
                        .padding(6)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                        .offset(x: -50, y: -50) // Position it in the top-left corner
                }
                
                // Product Image (centered within the background)
                Image(towel.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 130)
                // White border around the product image
            }
//            .frame(width: 150, height: 150)
//            .frame(width: 150, height: 150)
                         // Add subtle border around the card
                        
            
            // Product Name
            HStack {
                Text(towel.name)
                    .font(TextStyle.Small15.font)
                    .foregroundColor(.black)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading) // Align the text to the left
                    .padding(.leading,8)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            // Product Price (Left-aligned)
            HStack {
                Text("KD \(towel.price, specifier: "%.2f")")
                    .font(TextStyle.SmallBold10.font)
                    .foregroundColor(TextStyle.SmallBold10.color)
                    .padding(.leading, 8)
                    .padding(.top, 1)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            
            // Add to Cart Button
            HStack {
                Spacer() // Push the button to the right
                Button(action: addToCartAction) {
                    Image(systemName: "plus") // The plus icon
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18) // Icon size
                        .foregroundColor(.white) // Icon color
                        .padding(10) // Padding around the icon
                        .background(AppColors.primary) // Background color
                        .cornerRadius(15) // Apply corner radius to make it rounded
                }
                .frame(width: 50, height: 30) // Set the width and height of the button
                .padding(.trailing, 10) // Optional, adjust spacing
            }
//            .frame(width: 150, height: 50) // Button size
        }
            //        container
        .padding(.vertical)
        .padding(.horizontal ,5)
            .border(Color.gray.opacity(0.2), width: 1)// Add border to the
            //        container
            .cornerRadius(5) // Ensure rounded corners for the container
            
        }
    }
let cup: [Product] = [
    Product(name: "Elegant Mug A Black Mug", image: ImageUtils.HomeViewImages.cupp1, backgroundImage: ImageUtils.HomeViewImages.cupbg2, price: 1.50, quantity: nil, status: "Available", statusColour: Color.green,  statusTextColour: AppColors.primary),
    Product(name: "Elegant Mug A Creamy Mug", image: ImageUtils.HomeViewImages.cupp2, backgroundImage: ImageUtils.HomeViewImages.cupbg3, price: 2.50, quantity: nil, status: "Out of Stock", statusColour: Color.red,  statusTextColour: AppColors.primary),
    Product(name: "Elegant Mug A Creamy Mug", image: ImageUtils.HomeViewImages.cupp1, backgroundImage: ImageUtils.HomeViewImages.cupbg, price: 3.00, quantity: nil, status: "Available", statusColour: Color.green,  statusTextColour: AppColors.primary)
]
struct CupItem: View {
    let cup: Product
    
    let addToCartAction: () -> Void
    
    var body: some View {
        VStack {
            // Container with background, shadow, and border
            ZStack {
                // Background Image (like the blue square in the image)
                Image(cup.backgroundImage)
                    .resizable()
                //                    .scaledToFill()
                    .frame(width: 120, height: 100)
//                    .cornerRadius(15) // Rounded corners
//                    .shadow(radius: 5) // Adding shadow
                
                // Like Button (Heart Icon) in the top-left corner
                Button(action: {
                    // Action to handle the like button click (e.g., add to favorites)
                }) {
                    Image(systemName: "heart.fill") // Heart icon
                        .foregroundColor(.gray)
                        .padding(6)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                        .offset(x: -50, y: -50) // Position it in the top-left corner
                }
                
                // Product Image (centered within the background)
                Image(cup.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 130)
                // White border around the product image
            }
//            .frame(width: 150, height: 150)
//            .frame(width: 150, height: 150)
                         // Add subtle border around the card
                        
            
            // Product Name
            HStack {
                Text(cup.name)
                    .font(TextStyle.Small15.font)
                    .foregroundColor(.black)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading) // Align the text to the left
                    .padding(.leading,8)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            // Product Price (Left-aligned)
            HStack {
                Text("KD \(cup.price, specifier: "%.2f")")
                    .font(TextStyle.SmallBold10.font)
                    .foregroundColor(TextStyle.SmallBold10.color)
                    .padding(.leading, 8)
                    .padding(.top, 1)
                Spacer()
            }
            .frame(width: 140, alignment: .leading) // Left-align the text container
            
            
            // Add to Cart Button
            HStack {
                Spacer() // Push the button to the right
                Button(action: addToCartAction) {
                    Image(systemName: "plus") // The plus icon
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18) // Icon size
                        .foregroundColor(.white) // Icon color
                        .padding(10) // Padding around the icon
                        .background(AppColors.primary) // Background color
                        .cornerRadius(15) // Apply corner radius to make it rounded
                }
                .frame(width: 50, height: 30) // Set the width and height of the button
                .padding(.trailing, 10) // Optional, adjust spacing
            }
//            .frame(width: 150, height: 50) // Button size
        }
            //        container
        .padding(.vertical)
        .padding(.horizontal ,5)
            .border(Color.gray.opacity(0.2), width: 1)// Add border to the
            //        container
            .cornerRadius(5) // Ensure rounded corners for the container
            
        }
    }
struct Brand: Identifiable {
    let id = UUID()
    let brand: String  // Name of the brand
    let iconName: String  // Icon for the brand
}

// Dummy Data


struct ContentViewRed: View {
    var body: some View {
        VStack {
            Spacer()
            Text("Main Content")
        }
        .background(Color.red)
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                Text("Bottom Safe Area")
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                Spacer()
            }
        }
    }
}


//#Preview {
//    HomeView()
//}
