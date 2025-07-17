import SwiftUI

struct CategoryView: View {
    @StateObject private var viewModel = CategoriesViewModel()
    @EnvironmentObject var router: AppRouter

    var body: some View {

        VStack {
            HeaderTitleView(title: "Categories")
            ScrollView {
                VStack {
                    if viewModel.isLoading {
                        VStack(spacing: 15) {
                            ForEach(0..<6, id: \.self) { _ in
                                ShimmerView().frame(height: h * 0.15)
                                    .padding(.horizontal)
                            }
                        }
                    } else if !viewModel.errorMessage.isEmpty {
                        ErrorMessageView(message: viewModel.errorMessage)
                    } else if let data = viewModel.categoryData, !data.isEmpty {
                        LazyVStack(spacing: 15) {
                            ForEach(data) { category in
                                Button {
                                    router.navigate(to: .categoryDetailview(category: category))
                                } label: {
                                    CategoryCardView(category: category)
                                }

                            }
                        }
                    } else {
                        VStack(spacing: 15) {
                            ForEach(0..<6, id: \.self) { _ in
                                ShimmerView().frame(height: h * 0.15)
                                    .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.bottom , w * 0.05)
            }
        
        }
        .background(ignoresSafeAreaEdges: .top)
        .frame(alignment: .center)
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(Color.white)
        }
        .refreshable {
           // viewModel.categoryData = nil
            Task {
                await apiCall(forceRefresh: true)
            }
           
        }
        .task {
            await apiCall()
        }

    }

    func apiCall(forceRefresh: Bool = false) async {
        await viewModel.getCategory(forceRefresh: forceRefresh) { status in
            if status {
                debugPrint("Category fetch Success at \(Date())")
            } else {
                debugPrint("Category fetch Failure at \(Date())")
            }
        }
    }
}



#Preview {
    CategoryView()
}
