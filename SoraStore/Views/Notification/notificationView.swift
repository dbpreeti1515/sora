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
                         title: "Big Savings Alert!",
                         message: "Get up to 50% off on your favorite toys & kids’ accessories. Hurry, limited time only",
                         time: "Just Now",
                         iconBackgroundColor: AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.cnfrm,
                         title: "Order Delivered!",
                         message: "Yay! Your order #12345 has been delivered. We hope your little one loves it!  Let us know what you think!",
                         time: "30min ago",
                         iconBackgroundColor: AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.saving,
                         title: "New Arrivals Just Landed!",
                         message: "Discover the latest toys & trendy accessories for your little ones. Shop now!",
                         time: "2hr ago",
                         iconBackgroundColor: AppColors.primary),
  
    ]
    
    var body: some View {
        VStack {
            HeaderView(title: "Notification")
                ScrollView {
                    VStack() {
                        
                        ForEach(notifications) { item in
                            NotificationCard(item: item)
                        }
                    }
                    .padding()
                }
                .navigationBarHidden(true)
        }
        .navigationBarBackButtonHidden(true) // Hide the back button
        .navigationBarHidden(true)
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                    Color.clear
                        .frame(height: 0)
                        .background(Color.white)
                }
    }
    
}

struct NotificationCard: View {
    let item: NotificationItem
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
   
    var body: some View {
       
        HStack(alignment: .top, spacing: 12) {
   
                Image(item.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: w * 0.096,height: w * 0.096)

            
            VStack(alignment: .leading, spacing: 6) {
               
                MyMontserratText(
                    text: item.title,
                    fontSize: w * 0.03734,
                    color: .black,
                    fontWeight: .medium
                )

                MyMontserratText(
                    text: item.message,
                    fontSize: w * 0.032,
                    color: .black,
                    fontWeight: .medium
                )
            }
            Spacer()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
      
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius:  w * 0.0427, x: 12, y: 12)
        .cornerRadius(w * 0.0427)
        .overlay {
          RoundedRectangle(cornerRadius: w * 0.0427)
            .stroke(AppColors.primaryLight, lineWidth: 1)
        }

    }
}

#Preview {
    notificationView()
}
