import SwiftUI

struct NotificationItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let message: String
    let time: String
    let iconBackgroundColor: Color
}


struct notificationView: View {
    @Environment(\.presentationMode) var presentationMode
    let notifications: [NotificationItem] = [
        NotificationItem(icon: ImageUtils.Notificationscreen.welc,
                         title: "Welcome to Sora!",
                         message: "We’re so happy you’re here! Explore a world of fun toys & kids' accessories. Start shopping now!",
                         time: "Just Now",
                         iconBackgroundColor: AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.cnfrm,
                         title: "Order Confirmed!",
                         message: "Thank you for shopping with Sora! Your order #12345 has been placed successfully. We’ll update you when it’s on the way!",
                         time: "30min ago",
                         iconBackgroundColor: AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.deleiverd,
                         title: "Order Delivered!",
                         message: "Yay! Your order #12345 has been delivered. We hope your little one loves it! Let us know what you think!",
                         time: "2hr ago",
                         iconBackgroundColor: AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.saving,
                         title: "Big Savings Alert!",
                         message: "Get up to 50% off on your favorite toys & kids’ accessories. Hurry, limited time only",
                         time: "10hr ago",
                         iconBackgroundColor:AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.deleiverd,
                         title: "New Arrivals Just Landed!",
                         message: "Discover the latest toys & trendy accessories for your little ones. Shop now!",
                         time: "Yesterday",
                         iconBackgroundColor: AppColors.primary)
    ]
    
    var body: some View
   
    {
        ScrollView {
            VStack() {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(ImageUtils.ProductViewImage.leftArrow)
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.07, height: h * 0.04)
//                            .padding(5)
                            .background(AppColors.primaryLight)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text("Notifications")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                    
                    Spacer()
                }
                ForEach(notifications) { item in
                    NotificationCard(item: item)
                }
            }
            .padding()
        }
        .navigationBarHidden(true)
    }
}

struct NotificationCard: View {
    let item: NotificationItem
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
   
    var body: some View {
       
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(item.iconBackgroundColor)
                    .frame(width: w/8, height: h/18)
                Image(item.icon)
                    .resizable()
                    .scaledToFit()
//                    .background(AppColors.categoryGold)
                    .frame(width: w/8,height: h/25)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(item.message)
                    .font(.subheadline)
                    .foregroundColor(.black.opacity(0.75))
                
                Text(item.time)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding(.vertical)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    notificationView()
}
