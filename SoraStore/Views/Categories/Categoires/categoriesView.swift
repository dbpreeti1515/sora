import SwiftUI

struct CategoryView: View {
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
                
                if newLoader {
                    Color.white
                        .ignoresSafeArea()
                        .opacity(overlayOpacity) // Apply opacity to the entire overlay
                        .overlay(
                            VStack {
                                LottieView1("loading_animation")
                                    .frame(width: 300, height: 300) .transition(.opacity) // This transition applies when 'newLoader' changes
                                   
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
        
        .refreshable {
            overlayOpacity = 1.0
            newLoader = true
           // viewModel.meta?.currentPage = 1
            Task {
                await viewModel.resetAndReload { status in
                    
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                    withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                        overlayOpacity = 0.0 // Start the fade-out animation
                    }

                    // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                    // This duration should match or be slightly longer than the 'withAnimation' duration.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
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
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                    overlayOpacity = 0.0 // Start the fade-out animation
                }

                // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                // This duration should match or be slightly longer than the 'withAnimation' duration.
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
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
    CategoryView()
}
