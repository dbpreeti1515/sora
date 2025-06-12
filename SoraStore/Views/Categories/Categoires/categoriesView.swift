import SwiftUI


struct CategoryView: View {
    @StateObject private var viewModel = CategoryViewModel()
    @EnvironmentObject var router: AppRouter
    var body: some View {
        NavigationView {
          
            ZStack {
                
                ScrollView {
                    MyMontserratText(text: "Categories",fontSize: 18,color: .black, fontWeight: .black).padding(10)
                    ZStack {
                        VStack(spacing: 15) {
                            ForEach(viewModel.category?.data ?? [], id: \.name) { category in
                                CategoryCardView(category: category) {
                                    // Navigate to CategoryDetailView using AppRouter
                                    router.navigate(to: .categoryDetailview(category:category.name, id: "\(category.id)"))
                                }
                                    
                            }
                         }
                        if viewModel.isLoading {
                            VStack(spacing: 16) {
                                  ForEach(0..<6, id: \.self) { _ in
                                      ShimmerView(cornerRadius: 15, height: 120)
                                          .padding(.horizontal)
                                  }
                              }
                        }
                        
                        if !viewModel.errorMessage.isEmpty {
                            ErrorMessageView(message: viewModel.errorMessage)
                        }
                    }
                    
                       }
                .refreshable {
                    Task {
                        await apiCall()
                    }
                }
                    .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                            Color.clear
                                .frame(height: 0)
                                .background(Color.white)
                        }
                
               
                }
                .background(ignoresSafeAreaEdges: .top)
                .frame(alignment: .center)
            
        
            
          }
   
        .task {
            await apiCall()
        }
      }
    func apiCall() async {
        await viewModel.getCategory { status in
            if status {
                debugPrint("Category fetch Success:")
            } else {
                debugPrint("Category fetch Failer:")
            }
        }
    }
    
}



struct CategoryCardView: View {
    let category: CartCategory
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
            
                ImageView(urlString: category.backgroundImage)
                  .frame(height: 150)
                    .cornerRadius(15)
                    .clipped()

                GeometryReader { geometry in
                    HStack {
                        VStack(alignment: .leading) {
                            Spacer()
                            Text(category.name)
                                .font(TextStyle.MediumBobble.font)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                                .multilineTextAlignment(.leading)
                                .lineLimit(nil)
                                .padding(.top, 10)
                            Spacer()
                        }
                        .frame(width: geometry.size.width * 0.40, alignment: .leading)
                        .padding(.leading, 20)

                        Spacer()
                        
                   

                        Circle()
                            .fill(Color.white)
                            .frame(width: geometry.size.width * 0.25,
                                   height: geometry.size.height * 0.6)
                            .overlay(
                                ImageView(urlString: category.icon)
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.13,
                                           height: geometry.size.width * 0.2)
                            
                            )
                            .padding(.trailing, 20)
                    }
                }
            }
            .frame(height: 150)
            .padding(.horizontal, 15)
        }
    }
}

#Preview {
    CategoryView()
}
