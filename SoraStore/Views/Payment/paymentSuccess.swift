import SwiftUI

struct PaymentSuccessView: View {
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    @EnvironmentObject var router: AppRouter
    @State private var navigateToChangeAccount = false
    var body: some View {
        NavigationView{
         //   ScrollView {
                

                VStack {
                    ZStack {
                        // Background image
                        Image(ImageUtils.paymentSuccessImages.paymentBackground)
                            .resizable()
                            .ignoresSafeArea()
                           // .frame(width: w, height: h)
                        
                        VStack {
                            // Payment success icon/image
                            Image(ImageUtils.paymentSuccessImages.layer)
                                .resizable()
                                .scaledToFit()
                                .frame(width: w / 1.9)
                                .padding(.top, h / 8)
                                //.background(Color.red)
                            
                            // "Payment Successful" text
                            MyMontserratText(text: TextUtils.paymentSuccesstViewText.success, fontSize: w * 0.0534, color: .black , fontWeight: .bold)
                                .padding(.top, 16) // Adjusted padding for spacing
                            
                            // "Thank you" text
                            MyMontserratText(text: TextUtils.paymentSuccesstViewText.thankyou, fontSize: w *  0.0375, color: AppColors.secondaryText , fontWeight: .regular)
                                .padding(.top, 8) // Adjusted padding for spacing
                            
                          
                            // Order details
                            VStack(spacing: 15) {
                                PriceDetailRow(label: "Order No.", value: "OR12345NRM", isBold: true)
                                
                                
                                PriceDetailRow(label: "Transaction Id.", value: "TR12345LMR", isBold: true)
                                
                                // Delivery Charges
                                PriceDetailRow(label: "Amount", value: "KD 0.500", isBold: true)
                                
                                
                            }
                            .padding()
                            
                            .frame(maxWidth: .infinity, alignment: .leading) // Align order details to the left
                            
                            CustomButton(title: "Done", height: w * 0.16,fontWeight: .bold) {
                                // Add navigation action if needed
                                router.navigateBack()
                            }
                            .listRowSeparator(.hidden)
                          
                            Spacer()
                        }

                        .padding(.horizontal, 16) 
                        
                    }
                }

               
           // }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .ignoresSafeArea(.all)
    }
}

#Preview {
    PaymentSuccessView()
}
struct PriceDetailRow: View {
    let label: String
    let value: String
    let isBold: Bool // To make the total amount bold
    
    var body: some View {
        HStack {
            MyMontserratText(text: label, fontSize: w *  0.0375, color: AppColors.secondaryText , fontWeight: .medium)
             

            
            Spacer()
            
            MyMontserratText(text: value, fontSize: w *  0.0375, color: .black , fontWeight: .medium)
        }
    }
}
struct ReusableButton: View {
    let label: String
    let action: () -> Void
    let color: Color?  // Optional background color
    let width: CGFloat?
    let height: CGFloat?

    init(
        label: String,
        action: @escaping () -> Void,
        color: Color? = nil,
        width: CGFloat? = nil,
        height: CGFloat? = nil
    ) {
        self.label = label
        self.action = action
        self.color = color
        self.width = width
        self.height = height
    }
    
    var body: some View {
        Button(action: action) {
            Text(label)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(
                    maxWidth: width ?? .infinity,
                    minHeight: height,
                    maxHeight: height
                )
                .padding()

                .background(color ?? AppColors.primary
                ) // Use passed color or default

                .cornerRadius(20)
                .padding(.top, 10)
        }
    }
}
