import SwiftUI


struct notificationView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = NotificationViewModel()
    
    var body: some View
   
    {
        
        VStack {
            HeaderView(title: "Notifications")
            ScrollView {
                    if viewModel.isLoading {
                        VStack(spacing: 10) {
                           // LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                                ForEach(0..<8, id: \.self) { _ in
                                    ProductCardShimmer()
                                       
                                }
                           // }
                        }
                        .padding(.horizontal, w * 0.04)
                    } else {
                        ForEach(viewModel.notificationResponse?.data ?? [], id: \.id) { item in
                            NotificationCard(item: item)
                        }
                    }
            }
            
            .padding([.horizontal, .vertical])
        }
       .onAppear {
            Task {
                await viewModel.fetchNotification { status in }
            }
        }
        
        .navigationBarHidden(true)
    }
}

struct NotificationCard: View {
    let item: NotificationModel?
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
   
    var body: some View {
       
        HStack(alignment: .top, spacing: 12) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 12)
//                    .fill(item.iconBackgroundColor)
//                    .frame(width: w/8, height: h/18)
//                Image(item.icon)
//                    .resizable()
//                    .scaledToFit()
////                    .background(AppColors.categoryGold)
//                    .frame(width: w/8,height: h/25)
//            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item?.title ?? "")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(item?.message ?? "")
                    .font(.subheadline)
                    .foregroundColor(.black.opacity(0.75))
                
                Text(item?.created_at ?? "")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding([.vertical , .horizontal])
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    notificationView()
}
