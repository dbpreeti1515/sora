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
    let lineLimit = 2
    @State private var height:CGFloat = 75
    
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
                                .frame(width: w * 0.064, height:w * 0.064)
                            
                            
                            // Title and Optional Message
                            VStack(alignment: .leading, spacing: 2) {
                                if !snack.title.isEmpty {
                                    MyMontserratText(text: snack.title, fontSize: w *  0.0428,color:  snack.type.color, fontWeight: .bold)
                                }
                              
                                
                                if !snack.message.isEmpty {
                                    Text(Bundle.localizedString(forKey: snack.message))
                                        .font(.custom( "Montserrat", size: w *  0.0374))
                                        .fontWeight(.regular)
                                        .foregroundColor(AppColors.threeText)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .background(
                                            Text(Bundle.localizedString(forKey: snack.message))
                                                .font(.custom("Montserrat", size: w *  0.0374))
                                                .lineLimit(lineLimit)
                                                .background(
                                                    GeometryReader { proxy in
                                                    Color.clear.onAppear {
                                                        let totalHeight = proxy.size.height
                                                        let lineHeight = UIFont(name: "Montserrat", size: w *  0.0374)?.lineHeight ?? w *  0.0374
                                                        
                                                        let lines = Int(round(totalHeight / lineHeight))
                                                        
                                                        // If text takes more than lineLimit * lineHeight, it's truncated
                                                        if lines >= lineLimit {
                                                                height = 90
                                                            } else {
                                                                height = 75
                                                            }
                                                    }
                                                }
                                                )
                                                .hidden()
                                        )
                                }
                            }
                            .padding(.vertical)
                            
                            Spacer()
                            Button {
                                snack.isShowing = false
                            } label: {
                                Image("imgCancelSnackBar")
                                    .resizable()
                                    .frame(width: w * 0.064, height:w * 0.064)
                                
                            }
                            .padding(.trailing)
                          
                        }
                        
                        
                    }
                    //.frame(minWidth: .infinity , minHeight: 60)
                    .frame(maxWidth: .infinity, maxHeight: height)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: snack.type.color.opacity(0.4), radius: 16, x: 0, y: 4)
                    .transition(.move(edge: .bottom)
                        .combined(with: .opacity))
                    .padding(.bottom, 30) // Space above home indicator
                    .animation(.spring(), value: snack.isShowing)
                }
                .padding(.horizontal)
                .ignoresSafeArea(edges: .bottom)
                .animation(.easeInOut(duration: 0.3), value: snack.isShowing)
            
        }
        
    }
}

#Preview {
    let manager = SnackBarManager.shared
    manager.show(title: "Success!", message: "Your account has been created successfully! \nWecome", type: .success)
    
    return AppSnackBarView()
}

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
