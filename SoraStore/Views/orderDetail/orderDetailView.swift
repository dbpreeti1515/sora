//
//  orderDetailView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//

import SwiftUI


struct OrderDetailView: View {
    @Environment(\.presentationMode) var presentationMode
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @State private var showCancelOrderSheet = false

    var body: some View {
        VStack {
            headerView
            ScrollView {
                VStack() {
                    HStack{
                        MyMontserratText(text: "Order Detail",fontSize: w*0.0535,color: AppColors.primary,fontWeight: .semibold)
                        Spacer()
                    }
                    Spacer()
                    HStack{
                        MyMontserratText(text: "Order Status", fontSize: w * 0.035, color: .black, fontWeight: .regular)
                        Spacer()
                        MyMontserratText(text: "Processing", fontSize: w * 0.035, color: AppColors.primary, fontWeight: .regular)
                            .padding(.horizontal, w * 0.04)
                            .padding(.vertical, h * 0.008)
                            .background( AppColors.primaryLight)
                            .cornerRadius(w * 0.4)
                        
                        
                    }
                    Spacer()
                    OrderDetailRow(label: "Order ID", value: "#SOR123456789", fontSize: w * 0.035)
                    OrderDetailRow(label: "Purchase Date", value: "March 28, 2025", fontSize: w * 0.035)
                    OrderDetailRow(label: "Transaction ID", value: "TXN9876543210", fontSize: w * 0.035)
                    OrderDetailRow(label: "Total Amount", value: "KD 49.99", fontSize: w * 0.035)
                    OrderDetailRow(label: "Shipping Method", value: "Standard Delivery (5-7BusinessDays)", fontSize: w * 0.035)
                    
                    
                    DividerWithPadding(horizontalPadding: w * 0.012, verticalPadding: h * 0.01)
                    
                    SectionHeader(title: "Items", fontSize: w * 0.04)
                    
                    LazyVStack(spacing: 10) {
                        ForEach(products, id: \.name) { product in
                            OrderDetailItemCard(product: product) {
                                print("\(product.name) added to cart")
                            }
                        }
                    }
                    Spacer(minLength: h * 0.03)
                    
                    
                    SectionHeader(title: "Contact Details", fontSize: w * 0.04)
                    
                    MyMontserratText(
                        text: "Leslie Alexander",
                        fontSize: w * 0.035,
                        fontWeight: .bold,
                        maxLines: 1,
                        textAlign: .leading,
                        isItalic: true
                    )
                    .padding(.bottom, h * 0.0035).frame(maxWidth: .infinity,alignment: .leading)
                    
                    MyMontserratText(
                        text: "1234 Palm Street, Apartment 5B, Downtown Kuwait, 13001 +965 9876 5432",
                        fontSize: w * 0.035,
                        textAlign: .leading,
                        isItalic: true
                    ).frame(maxWidth: .infinity,alignment: .leading)
                    Divider()
                        .padding(.horizontal, 40)
                        .frame(height: 1.1)
                        .background(Color.gray.opacity(0.3))
                        .padding(10)
                    
                    Spacer()
                    
                    HStack {
                        Image(ImageUtils.ProfileScreen.whatsapp) // WhatsApp icon
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.06, height: w * 0.06)
                            .foregroundColor(Color.green) // Icon color
                        
                        Text("Have an issue? Contact us")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(AppColors.successColour) // Text color
                    }
                    .padding(.horizontal, w * 0.14)
                    .frame(height: h * 0.08)
                    .background(Color.green.opacity(0.1)) // Background color with opacity
                    .cornerRadius(20)
                    .frame(maxWidth: .infinity) // Makes the HStack take full width
                    
                    MyMontserratText(text: TextUtils.userProfile.logout,
                                     fontSize: 16,
                                     
                                     color:  AppColors.primary, fontWeight: .semibold) .padding(.horizontal,w * 0.37   )
                        .frame(height: h * 0.075
                        )
                        .background(AppColors.primaryLight)
                        .cornerRadius(20)
                    
                    //                    .padding(.top, h * 0.02)
                    
                    Text("Cancel Order?")
                        .font(TextStyle.Medium16.font)
                        .padding(.horizontal, w * 0.16)  // Reduced padding
                        .frame(height: h * 0.085)
                        .background(AppColors.primaryLight)
                        .cornerRadius(20)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
             
                .padding(.top, h * 0.01)
                
                
                
                
                .sheet(isPresented: $showCancelOrderSheet) {
                    CancelOrderConfirmationView(
                        orderId: "#SOR123456789",
                        onConfirm: {
                            // Your cancel order logic here
                            print("Order Cancelled")
                            showCancelOrderSheet = false
                        },
                        onCancel: {
                            showCancelOrderSheet = false
                        }
                    )
                }
            }
            .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
        }.padding(.horizontal, w * 0.05)
    }
    
    private var headerView: some View {
        ZStack {
            MyMontserratText(
                text: "Order Details",
                fontSize: w * 0.05,
                fontWeight: .bold,
                textAlign: .center
            )
            
            HStack {
                
                
                BackButton()
                Spacer()
            }
        }
    }
}

// MARK: - Reusable components

struct OrderDetailRow: View {
    let label: String
    let value: String
    let fontSize: CGFloat
    
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                MyMontserratText(text: label, fontSize: fontSize, color: .black, fontWeight: .regular)
                Spacer()
                MyMontserratText(text: value, fontSize: fontSize, color: .black, fontWeight: .medium)
            }
            Spacer()
//            Rectangle()
////                .fill(Color.gray)
//                .frame(height: 1)
//                .padding(.horizontal, w * 0.013)
//                .padding(.vertical, h * 0.016)
        }
    }
}

struct SectionHeader: View {
    let title: String
    let fontSize: CGFloat
    
    var body: some View {
        MyMontserratText(
            text: title,
            fontSize: fontSize,
            color: AppColors.primary, fontWeight: .bold
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }
}

struct DividerWithPadding: View {
    let horizontalPadding: CGFloat
    let verticalPadding: CGFloat
    
    var body: some View {
        Rectangle()
            .fill(Color.gray)
            .frame(height: 1)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
    }
}


struct CancelOrderConfirmationView: View {
    let orderId: String
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    private let w = UIScreen.main.bounds.width
    private let h = UIScreen.main.bounds.height
    
    var body: some View {
        VStack(spacing: 0) {
            MyMontserratText(
                text: "Are you sure you want to cancel your order #SOR123456789?.",
                fontSize: w * 0.05,
                fontWeight: .bold,
                maxLines: 3,
                textAlign: .center
            )
            .padding()
            .fixedSize(horizontal: false, vertical: true)  // Important for wrapping



            

            
            MyMontserratText(
                text: """
Once canceled, this action cannot be undone. If your order has already been shipped, cancellation may not be possible. Refunds, if applicable, will be processed within 5-7 business days.
""",
                fontSize: w * 0.038,
                maxLines:5, textAlign: .center
            )
            .padding(.horizontal, 20).fixedSize(horizontal: false, vertical: true)  // Important for wrapping
            
            Spacer()
            
            CustomButton(title: "Yes", backgroundColor: AppColors.primary,
                         action: {})
            
            Spacer()
            CustomButton(title: "No", backgroundColor: AppColors.customBrown,
                         action: {})
        }
        .presentationDetents([.fraction(0.45)]) // For iOS 16+ to control sheet height
        .background(Color.white)
        .cornerRadius(25)
        .padding()
    }
}


#Preview {
    OrderDetailView()
}
