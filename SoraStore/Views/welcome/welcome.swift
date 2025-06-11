//
//  welcome.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 14/05/25.
////
//
//import SwiftUI
//
//struct welcome: View {
//    let w = UIScreen.main.bounds.width
//    let h = UIScreen.main.bounds.height
//
//    @State private var navigateToLogin = false
//    @State private var navigateToSignup = false
//    var body: some View {
//        NavigationView{
//            ScrollView{
//                ZStack{
//                    Image(ImageUtils.paymentSuccessImages.paymentBackground)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: w, height: h)
//                    
//                    VStack{
//                        Image(ImageUtils.wellcomeImages.welcome)
//                            .resizable()
//                            .scaledToFit()
//                            .frame(width: w/1.2,height: h/2.5)
//                        //                        .background(Color.black)
//                            .padding(.top,h/9)
//                        Text(TextUtils.welcome.create)
//                            .font(TextStyle.Medium22.font)
//                            .foregroundColor(AppColors.primary)
//                            .multilineTextAlignment(.center) // Center the text
//                        //                        .padding(.top, 10)
//                            .padding(.horizontal, 35)
//                        
//                        Text(TextUtils.welcome.signup)
//                            .font(TextStyle.small14.font)
//                            .foregroundColor(.black)
//                            .multilineTextAlignment(.center) // Center the text
//                            .padding(.top, 10)
//                            .padding(.horizontal, 35)
//                        
//                        ReusableButton(label: "Login", action: {
//                            // Your continue action logic here
//                            print("Login Button Pressed")
//                        },  height: h/25
//                        ) .padding(.horizontal)
//                        
//                        ReusableButton(label: "Sign Up", action: {
//                            // Your continue action logic here
//                            navigateToSignup = true
//                            print("Signup Button Pressed")
//                        },
//                                       
//                                       color: AppColors.lightgolden ,
//                                       height: h/25)
//                        .padding(.horizontal)
//                        .background(
//                            NavigationLink(destination: LoginView(), isActive: $navigateToSignup) {
//                                EmptyView()
//                            }
//                                .hidden()
//                        )
//                        
//                        Text("Skip")
//                            .font(TextStyle.small14.font)
//                            .foregroundColor(.black)
//                            .multilineTextAlignment(.center) // Center the text
//                            .padding(.top, 10)
//                            .padding(.horizontal, 35)
//                        
//                        
//                        Spacer()
//                    }
//                    
//                    
//                }
//            }
//            
//            .ignoresSafeArea(.all)
//        }
//        .navigationBarHidden(true)
//
//    }
//}
//
//#Preview {
//    welcome()
//}

//import SwiftUI
//
//struct welcome: View {
//    let w = UIScreen.main.bounds.width
//    let h = UIScreen.main.bounds.height
//
//    @State private var navigateToLogin = false
//    @State private var navigateToSignup = false
//    var body: some View {
//        NavigationView{
//            ScrollView{
//                ZStack{
//                    Image(ImageUtils.paymentSuccessImages.paymentBackground)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: w, height: h)
//                    
//                    VStack{
//                        Image(ImageUtils.wellcomeImages.welcome)
//                            .resizable()
//                            .scaledToFit()
//                            .frame(width: w/1.2,height: h/2.5)
//                        //                        .background(Color.black)
//                            .padding(.top,h/9)
//                        Text(TextUtils.welcome.create)
//                            .font(TextStyle.Medium22.font)
//                            .foregroundColor(AppColors.primary)
//                            .multilineTextAlignment(.center) // Center the text
//                        //                        .padding(.top, 10)
//                            .padding(.horizontal, 35)
//                        
//                        Text(TextUtils.welcome.signup)
//                            .font(TextStyle.small14.font)
//                            .foregroundColor(.black)
//                            .multilineTextAlignment(.center) // Center the text
//                            .padding(.top, 10)
//                            .padding(.horizontal, 35)
//                        
//                        ReusableButton(label: "Login", action: {
//                            // Your continue action logic here
//                            print("Login Button Pressed")
//                        },  height: h/25
//                        ) .padding(.horizontal)
//                        
//                        ReusableButton(label: "Sign Up", action: {
//                            // Your continue action logic here
//                            navigateToSignup = true
//                            print("Signup Button Pressed")
//                        },
//                                       
//                                       color: AppColors.lightgolden ,
//                                       height: h/25)
//                        .padding(.horizontal)
//                        .background(
//                            NavigationLink(destination: CreateAccountView(), isActive: $navigateToSignup) {
//                                EmptyView()
//                            }
//                                .hidden()
//                        )
//                        
//                        Text("Skip")
//                            .font(TextStyle.small14.font)
//                            .foregroundColor(.black)
//                            .multilineTextAlignment(.center) // Center the text
//                            .padding(.top, 10)
//                            .padding(.horizontal, 35)
//                        
//                        
//                        Spacer()
//                    }
//                    
//                    
//                }
//            }
//            
//            .ignoresSafeArea(.all)
//        }
//        .navigationBarHidden(true)
//
//    }
//}
//
//#Preview {
//    welcome()
//}
