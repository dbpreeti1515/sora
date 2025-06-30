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
    @StateObject private var viewModel = OrderDetailViewModel()
    
    var orderId:String?
    

    var body: some View {
        VStack {
          if let orderDetails = viewModel.orderDetail?.data {
                VStack {
                    headerView
                    ScrollView {
                        VStack() {
                            OrderDetailRow(label: "Order ID", value: orderDetails.orderDetails?.order_id ?? "", fontSize: w * 0.035)
                            OrderDetailRow(label: "Purchase Date", value: orderDetails.orderDetails?.purchase_date ?? "", fontSize: w * 0.035)
                            OrderDetailRow(label: "Transaction ID", value: orderDetails.orderDetails?.transaction_id ?? "", fontSize: w * 0.035)
                            OrderDetailRow(label: "Delivery Charge", value: orderDetails.orderDetails?.delivery_charge ?? "", fontSize: w * 0.035)
                            OrderDetailRow(label: "Total Amount", value: orderDetails.orderDetails?.total_amount ?? "", fontSize: w * 0.035)
                            OrderDetailRow(label: "Shipping Method", value: "Same day delivery", fontSize: w * 0.035)
                            SectionHeader(title: "Contact Details", fontSize: w * 0.04)
                            
                            MyMontserratText(
                                text: orderDetails.contactDetails?.name ?? "",
                                fontSize: w * 0.035,
                                fontWeight: .bold,
                                maxLines: 1,
                                textAlign: .leading,
                                isItalic: true
                            )
                            .padding(.bottom, h * 0.0035).frame(maxWidth: .infinity,alignment: .leading)
                            
                            VStackLayout {
                                MyMontserratText(
                                    text: orderDetails.contactDetails?.addressDetails ?? "",
                                    fontSize: w * 0.035,
                                    textAlign: .leading,
                                    isItalic: true
                                ).frame(maxWidth: .infinity,alignment: .leading)
                                MyMontserratText(
                                    text: (orderDetails.contactDetails?.country_code ?? "") +  (orderDetails.contactDetails?.phone_number ?? ""),
                                    fontSize: w * 0.035,
                                    textAlign: .leading,
                                    isItalic: true
                                ).frame(maxWidth: .infinity,alignment: .leading)
                            }
                            
                          
                            
                            DividerWithPadding(horizontalPadding: w * 0.012, verticalPadding: h * 0.01)
                            
                            SectionHeader(title: "Items", fontSize: w * 0.04)
                            
                            LazyVStack(spacing: 10) {
                                ForEach(orderDetails.items ?? [], id: \.id) { product in
                                    OrderDetailItemCard(itemsDetails: product) {
                                        print("\(product.name ?? "") added to cart")
                                    }
                                }
                            }
                            
//                            CustomButton(
//                                title: "Cancel Order",
//                                backgroundColor: AppColors.customRed,
//                                action: {
//                                    showCancelOrderSheet = true
//
//                                    print("Cancel Order")
//                                    
//                                    
//                                }
//                            )
//                            .padding(.top, h * 0.02)
                            
//                            Divider()
//                                .padding(.horizontal, 40)
//                                .frame(height: 1.1)
//                                .background(Color.gray.opacity(0.3))
//                                .padding(10)
                            
                          //  Spacer()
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
       
        }
        .onAppear {
            Task {
                await viewModel.fetchOrderDetails(orderId: orderId ?? "")
            }
        }
       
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
            Rectangle()
                .fill(Color.gray)
                .frame(height: 1)
                .padding(.horizontal, w * 0.013)
                .padding(.vertical, h * 0.016)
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
