import SwiftUI


struct CategoryView: View {
    @StateObject private var viewModel = CategoryViewModel()
    @EnvironmentObject var router: AppRouter
    var body: some View {
        NavigationView {
          
            ZStack {
                
                
                
                ScrollView {
                    MyMontserratText(text: "Categories",fontSize: 18,color: .black, fontWeight: .black).padding(10)
                    
                    
                    
                        
                        
                        
                        VStack {
                        
                        if viewModel.isLoading {
                            VStack(spacing: 16) {
                                ForEach(0..<6, id: \.self) { _ in
                                    ShimmerView(cornerRadius: 15, height: h * 0.15)
                                        .padding(.horizontal)
                                }
                            }
                        } else if !viewModel.errorMessage.isEmpty {
                            ErrorMessageView(message: viewModel.errorMessage)
                        }else if let category = viewModel.category, let data = category.data, !data.isEmpty {
                            
                            VStack(spacing: 15) {
                                ForEach(viewModel.category?.data ?? [], id: \.name) { category in
                                    CategoryCardView(category: category) {
                                        // Navigate to CategoryDetailView using AppRouter
                                        router.navigate(to: .categoryDetailview(category:category.name, id: "\(category.id)"))
                                    }
                                    
                                }
                            }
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




#Preview {
    CategoryView()
}
