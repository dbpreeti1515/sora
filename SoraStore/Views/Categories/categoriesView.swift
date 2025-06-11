import SwiftUI

struct CategoryView: View {
    var categories = [
        (name: "Toys & Plushies", icon: ImageUtils.CategoryViewImages.kidtoysplushies, backgroundImage: ImageUtils.CategoryViewImages.ToysPlushies),
        (name: "Boy’s & Girl’s Pajamas", icon: ImageUtils.CategoryViewImages.kidboysgirlspajamas, backgroundImage: ImageUtils.CategoryViewImages.BoysPajamas),
        (name: "Baby Essentials", icon: ImageUtils.CategoryViewImages.kidbabyEssential, backgroundImage: ImageUtils.CategoryViewImages.BabyEssentials),
        (name: "Cups & Mugs", icon: ImageUtils.CategoryViewImages.kidcupsmug, backgroundImage: ImageUtils.CategoryViewImages.cupMugBg),
        (name: "Shoes & Socks", icon: ImageUtils.CategoryViewImages.kidshoes, backgroundImage: ImageUtils.CategoryViewImages.ShoesSocks),
        (name: "Towels", icon: ImageUtils.CategoryViewImages.kidtowel, backgroundImage: ImageUtils.CategoryViewImages.Towels),
        (name: "School Supplies", icon: ImageUtils.CategoryViewImages.kidSchoolSupp, backgroundImage: ImageUtils.CategoryViewImages.SchoolSupplies),
        (name: "Accessories", icon: ImageUtils.CategoryViewImages.kidassessories, backgroundImage: ImageUtils.CategoryViewImages.Accessories),
        (name: "Gift Packs", icon: ImageUtils.CategoryViewImages.kidgift, backgroundImage: ImageUtils.CategoryViewImages.GiftsPacks),
        (name: "Special Offers", icon: ImageUtils.CategoryViewImages.kidoffer, backgroundImage: ImageUtils.CategoryViewImages.SpecialOffer)
    ]
    @EnvironmentObject var router: AppRouter
    var body: some View {
        NavigationView {
          
            ScrollView {
                Text("Categories")
                    .font(TextStyle.Small18.font)
                    .foregroundColor(.black)
                    .padding(10)
                VStack(spacing: 15) {
                           ForEach(categories, id: \.name) { category in
                               Button(action: {
                                   // Navigate to CategoryDetailView using AppRouter
                                   router.navigate(to: .categoryDetailview(categoryName: category.name))
                               }) {
                                   ZStack {
                                       // Background Image
                                       Image(category.backgroundImage)
                                           .resizable()
                                           .scaledToFill()
                                           .cornerRadius(15)
                                           .clipped()
                                       
                                       GeometryReader { geometry in
                                           HStack {
                                               // Category name on the left (40% width)
                                               VStack(alignment: .leading) {
                                                   Spacer()
                                                   Text(category.name)
                                                       .font(TextStyle.MediumBobble.font)
                                                       .fontWeight(.bold)
                                                       .foregroundColor(.black)
                                                       .multilineTextAlignment(.leading) // Allow text to break into multiple lines
                                                       .lineLimit(nil) // Allow unlimited lines to break naturally
                                                       .padding(.top, 10)
                                                   Spacer()
                                               }
                                               .frame(width: geometry.size.width * 0.40, alignment: .leading) // 40% of the width for name section
                                               .padding(.leading, 20)
                                               
                                               Spacer()
                                               
                                               // Icon in a white circle on the right (30% width)
                                               Circle()
                                                   .fill(Color.white)
                                                   .frame(width: geometry.size.width * 0.25, height: geometry.size.height * 0.6) // 30% of the width for circle
                                                   .overlay(
                                                       Image(category.icon)
                                                           .resizable()
                                                           .scaledToFit()
                                                           .frame(width: geometry.size.width * 0.13, height: geometry.size.width * 0.2) // Icon size inside the circle
                                                   )
                                                   .padding(.trailing, 20)
                                           }
                                       }
                                   }
                                   .padding(.horizontal, 15)
                               }
                           }
                       }
                   }
//                VStack(spacing: 15) {
//                    ForEach(categories, id: \.name) { category in
//                        NavigationLink(destination: CategoryDetailView(categoryName: category.name)) {
//                            ZStack {
//                                // Background Image
//                                Image(category.backgroundImage)
//                                    .resizable()
//                                    .scaledToFill()
//                                    .cornerRadius(15)
//                                    .clipped()
//                                
//                                GeometryReader { geometry in
//                                    HStack {
//                                        // Category name on the left (40% width)
//                                        VStack(alignment: .leading) {
//                                            Spacer()
//                                            Text(category.name)
//                                                .font(TextStyle.MediumBobble.font)
//                                                .fontWeight(.bold)
//                                                .foregroundColor(.black)
//                                                .multilineTextAlignment(.leading) // Allow text to break into multiple lines
//                                                .lineLimit(nil) // Allow unlimited lines to break naturally
//                                                .padding(.top, 10)
//                                            Spacer()
//                                        }
//                                        .frame(width: geometry.size.width * 0.40, alignment: .leading) // 40% of the width for name section
//                                        .padding(.leading, 20)
//                                        
//                                        Spacer()
//                                        
//                                        // Icon in a white circle on the right (30% width)
//                                        Circle()
//                                            .fill(Color.white)
//                                            .frame(width: geometry.size.width * 0.25, height: geometry.size.height * 0.6) // 30% of the width for circle
//                                            .overlay(
//                                                Image(category.icon)
//                                                    .resizable()
//                                                    .scaledToFit()
//                                                    .frame(width: geometry.size.width * 0.13, height: geometry.size.width * 0.2) // Icon size inside the circle
//                                            )
//                                            .padding(.trailing, 20)
//                                    }
//                                }
//                            }
//                            .padding(.horizontal, 15)
//                        }
//                    }
//                }
            }
            .background(ignoresSafeAreaEdges: .top)
           // .navigationTitle("Categories")
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                        Color.clear
                            .frame(height: 0)
                            .background(Color.white)
                    }
            .frame(alignment: .center)
        }
    }


// New CategoryDetailView
//struct CategoryDetailView: View {
//    var categoryName: String
//    
//    var body: some View {
//        VStack {
//            Text("Detail View for \(categoryName)")
//                .font(.largeTitle)
//                .padding()
//            
//            // You can add more content for each category's detail here
//        }
//        .navigationTitle(categoryName)
////        .frame(alignment: .center)
//    }
//}

#Preview {
    CategoryView()
}
