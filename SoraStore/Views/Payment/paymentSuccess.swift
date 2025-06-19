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
    @EnvironmentObject var router:AppRouter
    

    @State private var navigateToChangeAccount = false
    var body: some View {
        NavigationView{
            ScrollView {
                VStack {
                    ZStack {
                        // Background image
                        Image(ImageUtils.paymentSuccessImages.paymentBackground)
                            .resizable()
                            .scaledToFit()
                            .frame(width: w, height: h)
                        
                        VStack {
                            // Payment success icon/image
                            Image(ImageUtils.paymentSuccessImages.layer)
                                .resizable()
                                .scaledToFit()
                                .frame(width: w / 1.9, height: h / 3)
                                .padding(.top, h / 8)
                            
                            // "Payment Successful" text
                            Text(TextUtils.paymentSuccesstViewText.success)
                                .font(TextStyle.Medium22.font)
                                .foregroundColor(TextStyle.Medium22.color)
                                .lineSpacing(TextStyle.Medium22.lineHeight)
                                .kerning(TextStyle.Medium22.letterSpacing)
                                .fontWeight(.semibold)
                                .padding(.top, 16) // Adjusted padding for spacing
                            
                            // "Thank you" text
                            Text(TextUtils.paymentSuccesstViewText.thankyou)
                                .font(TextStyle.small14.font)
                                .foregroundColor(.black)
                                .lineSpacing(TextStyle.small14.lineHeight)
                                .kerning(TextStyle.Medium22.letterSpacing)
                                .fontWeight(.semibold)
                                .padding(.top, 8) // Adjusted padding for spacing
                            
                            Divider()
                                .padding(.horizontal, w / 5)
                                .padding(.top, h / 100)
                            
                            // "Your order has been confirmed" text
                            Text( (payment?.paymentStatus ?? "") == "success" ? "Your order has been confirmed, and we're preparing it for shipment." : "Faild Payment")
                                .font(.system(size: 16))
                                .fontWeight(.medium)
                                .multilineTextAlignment(.center) // Center the text
                                .padding(.vertical, 15) // Add space between the line and text
                            
                            
                            // Order details
                            VStack(spacing: 15) {
                                PriceDetailRow(label: "Order No.", value: payment?.orderId ?? "", isBold: true)
                                
                                
                                PriceDetailRow(label: "Transaction Id.", value: payment?.transaction ?? "", isBold: true)
                                
                                // Delivery Charges
                                PriceDetailRow(label: "Amount", value: payment?.amount ?? "", isBold: true)
                                
                                // Other Charges
                                PriceDetailRow(label: "Product", value: "Bear Toy and \(payment?.totalProduct ?? "") more product", isBold: true)
                            }
                            .padding()
                            
                            .frame(maxWidth: .infinity, alignment: .leading) // Align order details to the left
                            
                            ReusableButton(label: "Continue", action: {

                                navigateToChangeAccount = true
                                router.setRoot(.mainApp)
                                // Your continue action logic here
                                print("Continue Button Pressed")
                            })
                            Spacer()
                        }

                        .background(
//                            NavigationLink(destination: welcome(), isActive: $navigateToChangeAccount) {
//                                EmptyView()
//                            }
//                                .hidden()
                        )

                        .padding(.horizontal, 16) // Add padding to the inner content
                        
                    }
                }

               
            }
        }
        
        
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
            Text(label)
                .font(TextStyle.Medium14.font)
                .foregroundColor(.black)  // Set color to black
//                .lineSpacing(TextStyle.Medium14.lineHeight)
                .kerning(TextStyle.Medium14.letterSpacing)
                .frame(width: 150, alignment: .leading) // Set fixed width for the label
            
            Spacer()
            
            Text(value)
                .font(TextStyle.Medium14.font)
                .foregroundColor(.black)  // Set color to black
//                .lineSpacing(TextStyle.Medium14.lineHeight)
                .kerning(TextStyle.Medium14.letterSpacing)
                .fontWeight(isBold ? .bold : .regular) // Make text bold if required
                .multilineTextAlignment(.trailing) // Align value to the right
                .fixedSize(horizontal: false, vertical: true) // Allow text to wrap if needed
                .lineLimit(nil) // Allow unlimited lines for long product names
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
