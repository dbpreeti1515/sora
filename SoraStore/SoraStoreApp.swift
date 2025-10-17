//
//  SoraStoreApp.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 21/04/25.
//
import SwiftUI
import SwiftData
import FirebaseCore
import UserNotifications
import FirebaseMessaging
import GoogleSignIn
import SDWebImageSVGCoder
import MFSDK

@main
struct SoraStoreApp: App {
    @StateObject private var localizationManager = LocalizationManager.shared
    
    @StateObject private var appRouter = AppRouter()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject var pushManager = PushNotificationManager.shared
 

//    var sharedModelContainer: ModelContainer = {
//        let schema = Schema([Item.self])
//        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
//
//        do {
//            return try ModelContainer(for: schema, configurations: [modelConfiguration])
//        } catch {
//            fatalError("Could not create ModelContainer: \(error)")
//        }
//    }()
    
    init() {
          let SVGCoder = SDImageSVGCoder.shared
          SDImageCodersManager.shared.addCoder(SVGCoder)
        SDImageCache.shared.config.shouldCacheImagesInMemory = true
        SDImageCache.shared.config.maxDiskSize = 2 * 1024 * 1024 * 1024 // 500 MB
        SDImageCache.shared.config.maxMemoryCost = 200 * 1024 * 1024
        SDImageCache.shared.config.diskCacheExpireType = .accessDate
        
      }

    var body: some Scene {
        WindowGroup {
            ZStack {
               // SwipeBackEnabler()
                NavigationStack(path: $appRouter.path) {
                    appRouter.view(for: appRouter.currentRoot)
                        .navigationDestination(for: AppRoute.self) { route in
                            appRouter.view(for: route)
                        }
                        .sheet(item: $appRouter.sheetRoute) { route in
                            appRouter.view(for: route)
                        }
                        .fullScreenCover(item: $appRouter.fullScreenCoverRoute) { route in
                            appRouter.view(for: route)
                        }
                }
                .environmentObject(appRouter)
                .environmentObject(pushManager)
                .environmentObject(localizationManager)
              
                .environment(\.managedObjectContext, CoreDataManager.shared.context)
                .environment(\.locale, Locale(identifier: localizationManager.currentLanguage))
                .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
               
                GlobalLoaderView()
                GlobalLoaderView2()
                AppSnackBarView()
                //GlobalNoInternetView()
            }
            .onAppear {
                
               
                pushManager.requestPermission()
            }
           
            
           
        }
       // .modelContainer(sharedModelContainer)
    }
}


class PushNotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = PushNotificationManager()

    @Published var payload: NotificationPayload?

    func requestPermission() {
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("❌ Notification permission error: \(error.localizedDescription)")
            } else {
                print("✅ Notification permission granted: \(granted)")
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }

    // MARK: Handle notification received while app is in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("🔔 Foreground Notification: \(notification.request.content.userInfo)")
        let userInfo = notification.request.content.userInfo
        print("📲 Notification tapped: \(userInfo)")
//        
//        if let screen = userInfo["screen"] as? String,
//           let orderId = userInfo["orderId"] as? String {
////            DispatchQueue.main.async {
////                self.payload = NotificationPayload(screen: screen, orderId: orderId)
////            }
//        }
        completionHandler([.banner, .sound, .badge])
    }

    // MARK: Handle notification tap
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                  didReceive response: UNNotificationResponse,
                                  withCompletionHandler completionHandler: @escaping () -> Void) {
          let userInfo = response.notification.request.content.userInfo
          print("📲 Notification tapped: \(userInfo)")
          
          if let screen = userInfo["screen"] as? String,
             let orderId = userInfo["orderId"] as? String {
              DispatchQueue.main.async {
                  self.payload = NotificationPayload(screen: screen, orderId: orderId)
              }
          }
          completionHandler()
      }
}

struct NotificationPayload: Equatable {
    let screen: String
    let orderId: String
}

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
    static var sharedRouter: AppRouter?
    
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
      
      FirebaseApp.configure()
      
      // Set Messaging delegate to receive FCM token
        Messaging.messaging().delegate = self
       // MFSettings.shared.configure(token: APIConstants.mfTokenTest, country: .kuwait, environment: .test)
        MFSettings.shared.configure(token: APIConstants.mfTokenLive, country: .kuwait, environment: .live)
     
          let customColor = UIColor(hex: "#8A4C3D")
          let them = MFTheme(navigationTintColor: customColor, navigationBarTintColor: .white, navigationTitle: "Payment", cancelButtonTitle: "Cancel")
          MFSettings.shared.setTheme(theme: them)	
  
      
      // Request authorization for notifications
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                print("Permission granted: \(granted)")
                if let error = error {
                    print("Notification permission error: \(error.localizedDescription)")
                }
            }

            // Register for remote notifications (APNs)
            // This will trigger the didRegisterForRemoteNotificationsWithDeviceToken callback
            UIApplication.shared.registerForRemoteNotifications()

            // Set the delegate for handling incoming notifications while the app is in the foreground
        UNUserNotificationCenter.current().delegate = self
       return true
    }
    
        func application(_ app: UIApplication, open url: URL,
                        options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
           return GIDSignIn.sharedInstance.handle(url)
       }
    
    // MARK: - Remote Notification Registration Callbacks

       // Called when the app successfully registers with APNs and receives a device token
       func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
           Messaging.messaging().apnsToken = deviceToken
           let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
           print("Device Token: \(token)")
           // TODO: Send this device token to your backend server
       }

       // Called when the app fails to register with APNs
       func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
           print("Failed to get token, error: \(error.localizedDescription)")
       }

       // MARK: - UNUserNotificationCenterDelegate (Handling Incoming Notifications)
    // Called when FCM generates a new registration token for the app
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("FCM registration token: \(fcmToken ?? "")")
        // TODO: Send this FCM token to your backend server
        // Your backend needs this token to send notifications to this specific device.
        if SessionManager.shared.deviceToken == nil {
            SessionManager.shared.deviceToken = fcmToken ?? ""
        }
    }
    


    // Handle data messages received via FCM when the app is in the foreground
    // Note: Push notifications with 'alert' payload typically go through UNUserNotificationCenterDelegate.
    // This method is primarily for "data messages" sent from FCM without a user-facing alert.
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        print("Received remote notification (silent/data message): \(userInfo)")
        // Pass the message to the FCM SDK for data message handling.
        Messaging.messaging().appDidReceiveMessage(userInfo)
        completionHandler(UIBackgroundFetchResult.newData)
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        setAppBadge(count: 0)
    }
    
    func setAppBadge(count: Int) {
        if #available(iOS 17.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(count) { error in
                if let error = error {
                    print("⚠️ Failed to set badge count: \(error.localizedDescription)")
                } else {
                    print("✅ Badge count set to \(count)")
                }
            }
        } else {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
    }
    
}
