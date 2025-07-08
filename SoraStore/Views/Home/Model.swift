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
let categoriesHome: [Categorys] = [
    Categorys(name: "Toys", icon: ImageUtils.HomeViewImages.tedy, backgroundImage: ImageUtils.CategoryViewImages.ToysPlushies, accentColor: Color(hex: "#FFFAF1"), bgColor: .ToysYellow),
    Categorys(name: "Clothing", icon: ImageUtils.HomeViewImages.cloth, backgroundImage: ImageUtils.CategoryViewImages.kidboysgirlspajamas, accentColor: Color(hex: "#F9F8FF"), bgColor: .girlsPurple),
    Categorys(name: "Baby Essentials", icon: ImageUtils.HomeViewImages.shampoo, backgroundImage: ImageUtils.CategoryViewImages.kidboysgirlspajamas, accentColor: Color(hex: "#FEF8F8"), bgColor: .babyPink),
    Categorys(name: "Cups & Mugs", icon: ImageUtils.HomeViewImages.tea, backgroundImage: ImageUtils.CategoryViewImages.kidboysgirlspajamas, accentColor: Color(hex: "#F6FFF2"), bgColor: .cupsLightGreen),
    Categorys(name: "Shoes", icon: "shoes", backgroundImage: ImageUtils.CategoryViewImages.kidboysgirlspajamas, accentColor: Color(hex: "#FFF7F7"), bgColor: .shoesLightBlue ),
    
//    Categorys(name: "Towels",
//             icon: ImageUtils.CategoryViewImages.kidtowel,
//             backgroundImage: ImageUtils.CategoryViewImages.Towels,
//              accentColor: .categoryLightBlue, bgColor: .categoryLightBlue // Add your specific color here
//    ),
//    Categorys(name: "School Supplies",
//             icon: ImageUtils.CategoryViewImages.kidSchoolSupp,
//             backgroundImage: ImageUtils.CategoryViewImages.SchoolSupplies,
//              accentColor: .categoryLightGray, bgColor: .categoryLightGray // Add your specific color here
//    ),
//    Categorys(name: "Accessories",
//             icon: ImageUtils.CategoryViewImages.kidassessories,
//             backgroundImage: ImageUtils.CategoryViewImages.Accessories,
//              accentColor: .categoryDarkGray, bgColor: .categoryDarkGray // Add your specific color here
//    ),
//    Categorys(name: "Gift Packs",
//             icon: ImageUtils.CategoryViewImages.kidgift,
//             backgroundImage: ImageUtils.CategoryViewImages.GiftsPacks,
//              accentColor: .categoryDarkPink, bgColor: .categoryDarkPink // Add your specific color here
//    ),
//    Categorys(name: "Special Offers",
//             icon: ImageUtils.CategoryViewImages.kidoffer,
//             backgroundImage: ImageUtils.CategoryViewImages.SpecialOffer,
//              accentColor: .categoryBrown, bgColor: .categoryBrown // Add your specific color here
//    )
   
]

