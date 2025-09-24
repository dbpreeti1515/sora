import SwiftUI

struct CategoryView: View {
    @Binding var selectedTab: Int
    @StateObject private var viewModel = CategoriesViewModel()
    @EnvironmentObject var router: AppRouter
    @StateObject var localizationManager = LocalizationManager.shared
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false

    var body: some View {
        VStack {
            HeaderTitleView(title: "Categories")
            
            
            ZStack{
                ScrollView(showsIndicators: false) {
                    VStack {
                        // 🔄 Loading shimmer only when initial data is not loaded
                        if viewModel.isLoading && viewModel.categoryData?.isEmpty ?? true {
                            shimmerView
                        } else if !viewModel.errorMessage.isEmpty {
                            EmptyCategoryViewNew()
                        } else if let data = viewModel.categoryData, !data.isEmpty {
                            LazyVStack(spacing: 15) {
                                ForEach(data.indices, id: \.self) { index in
                                    let category = data[index]
                                    
                                    Button {
                                        NavigationCallbackManager.shared.onMyOrderCompletion = {
                                                     selectedTab = 0
                                          }
                                        router.navigate(to: .categoryDetailview(category: category))
                                    } label: {
                                        CategoryCardView(category: category)
                                            .id(category.id)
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
                        } else if let data = viewModel.categoryData, data.isEmpty {
                            EmptyCategoryViewNew()
                        }

                    }
                    .padding(.bottom, 16)
                }
                
                if newLoader {
                    Color.white
                        .ignoresSafeArea()
                        .opacity(overlayOpacity) // Apply opacity to the entire overlay
                        .overlay(
                            VStack {
                                LottieView1(localizationManager.currentLanguage == "ar" ? "loaderArabic" : "loading_animation")
                                    .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                   
                            }
                        )
                        .transition(.opacity) // This transition applies when 'newLoader' changes
                        .zIndex(1)
                }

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
        .noInternetOverlay(onRetry: {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
               if NetworkMonitor.shared.isConnected {
                   // maybe refresh your API or UI here
                   await apiCall()
               }
        })
        
        .refreshable {
            overlayOpacity = 1.0
            newLoader = true
           // viewModel.meta?.currentPage = 1
            Task {
                await viewModel.resetAndReload { status in
                    
                }
                DispatchQueue.main.asyncAfter(deadline: .now() +  0.9) { // Matches fade-out duration
                    withAnimation(.easeInOut(duration: 0.1)) {
                        overlayOpacity = 1.0
                        newLoader = false // Remove the loader entirely
                    }
                }
            }
        }
        
        .task {
            guard !hasLoaded else { return }
            hasLoaded = true
            await apiCall()
            overlayOpacity = 1.0
            newLoader = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() +  0.9) { // Matches fade-out duration
                withAnimation(.easeInOut(duration: 0.1)) {
                    overlayOpacity = 1.0
                    newLoader = false // Remove the loader entirely
                }
            }
        }
    }
    
    func apiCall() {
        overlayOpacity = 1.0
        newLoader = true
       // viewModel.meta?.currentPage = 1
        Task {
            await viewModel.resetAndReload { status in
            }
            DispatchQueue.main.asyncAfter(deadline: .now() +  0.9) { // Matches fade-out duration
                withAnimation(.easeInOut(duration: 0.1)) {
                    overlayOpacity = 1.0
                    newLoader = false // Remove the loader entirely
                }
            }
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
    CategoryView(selectedTab: .constant(0))
}
