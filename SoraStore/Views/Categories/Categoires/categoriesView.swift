import SwiftUI

struct CategoryView: View {
    @StateObject private var viewModel = CategoriesViewModel()
    @EnvironmentObject var router: AppRouter
    @StateObject var localizationManager = LocalizationManager.shared
    
    var body: some View {
        VStack {
            HeaderTitleView(title: "Categories")
            
            ScrollView(showsIndicators: false) {
                VStack {
                    // 🔄 Loading shimmer only when initial data is not loaded
                    if viewModel.isLoading && viewModel.categoryData?.isEmpty ?? true {
                        shimmerView
                    }
                    
                    // ❌ Show error if any
                    else if !viewModel.errorMessage.isEmpty {
                        ErrorMessageView(message: viewModel.errorMessage)
                    }

                    // ✅ Actual content
                    else if let data = viewModel.categoryData, !data.isEmpty {
                        LazyVStack(spacing: 15) {
                            ForEach(data.indices, id: \.self) { index in
                                let category = data[index]
                                
                                Button {
                                    router.navigate(to: .categoryDetailview(category: category))
                                } label: {
                                    CategoryCardView(category: category)
                                }
                                .onAppear {
                                    // 🧠 Trigger pagination only on last item
                                    if index == data.count - 1,
                                       let meta = viewModel.meta,
                                       viewModel.currentPage < (meta.totalPages ?? 1),
                                       !viewModel.isLoading {
                                        Task {
                                            await viewModel.loadNextPage { _ in }
                                        }
                                    }
                                }
                            }

                            // ⏳ Show loading more indicator at bottom
                            if viewModel.isLoading && !(viewModel.categoryData?.isEmpty ?? false) {
                                ProgressView()
                                    .padding(.top, 10)
                            }
                        }
                    }

                    // 🔁 Just in case data is nil (edge case)
                    else {
                        shimmerView
                    }
                }
                .padding(.bottom, 16)
            }
        }
        // .navigationBarBackButtonHidden(true)
        .background(ignoresSafeAreaEdges: .top)
        .safeAreaInset(edge: .top) {
            Color.clear.frame(height: 0)
        }
        .onChange(of: localizationManager.currentLanguage) {oldValue, newLang in
            print("🔄 Language changed to \(newLang)")
               Task {
                   await viewModel.resetAndReload { status in
                       
                   }
               }
        }
        
        .refreshable {
           // viewModel.meta?.currentPage = 1
            Task {
                await viewModel.resetAndReload { status in
                    
                }
            }
           
        }
        .task {
            await apiCall()
        }
    }

    var shimmerView: some View {
        VStack(spacing: 15) {
            ForEach(0..<6, id: \.self) { _ in
                ShimmerView()
                    .frame(height: h * 0.15)
                    .padding(.horizontal)
            }
        }
    }

    func apiCall(forceRefresh: Bool = false) async {
        await viewModel.getCategory(forceRefresh: forceRefresh) { _ in }
    }
}


#Preview {
    CategoryView()
}
