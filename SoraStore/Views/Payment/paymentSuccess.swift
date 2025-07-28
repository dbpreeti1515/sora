import SwiftUI

struct PaymentResponseModel: Hashable {
    let orderId:String?
    let transaction:String?
    let amount:String?
    let totalProduct:String?
    let paymentStatus:String?
}

struct PaymentSuccessView: View {
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    var payment:PaymentResponseModel?
    @Binding var fromWare: String
    @EnvironmentObject var router:AppRouter
    
    @State private var navigateToChangeAccount = false
    var body: some View {
        NavigationView{
            VStack {
                ZStack {
                    // Background image
                    Image(ImageUtils.paymentSuccessImages.paymentBackground)
                        .resizable()
                        .ignoresSafeArea()
                    
                    VStack {
                        // Payment success icon/image
                        Image(ImageUtils.paymentSuccessImages.layer)
                            .resizable()
                            .scaledToFit()
                            .frame(width: w / 1.9)
                            .padding(.top, h / 8)
                        
                        // "Your order has been confirmed" text
                        MyMontserratText(text: (payment?.paymentStatus ?? "") == "success" ? TextUtils.paymentSuccesstViewText.success : "FaildPayment", fontSize: w * 0.0534, color: (payment?.paymentStatus ?? "") == "success" ? .black : Color.red , fontWeight: .bold)
                            .padding(.top, 16) // Adjusted padding for spacing
                        
                        // "Thank you" text
                        MyMontserratText(text: TextUtils.paymentSuccesstViewText.thankyou, fontSize: w *  0.0375, color: AppColors.threeText , fontWeight: .regular)
                            .padding(.top, 8) // Adjusted padding for spacing
                        
                        // Order details
                        VStack(spacing: 15) {
                            PriceDetailRow(label: "orderNo", value: payment?.orderId ?? "", isBold: true)
                            
                            
                            PriceDetailRow(label: "transactionId", value: payment?.transaction ?? "", isBold: true)
                            
                            // Delivery Charges
                            PriceDetailRow(label: "amount", value: payment?.amount ?? "", isBold: true)
                            
                            
                        }
                        .padding()
                        
                        .frame(maxWidth: .infinity, alignment: .leading) // Align order details to the left
                        
                        CustomButton(title: "done", height: w * 0.16,fontWeight: .bold) {
                            navigateToChangeAccount = true
                            if fromWare == "showBackButton" {
                                router.navigationNumberOfBack(index: 3)
                            } else {
                                router.navigateBack()
                            }
                           
                       
                            // Your continue action logic here
                            print("Continue Button Pressed")
                        }
                        .listRowSeparator(.hidden)
                        Spacer()
                    }
                    .padding(.horizontal, 16) // Add padding to the inner content
                    
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
      
    }
}

#Preview {
    let payment = PaymentResponseModel(orderId: "156465" , transaction: String("25d4f5dsaf"), amount: "1456", totalProduct: "45632", paymentStatus: "success")
    PaymentSuccessView(payment: payment, fromWare: .constant("fromWare"))
}
struct PriceDetailRow: View {
    let label: String
    let value: String
    let isBold: Bool // To make the total amount bold
    
    var body: some View {
        HStack {
            MyMontserratText(text: label, fontSize: w *  0.032, color: AppColors.threeText , fontWeight: .medium)
            
            
            Spacer()
            
            MyMontserratText(text: value, fontSize: w *  0.0375, color: .black , fontWeight: .medium)
        }
    }
}
