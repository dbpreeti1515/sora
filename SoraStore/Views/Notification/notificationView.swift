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
            ImageView(urlString: item?.image ?? "")
                                .scaledToFit()
                                .background(AppColors.categoryGold)
                                .frame(width: w/8,height: h/25)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item?.title ?? "")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(item?.message ?? "")
                    .font(.subheadline)
                    .foregroundColor(.black.opacity(0.75))
                
                Text(item?.timeAgo ?? "")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
            .padding(.vertical, h * 0.012)
              .padding(.horizontal, w * 0.025)
              //.frame(width: w * 0.43    , height: h * 0.3256) // ✅ Fixed width and height
              .background(Color.white) // Ensure a white background behind the card
              .cornerRadius(17) // Apply corner radius to the outermost container
              .shadow(color: Color.black.opacity(0.05), radius: 9, x: 1, y: 5)
              .overlay(
                  RoundedRectangle(cornerRadius: 17) // Apply rounded corners to the border
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1.8)
                  // Apply border to the container
              )
    }
}

#Preview {
    notificationView()
}
