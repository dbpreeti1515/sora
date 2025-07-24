//
//  AppSnackBarView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 26/06/25.
//

import SwiftUI

struct AppSnackBarView: View {
    //var title: String
    //var message: String
    // var type: AppSnackBar.SnackbarType
    @ObservedObject var snack = SnackBarManager.shared
    let width = UIScreen.main.bounds.width
    
    var body: some View {
        if snack.isShowing {
            VStack {
                Spacer()
                HStack(alignment: .center, spacing: 12) {
                    // Colored Side Bar
                    Rectangle()
                        .fill(snack.type.color)
                        .frame(width: 12)
                        .cornerRadius(2)
                    
                    // Icon
                    HStack(spacing: 12) {
                        Image(systemName: snack.type.icon)
                            .resizable()
                            .foregroundColor(snack.type.color)
                            .frame(width: 20, height: 20)
                        
                        
                        // Title and Optional Message
                        VStack(alignment: .leading, spacing: 2) {
                            MyMontserratText(text: snack.title, fontSize: w *  0.0428,color: .black, fontWeight: .bold)
//                            Text(Bundle.localizedString(forKey: snack.title))
//                                .font(.custom( "Montserrat", size: w *  0.0428))
//                                .fontWeight(.bold)
//                                .foregroundColor(.black)
                            
                            if !snack.message.isEmpty {
                                MyMontserratText(text: snack.message, fontSize: w *  0.0374,color: AppColors.threeText, fontWeight: .regular)
                                     .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        
                        Spacer()
                    }
                    
                    
                }
                .frame(maxWidth: .infinity, maxHeight: 75)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(radius: 4)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.bottom, 30) // Space above home indicator
                .animation(.spring(), value: snack.isShowing)
            }
            .padding(.horizontal)
            .ignoresSafeArea(edges: .bottom)
            .animation(.easeInOut(duration: 0.3), value: snack.isShowing)
            
        }
        
    }
}

//#Preview {
//    AppSnackBarView(title: "Login faild.", message: "alert show ho rha hai", type: .error)
//}


class SnackBarManager: ObservableObject {
    static let shared = SnackBarManager()
    
    @Published var isShowing = false
    @Published var title: String = ""
    @Published var message: String = ""
    @Published var type: SnackBarType = .success
    
    private init() {}
    
    func show(title: String, message: String = "", type: SnackBarType = .success) {
        self.title = title
        self.message = message
        self.type = type
        withAnimation {
            isShowing = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                self.isShowing = false
            }
        }
    }
}

enum SnackBarType {
    case success, error, warning, info
    
    var color: Color {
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
