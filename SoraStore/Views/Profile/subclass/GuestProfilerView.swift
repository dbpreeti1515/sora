import SwiftUI

struct GuestProfilerView: View {
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width

    @EnvironmentObject var router: AppRouter

    var body: some View {
        HStack(spacing:8) {
            Image(ImageUtils.wellcomeImages.dummy) // Replace with your image asset
                .resizable()
                .scaledToFill()
                .frame(width: w * 0.11, height: w * 0.11)
                .clipShape(Circle())
               // .overlay(Circle().stroke(AppColors.primary, lineWidth: 2))
                .onTapGesture {
                   
                }
            
                MyMontserratText(text: "Visitor"
                                 ,fontSize: w * 0.0427,
                                 color: .black,
                                 fontWeight: .medium)
         
            
            Spacer()
            
            Button(action: {
                // Edit profile action
                router.navigate(to: .signup)
            }) {
                
                MyMontserratText(text: "Create account"
                                 ,fontSize: w * 0.032,
                                 color: AppColors.primary,
                                 fontWeight: .bold)
             
            }
        }
        .padding(.top , 5)
    }
}