var categories: [Categorys] = [
    Categorys(name: "Toys & Plushies",
             icon: ImageUtils.CategoryViewImages.kidtoysplushies,
             backgroundImage: ImageUtils.CategoryViewImages.ToysPlushies,
              accentColor: .ToysYellow, bgColor: .ToysYellow // Add your specific color here
    ),
    Categorys(name: "Boy’s & Girl’s Clothes",
             icon: "polo-tshirt",
             backgroundImage: ImageUtils.CategoryViewImages.BoysPajamas,
              accentColor: .girlsPurple, bgColor: .girlsPurple // Add your specific color here
    ),
    Categorys(name: "Baby Essentials",
             icon: ImageUtils.CategoryViewImages.kidbabyEssential,
             backgroundImage: ImageUtils.CategoryViewImages.BabyEssentials,
              accentColor: .babyPink, bgColor: .babyPink // Add your specific color here
    ),
    Categorys(name: "Cups & Mugs",
             icon: ImageUtils.CategoryViewImages.kidcupsmug,
             backgroundImage: ImageUtils.CategoryViewImages.cupMugBg,
              accentColor: .cupsLightGreen, bgColor: .cupsLightGreen // Add your specific color here
    ),
    Categorys(name: "Shoes & Socks",
             icon: ImageUtils.CategoryViewImages.kidshoes,
             backgroundImage: ImageUtils.CategoryViewImages.ShoesSocks,
              accentColor: .shoesLightBlue, bgColor: .shoesLightBlue // Add your specific color here
    ),
    Categorys(name: "Towels",
             icon: ImageUtils.CategoryViewImages.kidtowel,
             backgroundImage: ImageUtils.CategoryViewImages.Towels,
              accentColor: .towelsLightGray, bgColor: .towelsLightGray // Add your specific color here
    ),
    Categorys(name: "School Supplies",
             icon: ImageUtils.CategoryViewImages.kidSchoolSupp,
             backgroundImage: ImageUtils.CategoryViewImages.SchoolSupplies,
              accentColor: .schoolDarkGray, bgColor: .schoolDarkGray // Add your specific color here
    ),
    Categorys(name: "Accessories",
             icon: ImageUtils.CategoryViewImages.kidassessories,
             backgroundImage: ImageUtils.CategoryViewImages.Accessories,
              accentColor: .accessoriesDarkPurple, bgColor: .accessoriesDarkPurple // Add your specific color here
    ),
    Categorys(name: "Gift Packs",
             icon: ImageUtils.CategoryViewImages.kidgift,
             backgroundImage: ImageUtils.CategoryViewImages.GiftsPacks,
              accentColor: .giftDarkPink, bgColor: .giftDarkPink // Add your specific color here
    ),
    Categorys(name: "Special Offers",
             icon: ImageUtils.CategoryViewImages.kidoffer,
             backgroundImage: ImageUtils.CategoryViewImages.SpecialOffer,
              accentColor: .specialBrown, bgColor: .specialBrown // Add your specific color here
    )
]



// MARK: - Category Item View
struct CategoryItem: View {
    let category: Categorys
    let action: () -> Void // Action closure
    let w = UIScreen.main.bounds.width
    @EnvironmentObject var router: AppRouter
    var body: some View {
    
            VStack(spacing: 10) {
                Button {
                    router.navigate(to: .categoryDetailview(categorys: category))
                } label:  {
                    ZStack {
                        // Circle with fixed height of 70px
                        Circle()
                            .fill(category.accentColor)
                            .frame(width: w * 0.16, height: w * 0.16) // Fixed size for the circle

                        Image(category.icon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: w *  0.0855, height: w * 0.0855) // Fixed size for the icon
                    }
                }

                // Text below the circle, with fixed height of 30px
                MyMontserratText(
                    text: category.name,
                    fontSize: w * 0.0267,
                    color: Color(hex: "#433C36"),
                    maxLines: 2,
                    textAlign: .center
                ).frame(maxWidth: .infinity,alignment: .center)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
           // .background(Color.black)
         
        .frame(width: w * 0.16)
    
      //  .background(Color.red)
    }

}

#Preview {
    HomeView(selectedTab: .constant(0))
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
  let discountedPrice: String
  let discountPercentage: String
  // Initializer
  init(name: String, image: String, backgroundImage: String, price: Double, quantity: Int? = nil, status: String? = nil, statusColour: Color? = nil, statusTextColour: Color?, discountedPrice: String, discountPercentage: String) {
    self.name = name
    self.image = image
    self.backgroundImage = backgroundImage
    self.price = price
    self.quantity = quantity
    self.status = status
    self.statusColour = statusColour
    self.statusTextColour = statusTextColour
    self.discountedPrice = discountedPrice
    self.discountPercentage = discountPercentage
  }
}

let products: [Product] = [
  Product(name: "All Type Pencil Case Set", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.500, quantity: nil, status: "Processing", statusColour: AppColors.primaryLight,
    statusTextColour: AppColors.primary,
    discountedPrice: "3.200",discountPercentage: "10"),
  Product(name: "Artistic Wooden Puzzle Set", image: "toy 2-5", backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 3.500, quantity: nil, status: "Shipped", statusColour: AppColors.extralightBlue, statusTextColour: AppColors.lightblue,
    discountedPrice: "3.000",discountPercentage: "5"),
  // Example color for "Shipped"
  Product(name: "Wooden Building Blocks", image: "imgtoy3", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 0.500, quantity: nil, status: "Delivered", statusColour: AppColors.lightgreen, statusTextColour: AppColors.successColour,
    discountedPrice: "1.500",discountPercentage: "10"), // Example color for "Delivered"
]

