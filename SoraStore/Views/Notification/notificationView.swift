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
                         time: "10 hr ago",
                         iconBackgroundColor: AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.cnfrm,
                         title: "Order Delivered!",
                         message: "Yay! Your order #12345 has been delivered. We hope your little one loves it!  Let us know what you think!",
                         time: "Yesterday",
                         iconBackgroundColor: AppColors.primary),
        
        NotificationItem(icon: ImageUtils.Notificationscreen.saving,
                         title: "New Arrivals Just Landed!",
                         message: "Discover the latest toys & trendy accessories for your little ones. Shop now!",
                         time: "Yesterday",
                         iconBackgroundColor: AppColors.primary),
  
    ]
    
    var body: some View {
        VStack {
            HeaderView(title: "Notifications")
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
       
        HStack(alignment: .top, spacing: w *  0.0266) {
   
                Image(item.icon)
                    .padding(w * 0.0214)
                    .frame(width: w * 0.096,height: w * 0.096)
                    .background(AppColors.primary.opacity(0.05))
                    .clipShape(Circle())
//            Image(item.icon)
//                .resizable()
//                .padding(w * 0.0214)
//                .background(AppColors.primary.opacity(0.05))
//                .clipShape(Circle())

            
            VStack(alignment: .leading, spacing: w * 0.032) {
               
                MyMontserratText(
                    text: item.title,
                    fontSize: w * 0.03734,
                    color: .black,
                    fontWeight: .medium
                )

                MyMontserratText(
                    text: item.message,
                    fontSize: w * 0.032,
                    color: AppColors.threeText,
                    fontWeight: .regular
                )
                MyMontserratText(
                    text: item.time,
                    fontSize: w * 0.032,
                    color: AppColors.threeText,
                    fontWeight: .regular
                )
            }
            Spacer()
        }
        .padding(.vertical, w * 0.032)
        .padding(.horizontal, w * 0.0214)
      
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
