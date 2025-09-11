import SwiftUI
import Foundation

struct AppSnackBarView: View {
    @ObservedObject var snack = SnackBarManager.shared
    let width = UIScreen.main.bounds.width
    
    @State private var scale: CGFloat = 1.0
    @State private var showMessage: Bool = false
    @State private var scaleEffect: Bool = false
    
    var body: some View {
        if snack.isShowing {
            VStack {
                HStack(spacing: 6) {
                    // Logo animation
                    Image("imgLogo")
                        .resizable()
                        .scaledToFit()
                        .clipShape(Circle())
                        .overlay(
                            Circle().stroke(Color.white.opacity(0.6), lineWidth: 2)
                        )
                        .frame(width: showMessage ? width * 0.12 : width * 0.098, height: showMessage ? width * 0.12 : width * 0.098)
                        .padding(7)
                        .transition(.scale)
                       // .animation(.spring(response: 0.5, dampingFraction: 0.8), value: snack.isShowing)
                        
                     
                    if showMessage {
                        VStack(alignment: .leading, spacing: 2) {
                            if !snack.title.isEmpty {
                                MyMontserratText(
                                    text: snack.title,
                                    fontSize: width * 0.04,
                                    color: .white,
                                    fontWeight: .bold
                                )
                            }
                            if !snack.message.isEmpty {
                                Text(Bundle.localizedString(forKey: snack.message))
                                    .font(.custom("Montserrat", size: width * 0.032))
                                    .fontWeight(.medium)
                                    .foregroundColor(.white)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .transition(.opacity)
                            }
                        }
                        .padding(.vertical, showMessage ? width * 0.02 : 8)
                        .animation(.easeInOut(duration: 0.3).delay(0.1), value: showMessage) // Shorter delay here
                        
                        Spacer()
                        
                        Button {
                            dismissSnack()
                        } label: {
                            Image("imgCancelSnackBar")
                                .resizable()
                                .frame(width: width * 0.064, height: width * 0.064)
                        }
                    }
                }
                .padding(.horizontal, showMessage ? width * 0.02 : 0)
                .background(snack.type.color)
                .cornerRadius(width * 0.2)
                .shadow(color: Color.black.opacity(0.15), radius: width * 0.08, x: 0, y: 6)   // Main depth
                .shadow(color: Color.black.opacity(0.05), radius: width * 0.15, x: 0, y: 10)
                .scaleEffect(scale)
                .transition(.move(edge: .top).combined(with: .opacity))
                .padding(.top, 30)
             
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 30)
            .ignoresSafeArea(edges: .top)
            .onAppear {
                // Faster animation to show
                withAnimation(.easeInOut(duration: 0.3).delay(0.1)) { // Faster appearance timing
                    scaleEffect = true
                }
                withAnimation(.easeInOut(duration: 0.5).delay(0.2)) { // Faster reveal for message
                    showMessage = true
                }
                
                // Auto-dismiss
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { // Faster auto-dismiss
                    dismissSnack()
                }
            }
            .environmentObject(localizationManager)
        }
    }
    
    private func dismissSnack() {
        withAnimation(.easeInOut(duration: 0.2).delay(0.3)) {
            scaleEffect = false
        }
    
        withAnimation(.easeInOut(duration: 0.4).delay(0.3)) {
            showMessage = false
        }
    
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.easeInOut(duration: 0.3).delay(0.2)) {
                snack.isShowing = false
            }
        }
    }
}

#Preview("SnackBar") {
    let manager = SnackBarManager.shared
    manager.show(title: "Success!", message: "Your account has been created successfully!", type: .success)
    return AppSnackBarView() .environmentObject(localizationManager)
}

class SnackBarManager: ObservableObject {
    static let shared = SnackBarManager()
    
    @Published var isShowing = false
    @Published var title = ""
    @Published var message = ""
    @Published var type: SnackBarType = .error
    
    private init() {}
    
    func show(title: String, message: String = "", type: SnackBarType = .success) {
        self.title = title
        self.message = message
        self.type = type
        DispatchQueue.main.async {
            withAnimation {
                self.isShowing = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                withAnimation(.easeInOut(duration: 0.3).delay(0.2)) {
                    self.isShowing = false
                }
            }
        }
    }
}

enum SnackBarType {
    case success, error, warning, info
    
    var color: Color {
        switch self {
        case .success: return AppColors.primary
        case .error: return AppColors.primary
        case .warning: return AppColors.primary
        case .info: return AppColors.primary
        }
    }
}