let newProducts: [Product] = [
  Product(name: "All Type Pencil Case Set", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.500, quantity: nil, status: "Processing", statusColour: AppColors.primaryLight,
    statusTextColour: AppColors.primary,
    discountedPrice: "1.200",discountPercentage: "10"),
  
  Product(name: "Artistic Wooden Puzzle Set", image: "toy 2-5", backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 3.500, quantity: nil, status: "Shipped", statusColour: AppColors.extralightBlue, statusTextColour: AppColors.lightblue,
    discountedPrice: "3.000",discountPercentage: "5"),
  // Example color for "Shipped"
  Product(name: "Wooden Building Blocks", image: "imgtoy3", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 0.500, quantity: nil, status: "Delivered", statusColour: AppColors.lightgreen, statusTextColour: AppColors.successColour,
    discountedPrice: "1.500",discountPercentage: "10"), // Example color for "Delivered"
]


let productsOrder: [Product] = [
  Product(name: "All Type Pencil Case Set", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.50, quantity: nil, status: "Processing", statusColour: AppColors.primaryLight,
    statusTextColour: AppColors.primary,
    discountedPrice: "15",discountPercentage: "20"),
  Product(name: "Artistic Wooden Puzzle Set", image: "toy 2-5", backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 2.50, quantity: nil, status: "Shipped", statusColour: AppColors.extralightBlue, statusTextColour: AppColors.lightblue,
    discountedPrice: "15",discountPercentage: "20"), // Example color for "Shipped"
  Product(name: "Wooden Building Blocks", image: "imgtoy3", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: nil, status: "Delivered", statusColour: AppColors.lightgreen, statusTextColour: AppColors.successColour,
    discountedPrice: "15",discountPercentage: "20"), // Example color for "Delivered"
  
  Product(name: "Car Toy", image: "imgtoy3", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: nil, status: "Returned", statusColour: .gray.opacity(0.2), statusTextColour: .black,
    discountedPrice: "15",discountPercentage: "20"), // Example color for "Delivered"
   // Example color for "Returned"
]

let categoryProductList: [Product] = [
    Product(name: "All Type Pencil Case Set", image: "01 1", backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.50, quantity: nil, status: "Processing", statusColour: AppColors.primaryLight,
    statusTextColour: AppColors.primary,
    discountedPrice: "1.500",discountPercentage: "10"),
  
  Product(name: "All Type Pencil Case Set", image: "toy 2-5", backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 2.50, quantity: nil, status: "Shipped", statusColour: AppColors.extralightBlue, statusTextColour: AppColors.lightblue,
    discountedPrice: "1.500",discountPercentage: "10"),
  // Example color for "Shipped"
  Product(name: "All Type Pencil Case Set", image: "imgCart1", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: nil, status: "Delivered", statusColour: AppColors.lightgreen, statusTextColour: AppColors.successColour,
    discountedPrice: "1.500",discountPercentage: "10"), // Example color for "Delivered"
  
  Product(name: "All Type Pencil Case Set", image: "imgCart2", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.01, quantity: nil, status: "Returned", statusColour: .gray.opacity(0.2), statusTextColour: .black,
    discountedPrice: "1.500",discountPercentage: "10"),
    Product(name: "All Type Pencil Case Set", image: "imgCart1", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.02, quantity: nil, status: "Delivered", statusColour: AppColors.lightgreen, statusTextColour: AppColors.successColour,
      discountedPrice: "1.500",discountPercentage: "10"), // Example color for "Delivered"
    
    Product(name: "All Type Pencil Case Set", image: "imgCart2", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.03, quantity: nil, status: "Returned", statusColour: .gray.opacity(0.2), statusTextColour: .black,
      discountedPrice: "1.500",discountPercentage: "10"),
  
]


