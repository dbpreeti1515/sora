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
    @EnvironmentObject var router: AppRouter
    var orderId:String?
    @State private var overlayOpacity: Double = 1.0

    var body: some View {
        VStack {
            HeaderView(title: "orderDetails")
            Spacer()
            
            ZStack {
                if let orderDetails = viewModel.orderDetail?.data {
                    

                          ScrollView {
                              VStack {
                                  HStack {
                                      MyMontserratText(text: "orderDetails",fontSize: w*0.0535,color: AppColors.primary,fontWeight: .semibold)
                                      Spacer()
                                  }
                                  Spacer(minLength:  w * 0.0534)
                                  HStack{
                                      MyMontserratText(text: "orderStatus", fontSize: w * 0.035, color: .black, fontWeight: .regular)
                                      Spacer()
                                      
                                      if let statusString = orderDetails.orderDetails?.order_status?.lowercased(),
                                         let orderStatus = OrderStatus(caseInsensitive: statusString) {
                                          MyMontserratText(
                                              text: statusString.capitalized,
                                              fontSize: w * 0.035,
                                              color: orderStatus.textColor,
                                              fontWeight: .regular
                                          )
                                          .padding(.horizontal, w * 0.04)
                                          .padding(.vertical, h * 0.008)
                                          .background(orderStatus.color)
                                          .cornerRadius(w * 0.4)
                                      }
                                     
                                      
                                  }
                                  Spacer(minLength: w * 0.0534)
                                  
                                  VStack(spacing: w * 0.0267){
                                      OrderDetailRow(label: "orderId", value: orderDetails.orderDetails?.order_id ?? "", fontSize: w * 0.035)
                                      OrderDetailRow(label: "purchaseDate", value: orderDetails.orderDetails?.purchase_date ?? "", fontSize: w * 0.035)
                                      OrderDetailRow(label: "transactionID", value: orderDetails.orderDetails?.transaction_id ?? "", fontSize: w * 0.035)
                                      OrderDetailRow(label: "deliveryCharge", value: orderDetails.orderDetails?.delivery_charge ?? "", fontSize: w * 0.035)
                                      OrderDetailRow(label: "totalAmount", value: orderDetails.orderDetails?.total_amount ?? "", fontSize: w * 0.035)
                                      OrderDetailRow(label: "shippingMethod", value: "sameDayDelivery", fontSize: w * 0.035)
                                  }
                                  Spacer(minLength: w * 0.096)
                                  
                                  
                                  SectionHeader(title: "Items", fontSize: w * 0.04)
                                  Spacer(minLength: w * 0.0427)
                                  
                                  LazyVStack(spacing: 10) {
                                      ForEach(orderDetails.items ?? [], id: \.id) { product in
                                          OrderDetailItemCard(itemsDetails: product) {
                                              print("\(product.name ?? "") added to cart")
                                              router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
                                          }
                                      }
                                  }
                                  Spacer(minLength: w * 0.096)
                                  
                                  SectionHeader(title: "orderDetails", fontSize: w * 0.0427)
                                  
           
                                  
                                  VStack(alignment: .leading) {
                                      MyMontserratText(
                                          text: orderDetails.contactDetails?.name ?? "",
                                          fontSize: w * 0.035,
                                          fontWeight: .bold,
                                          maxLines: 1
                                      )
                                      .padding(.bottom, h * 0.0035).frame(maxWidth: .infinity,alignment: .leading)
                                      
                                      MyMontserratText(
                                          text: (orderDetails.contactDetails?.country_code ?? "") +  (orderDetails.contactDetails?.phone_number ?? ""),
                                          fontSize: w * 0.035,
                                          color:AppColors.threeText
                                      ).padding(.bottom,2)
                                      
                                      
                                      Text(orderDetails.contactDetails?.addressDetails ?? "")
                                          .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.032): .custom("Montserrat", size: w*0.032))
                                          .fontWeight(.regular)
                                          .foregroundColor(AppColors.threeText)
                                 
                                  }
                                  
                                  Spacer(minLength: w * 0.096)
                                
                                  CustomButton(title: "Have an issue? Contact us",titleColor: AppColors.buttonwhatsAppColor,backgroundColor: AppColors.buttonwhatsAppColor.opacity(0.1), height: w * 0.182,fontWeight: .bold, imageName: "imgWhatsApp") {
                                      ValidationManager.shared.openWhatsApp(phoneNumber: WhatsAppNumber.phoneNumber, message: WhatsAppNumber.whatsMessage)
                                  }
                           
                                  
                                  Spacer(minLength: w * 0.0427)
                                  
                                  
      //                            if let statusString = orderDetails.orderDetails?.order_status?.lowercased(),
      //                               let orderStatus = OrderStatus(caseInsensitive: statusString) {
      //
      //
      //                            }
                                  
      //                            MyMontserratText(text: "Cancel Order?",
      //                                             fontSize: 16,
      //
      //                                             color:  Color.red, fontWeight: .bold)
      //
      //                            .padding(.horizontal,w * 0.20  )
      //                                .frame(height: h * 0.075 )
      //                                .frame(maxWidth: .infinity)
      //                                .background(AppColors.primaryLight)
      //                                .cornerRadius(20)
                              }
                              .padding(.horizontal, w * 0.05)
                         
                          }
                     
                }
//                else {
//                    ErrorMessageView(message: viewModel.errorMessage)
//                    Spacer()
//                }
                
//                if viewModel.isLoading {
//                    Color.white
//                        .ignoresSafeArea()
//                        .opacity(overlayOpacity) // Apply opacity to the entire overlay
//                        .overlay(
//                            VStack {
//                                LottieView1("loading_animation")
//                                    .frame(width: 180, height: 180) .transition(.opacity) // This transition applies when 'newLoader' changes
//                                   
//                            }
//                        )
//                        .transition(.opacity) // This transition applies when 'newLoader' changes
//                        .zIndex(1)
//                }

            }
     
        }
        .enableSwipeBack()
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .onAppear {
            Task {
                viewModel.isLoading = true
                overlayOpacity = 0.8
                await viewModel.fetchOrderDetails(orderId: orderId ?? "")
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                    withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                        overlayOpacity = 0.0 // Start the fade-out animation
                    }

                    // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                    // This duration should match or be slightly longer than the 'withAnimation' duration.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                        viewModel.isLoading = false // Remove the loader entirely
                    }
                }
            }
        }
       
    }
}



#Preview(body: {
    OrderDetailView(orderId: "250")
})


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


