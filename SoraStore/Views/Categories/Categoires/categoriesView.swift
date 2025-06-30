import SwiftUI

struct CategoryView: View {
    @StateObject private var viewModel = CategoriesViewModel()
    @EnvironmentObject var router: AppRouter

    var body: some View {
        VStack {
            MyMontserratText(text: "Categories", fontSize: 18, color: .black, fontWeight: .black)
                .padding(10)
            ScrollView {
                VStack {
                    if viewModel.isLoading {
                        VStack(spacing: 16) {
                            ForEach(0..<6, id: \.self) { _ in
                                ShimmerView().frame(height: h * 0.15)
                                    .padding(.horizontal)
                            }
                        }
                    } else if !viewModel.errorMessage.isEmpty {
                        ErrorMessageView(message: viewModel.errorMessage)
                    } else if let data = viewModel.categoryData, !data.isEmpty {
                        LazyVStack(spacing: 15) {
                            ForEach(data, id: \.name) { category in
                                CategoryCardView(category: category) {
                                    router.navigate(to: .categoryDetailview(category: category))
                                  //  router.setRoot(.mainApp)
                                }
                            }
                        }
                    } else {
                        VStack(spacing: 16) {
                            ForEach(0..<6, id: \.self) { _ in
                                ShimmerView().frame(height: h * 0.15)
                                    .padding(.horizontal)
                            }
                        }
                    }
                }
            }
            .refreshable {
                await apiCall(forceRefresh: true)
            }
        }
        .background(ignoresSafeAreaEdges: .top)
        .frame(alignment: .center)
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(Color.white)
        }
        .task {
            await apiCall()
        }
        .onDisappear {
            Task {
                viewModel.cancelAllTasks()
                print("CategoryView disappeared, memory released at \(Date())")
            }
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