let favoriteList: [Product] = [
    Product(name: "All Type Pencil Case Set", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.500, quantity: nil, status: "Processing", statusColour: AppColors.primaryLight,
      statusTextColour: AppColors.primary,
      discountedPrice: "3.200",discountPercentage: "10"),
    Product(name: "Artistic Wooden Puzzle Set", image: "toy 2-5", backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 3.500, quantity: nil, status: "Shipped", statusColour: AppColors.extralightBlue, statusTextColour: AppColors.lightblue,
      discountedPrice: "3.000",discountPercentage: "5"),
    // Example color for "Shipped"
    Product(name: "All Type Pencil Case Set", image: "imgCart1", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: nil, status: "Delivered", statusColour: AppColors.lightgreen, statusTextColour: AppColors.successColour,
      discountedPrice: "1.500",discountPercentage: "10"), // Example color for "Delivered"
   Product(name: "All Type Pencil Case Set", image: "imgCart2", backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.01, quantity: nil, status: "Returned", statusColour: .gray.opacity(0.2), statusTextColour: .black,
    discountedPrice: "1.500",discountPercentage: "10"),
  
]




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
                Text("KD \(product.price)")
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
                           Text("KD \(product.price)")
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
  Product(name: "Baby Denim Blue Jean Outfit", image:  ImageUtils.HomeViewImages.tshirt2 , backgroundImage: ImageUtils.HomeViewImages.clothbg , price: 1.500, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "1.200", discountPercentage: "10"),
  Product(name: "Brown Men Full T-shirt", image: ImageUtils.HomeViewImages.tshirt, backgroundImage: ImageUtils.HomeViewImages.clothbg2, price: 3.500, quantity: nil, status: "Out of Stock", statusColour: Color.red, statusTextColour: AppColors.primary, discountedPrice: "3.000", discountPercentage: "5"),
  Product(name: "Cloth Shopping Bag", image: ImageUtils.HomeViewImages.tshirt2, backgroundImage: ImageUtils.HomeViewImages.clothbg3, price: 3.00, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "2.50", discountPercentage: "15")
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
        //          .scaledToFill()
          .frame(width: 120, height: 100)
//          .cornerRadius(15) // Rounded corners
//          .shadow(radius: 5) // Adding shadow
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
//      .frame(width: 150, height: 150)
//      .frame(width: 150, height: 150)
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
        Text("KD \(cloth.price)")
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
//      .frame(width: 150, height: 50) // Button size
    }
      //    container
    .padding(.vertical)
    .padding(.horizontal ,5)
      .border(Color.gray.opacity(0.2), width: 1)// Add border to the
      //    container
      .cornerRadius(5) // Ensure rounded corners for the container
    }
  }


let towel: [Product] = [
 Product(name: "Stack of Soft Bath Towels 5 Set", image: ImageUtils.HomeViewImages.towel, backgroundImage: ImageUtils.HomeViewImages.towelbg, price: 1.500, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "1.200", discountPercentage: "10"),
 Product(name: "Basket of clean towels ", image: ImageUtils.HomeViewImages.towel2, backgroundImage: ImageUtils.HomeViewImages.towelbg2, price: 3.500, quantity: nil, status: "Out of Stock", statusColour: Color.red, statusTextColour: AppColors.primary, discountedPrice: "3.000", discountPercentage: "5"),
 Product(name: "Classic Round Sunglasses", image: ImageUtils.HomeViewImages.towel2, backgroundImage: ImageUtils.HomeViewImages.towelbg3, price: 3.000, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "3.800", discountPercentage: "5")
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
        //          .scaledToFill()
          .frame(width: 120, height: 100)
//          .cornerRadius(15) // Rounded corners
//          .shadow(radius: 5) // Adding shadow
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
//      .frame(width: 150, height: 150)
//      .frame(width: 150, height: 150)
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
        Text("KD \(towel.price)")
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
//      .frame(width: 150, height: 50) // Button size
    }
      //    container
    .padding(.vertical)
    .padding(.horizontal ,5)
      .border(Color.gray.opacity(0.2), width: 1)// Add border to the
      //    container
      .cornerRadius(5) // Ensure rounded corners for the container
    }
  }

let cup: [Product] = [
  Product(name: "Elegant Mug A Black Mug", image: ImageUtils.HomeViewImages.cupp1, backgroundImage: ImageUtils.HomeViewImages.cupbg2, price: 1.500, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "1.200", discountPercentage: "10"),
  Product(name: "Elegant Mug A Creamy Mug", image: ImageUtils.HomeViewImages.cupp2, backgroundImage: ImageUtils.HomeViewImages.cupbg3, price: 3.500, quantity: nil, status: "Out of Stock", statusColour: Color.red, statusTextColour: AppColors.primary, discountedPrice: "3.000", discountPercentage: "5"),
  Product(name: "Elegant Mug A Creamy Mug", image: ImageUtils.HomeViewImages.cupp1, backgroundImage: ImageUtils.HomeViewImages.cupbg, price: 3.00, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "2.80", discountPercentage: "5")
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
        //          .scaledToFill()
          .frame(width: 120, height: 100)
//          .cornerRadius(15) // Rounded corners
//          .shadow(radius: 5) // Adding shadow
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
//      .frame(width: 150, height: 150)
//      .frame(width: 150, height: 150)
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
        Text("KD \(cup.price)")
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
//      .frame(width: 150, height: 50) // Button size
    }
      //    container
    .padding(.vertical)
    .padding(.horizontal ,5)
      .border(Color.gray.opacity(0.2), width: 1)// Add border to the
      //    container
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

