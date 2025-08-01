import SwiftUI

struct AppSnackBarView: View {
    @ObservedObject var snack = SnackBarManager.shared
    let width = UIScreen.main.bounds.width
    let height = UIScreen.main.bounds.height
    let lineLimit = 2
    @State private var snackHeight: CGFloat = 75
    @State private var dragOffset = CGSize.zero
    @State private var scale: CGFloat = 1.0
    @State private var pinchThreshold: CGFloat = 0.5 // threshold to close the snackbar on pinch
    
    var body: some View {
        if snack.isShowing {
            VStack {
                HStack(alignment: .center, spacing: 12) {

                    HStack(spacing: 12) {
                        Image(systemName: snack.type.icon)
                            .resizable()
                           // .foregroundColor(snack.type.color)
                            .frame(width: width * 0.064, height: width * 0.064)
                        
                        // Title and Optional Message
                        VStack(alignment: .leading, spacing: 2) {
                            if !snack.title.isEmpty {
                               // MyMontserratText(text: snack.title, fontSize: width * 0.0428, color: snack.type.color, fontWeight: .bold)
                            }
                            
                            if !snack.message.isEmpty {
                                Text(Bundle.localizedString(forKey: snack.message))
                                    .font(.custom("Montserrat", size: width * 0.032))
                                
                                    .fontWeight(.medium)
                                    .foregroundColor(AppColors.threeText)
                                    .fixedSize(horizontal: false, vertical: true)
                                   
                            }
                        }
                        .padding(.vertical)
                       
                        
                        Spacer()
                        
                        Button {
                            snack.isShowing = false
                        } label: {
                            Image("imgCancelSnackBar")
                                .resizable()
                                .frame(width: width * 0.064, height: width * 0.064)
                        }
                        //.padding(.trailing)
                    }
                   
                }
                //.frame(maxWidth: .infinity, maxHeight: snackHeight)
             
                .padding(.horizontal,w * 0.032)
                .background(.white)
                .cornerRadius(w * 0.04)
               // .shadow(color: snack.type.color.opacity(0.05), radius: w * 0.04, x: 4, y: 12)
                .overlay {
//                    RoundedRectangle(cornerRadius: w * 0.04)
//                        .stroke(snack.type.color.opacity(0.5), lineWidth: 1)
                       
                }
                .transition(.move(edge: .top).combined(with: .opacity)) // Move from top
                .padding(.top, 30) // Space from the top of the screen
                .animation(.spring(response: 0.5, dampingFraction: 0.8, blendDuration: 0.5), value: snack.isShowing) // Improved spring animation
               
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 30)
            .ignoresSafeArea(edges: .top) // Ignore top-safe area
            .animation(.easeInOut(duration: 0.3), value: snack.isShowing)
           
            .gesture(
                MagnificationGesture()
                    .onChanged { value in
                        scale = value // Update scale based on pinch gesture
                    }
                    .onEnded { value in
                        if scale < pinchThreshold {  // If pinch reaches threshold, hide snackbar
                            snack.isShowing = false
                        }
                        scale = 1.0  // Reset the scale after pinch
                    }
            )
        }
    }
}

#Preview("1") {
    let manager = SnackBarManager.shared
    manager.show(title: "Success!", message: "Your account has been created successfully! \nWelcome", type: .success)
    
    return AppSnackBarView()
}

class SnackBarManager: ObservableObject {
    static let shared = SnackBarManager()
    
    @Published var isShowing = false
    @Published var title: String = ""
    @Published var message: String = ""
    @Published var udid: String = ""
    @Published var type: SnackBarType = .error
    
    private init() {}
    
    func show(title: String, message: String = "", type: SnackBarType = .success) {
        self.title = title
        self.message = message
        self.type = type
        self.udid = UUID().uuidString
        withAnimation {
           // isShowing = true
            scheduleLocalNotification()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
              //  self.isShowing = false
                UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            }
        }
    }
    
    func scheduleLocalNotification() {
           let content = UNMutableNotificationContent()
        let title = Bundle.localizedString(forKey: self.title)
        
        content.title = title
        content.body = Bundle.localizedString(forKey: self.message)
        content.sound = .default
        
//        if let attachment = createColoredSFImageAttachment() {
//                content.attachments = [attachment]
//            }
        //content.userInfo = ["icon": self.type.icon]
           
           // Configure the trigger (after 5 seconds)
           let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
           
           // Create the request
           let request = UNNotificationRequest(identifier: self.udid, content: content, trigger: trigger)
           
           // Add the request to the notification center
           UNUserNotificationCenter.current().add(request) { error in
               if let error = error {
                   print("Error scheduling notification: \(error.localizedDescription)")
               } else {
                   print("Notification scheduled!")
               }
           }
       }
    
    func createColoredSFImageAttachment() -> UNNotificationAttachment? {
          // Create an SF Symbol image
        guard let symbolImage = UIImage(systemName: self.type.icon) else {
              print("Failed to create SF Symbol image.")
              return nil
          }
          
          // Apply color to the SF Symbol image
        let coloredImage = renderImageWithColor(symbolImage, color: self.type.color) // Change to your desired color

          // Save the image to a temporary directory
          let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("coloredSymbolImage.png")
          
          do {
              // Convert the colored image to PNG data
              if let imageData = coloredImage.pngData() {
                  try imageData.write(to: tempURL)
                  
                  // Create and return the attachment
                  let attachment = try UNNotificationAttachment(identifier: "image", url: tempURL, options: nil)
                  return attachment
              } else {
                  print("Failed to convert colored image to PNG data.")
                  return nil
              }
          } catch {
              print("Error creating attachment: \(error.localizedDescription)")
              return nil
          }
      }
    
    func renderImageWithColor(_ image: UIImage, color: UIColor) -> UIImage {
        // Tint the image with the provided color
        let tintedImage = image.withRenderingMode(.alwaysTemplate)
        
        UIGraphicsBeginImageContextWithOptions(image.size, false, image.scale)
        color.setFill()
        
        // Draw the image with the color applied
        tintedImage.draw(in: CGRect(origin: .zero, size: image.size))
        
        // Get the new image with the applied color
        let coloredImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return coloredImage ?? image
    }
}

enum SnackBarType {
    case success, error, warning, info
    
    var color: UIColor {
        switch self {
        case .success: return .green
        case .error: return .red
        case .warning: return .orange
        case .info: return .blue
        }
    }
    
    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "xmark.octagon.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }
}

