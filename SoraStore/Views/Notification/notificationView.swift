import SwiftUI


struct notificationView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = NotificationViewModel()
    @EnvironmentObject var router:AppRouter
    var body: some View  {

        VStack {
            HeaderView(title: "Notifications")
            ScrollView(showsIndicators: false) {
                  if SessionManager.shared.isLoggedIn {
                      VStack {
                          if let notificationList = viewModel.notificationResponse?.data, notificationList.isEmpty {
                              NotificationEmptyStateView()
                          } else if let notificationList = viewModel.notificationResponse?.data, !notificationList.isEmpty  {
                              ForEach(notificationList, id: \.id) { item in
                                  NotificationCard(item: item)
                                      .id(item.id)
                                      .onTapGesture {
                                          if item.order_id != nil {
                                              router.navigate(to: .orderDetailView(orderId: item.order_id?.description))
                                          }
                                    }
                              }
                          } else if !viewModel.errorMessage.isEmpty {
                              ErrorMessageView(message: viewModel.errorMessage)
                          }
                      }
                      .padding([.horizontal, .vertical])
                  } else if SessionManager.shared.isGuest {
                      LoginRequiredView {
                          router.navigate(to: .changeAccount)
                      }
                  }
         
            }
            .refreshable {
                if SessionManager.shared.isLoggedIn {
                    Task {
                        await viewModel.fetchNotification { status in }
                    }
                }
            }
            .tint(AppColors.primary)
           
        }
        .enableSwipeBack()
        .onAppear {
            if SessionManager.shared.isLoggedIn {
                Task {
                    await viewModel.fetchNotification { status in }
                }
            }
        }
        .noInternetOverlay(onRetry: {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
               if NetworkMonitor.shared.isConnected {
                   // maybe refresh your API or UI here
                   if SessionManager.shared.isLoggedIn {
                       Task {
                           await viewModel.fetchNotification { status in }
                       }
                   }
               }
        })
        .navigationBarHidden(true) // Hide the default NavigationView bar
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea()) // White background for the entire screen
    }
}

struct NotificationCard: View {
    let item: NotificationModel?
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
   
    var body: some View {
       
        HStack(alignment: .top, spacing: w *  0.0266) {
            
          
            if item?.order_id == nil {
                Image("imgNotificaitonList")
                    .padding(w * 0.0214)
                    .frame(width: w * 0.096,height: w * 0.096)
                    .background(AppColors.primary.opacity(0.05))
                    .clipShape(Circle())
            } else {
                Image("imgOrderSide")
                    .padding(w * 0.0214)
                    .frame(width: w * 0.096,height: w * 0.096)
                    .background(AppColors.primary.opacity(0.05))
                    .clipShape(Circle())
            }
    
            
            VStack(alignment: .leading, spacing: w * 0.032) {
                MyMontserratText(
                    text: item?.title ?? "",
                    fontSize: w * 0.03734,
                    color: .black,
                    fontWeight: .medium
                )
           
                MyMontserratText(
                    text: item?.message ?? "",
                    fontSize: w * 0.032,
                    color: AppColors.threeText,
                    fontWeight: .regular
                )
                MyMontserratText(
                    text: item?.timeAgo ?? "",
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
       
        .overlay {
          RoundedRectangle(cornerRadius: w * 0.0427)
            .stroke(AppColors.primaryLight, lineWidth: 1)
        }
        .cornerRadius(w * 0.0427)
    }
}

#Preview {
    notificationView()
}