let Sora: [Product] = [
 Product(name: "All Type Pencil Case Set", image: "01 1", backgroundImage: "pencil 1", price: 1.500, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "1.200", discountPercentage: "10"),
 Product(name: "Kids Colorful car toy", image:"toy 2-5", backgroundImage: "toy 2-5", price: 3.500, quantity: nil, status: "Out of Stock", statusColour: Color.red, statusTextColour: AppColors.primary, discountedPrice: "3.000", discountPercentage: "5"),
 Product(name: "Kids Colorful car toy", image: "toy 2-5", backgroundImage: "toy 2-5", price: 2.500, quantity: nil, status: "Out of Stock", statusColour: Color.red, statusTextColour: AppColors.primary, discountedPrice: "2.000", discountPercentage: "5"),
]
struct SoraItem: View {
 let Sora: Product
 let addToCartAction: () -> Void
 var body: some View {
  VStack {
   // Container with background, shadow, and border
   ZStack {
    // Background Image (like the blue square in the image)
    Image(Sora.backgroundImage)
     .resizable()
    //     .scaledToFill()
     .frame(width: 120, height: 100)
//     .cornerRadius(15) // Rounded corners
//     .shadow(radius: 5) // Adding shadow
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
    Image(Sora.image)
     .resizable()
     .scaledToFit()
     .frame(width: 90, height: 130)
    // White border around the product image
   }
//   .frame(width: 150, height: 150)
//   .frame(width: 150, height: 150)
       // Add subtle border around the card
   // Product Name
   HStack {
    Text(Sora.name)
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
    Text("KD \(Sora.price)")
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
//   .frame(width: 150, height: 50) // Button size
  }
   //  container
  .padding(.vertical)
  .padding(.horizontal ,5)
   .border(Color.gray.opacity(0.2), width: 1)// Add border to the
   //  container
   .cornerRadius(5) // Ensure rounded corners for the container
  }
 }

let Discount: [Product] = [
 Product(name: "Multiple Kids toys Collection", image: "toy 4", backgroundImage: ImageUtils.HomeViewImages.clothbg2, price: 1.500, quantity: nil, status: "Available", statusColour: Color.green, statusTextColour: AppColors.primary, discountedPrice: "1.200", discountPercentage: "10"),
 Product(name: "Kids Colorful car toy", image: "toy 2-5", backgroundImage: ImageUtils.HomeViewImages.clothbg, price: 3.500, quantity: nil, status: "Out of Stock", statusColour: Color.red, statusTextColour: AppColors.primary, discountedPrice: "3.000", discountPercentage: "5"),
 Product(name: "Kids Colorful car toy", image: "toy 2-5", backgroundImage: ImageUtils.HomeViewImages.clothbg, price: 2.500, quantity: nil, status: "Out of Stock", statusColour: Color.red, statusTextColour: AppColors.primary, discountedPrice: "2.000", discountPercentage: "10"),
]
struct DiscountItem: View {
 let Discount: Product
 let addToCartAction: () -> Void
 var body: some View {
  VStack {
   // Container with background, shadow, and border
   ZStack {
    // Background Image (like the blue square in the image)
    Image(Discount.backgroundImage)
     .resizable()
    //     .scaledToFill()
     .frame(width: 120, height: 100)
//     .cornerRadius(15) // Rounded corners
//     .shadow(radius: 5) // Adding shadow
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
    Image(Discount.image)
     .resizable()
     .scaledToFit()
     .frame(width: 90, height: 130)
    // White border around the product image
   }
//   .frame(width: 150, height: 150)
//   .frame(width: 150, height: 150)
       // Add subtle border around the card
   // Product Name
   HStack {
    Text(Discount.name)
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
    Text("KD \(Discount.price)")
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
//   .frame(width: 150, height: 50) // Button size
  }
   //  container
  .padding(.vertical)
  .padding(.horizontal ,5)
   .border(Color.gray.opacity(0.2), width: 1)// Add border to the
   //  container
   .cornerRadius(5) // Ensure rounded corners for the container
  }
 }
