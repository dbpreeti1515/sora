import SwiftUI

// MARK: - Main Onboarding View
struct OnboardingView: View {
    @State private var currentPage = 0
    
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width

    // Define your onboarding pages here
    let onboardingPages = [
        OnboardingPage(
            imageName: ImageUtils.OnboardingImages.firstOnbordingBackGround,
            subImage: ImageUtils.OnboardingImages.multiple,
            title: TextUtils.OnboardingText.title1,
            subtitle: TextUtils.OnboardingText.Subtitle1,
            description: TextUtils.OnboardingText.description1
        ),
        OnboardingPage(
            imageName: ImageUtils.OnboardingImages.secondObbordingBackGround,
            subImage: ImageUtils.OnboardingImages.multiple2,
            title: TextUtils.OnboardingText.title2,
            subtitle: TextUtils.OnboardingText.Subtitle2,
            description: TextUtils.OnboardingText.description2
        )
    ]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
        
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        OnboardingPageView(
                            page: onboardingPages[index],
                            currentPage: $currentPage,
                            totalPages: onboardingPages.count,
                            screenHeight: h,
                            screenWidth: w
                        )
                        .tag(index)
                        .edgesIgnoringSafeArea(.all)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .navigationBarBackButtonHidden(true)
                      .navigationBarHidden(true)
                      .edgesIgnoringSafeArea(.top)  // Let content go under status bar safel
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let imageName: String
    let subImage: String
    let title: String
    let subtitle: String
    let description: String
}

// MARK: - Single Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    @Binding var currentPage: Int
    let totalPages: Int
    let screenHeight: CGFloat
    let screenWidth: CGFloat

    @State private var navigateToHome = false
    @EnvironmentObject var router: AppRouter

    var body: some View {
        ZStack {
            // Background Image
            Image(page.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: screenWidth, height: screenHeight)    .padding(.top, h*0.08).padding(.top,h*0.095)
                .clipped()
                .background(Color.white)
                .edgesIgnoringSafeArea(.all)

            VStack {
            // Top space for skip button overlay
                Spacer()
                // Sub Image
                Image(page.subImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: screenWidth * 0.9, height: screenHeight * 0.55)
                   

                // Title Text
                MyMontserratText(
                    text: page.title,
                    fontSize: screenWidth * 0.065,
                    color: AppColors.primary,
                    fontWeight: .bold,
                    maxLines: 3
                )
                .padding(.leading, screenWidth * 0.02)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, screenHeight * 0.005)

                // Description Text
                MyMontserratText(
                    text: page.description,
                    fontSize: screenWidth * 0.04,
                    fontWeight: .regular,
                    maxLines: 30
                )
                .padding(.leading, screenWidth * 0.02)
                .frame(maxWidth: .infinity, alignment: .leading)

                

                // Pagination Indicators + Next Button
                HStack(spacing: 8) {
                    ForEach(0..<totalPages, id: \.self) { index in
                        Rectangle()
                            .frame(
                                width: currentPage == index ? screenWidth * 0.09 : screenWidth * 0.04,
                                height: screenHeight * 0.01
                            )
                            .foregroundColor(currentPage == index ? AppColors.primary : Color.gray.opacity(0.5))
                            .cornerRadius(screenWidth * 0.02)
                    }
                    Spacer()
                    Button {
                        if currentPage < totalPages - 1 {
                            currentPage += 1
                        } else {
                         
                            navigateToHome = true
//                            appState.currentRoute = .home
                        }
                    } label: {
                        Image(systemName: "arrow.right")
                            .resizable()
                            .scaledToFit()
                            .frame(width: screenWidth * 0.07, height: screenWidth * 0.07)
                            .foregroundColor(.white)
                            .padding(screenWidth * 0.04)
                            .background(AppColors.primary)
                            .cornerRadius(screenWidth * 0.05)
                    }
                }
                .padding(.bottom, screenHeight * 0.12)
                .padding(.top, screenHeight * 0.05)
                .frame(maxWidth: .infinity)
            }.padding()
//            .edgesIgnoringSafeArea(.bottom)




            VStack {
                HStack {
                    Spacer()
//                    NavigationLink {
//                        //appState.currentRoute = .home
//                        ChangeAccount()
//                        //print("Skip onboarding")
//                    } label: {
//                        MyMontserratText(text: TextUtils.ButtonText.Skip)
//                            .padding(.horizontal, screenWidth * 0.03)
//                            .padding(.vertical, screenHeight * 0.005)
//                            .background(AppColors.primaryLight)
//                            .cornerRadius(screenWidth * 0.05)
//                    }  .padding(.top, screenHeight * 0.075)
//                        .padding(.trailing, screenWidth * 0.03)
//
//                    
                    Button {
                        
                        router.setRoot(.changeAccount)
//                        ChangeAccount()
                        print("Skip onboarding")
                    } label: {
                        MyMontserratText(text: TextUtils.ButtonText.Skip)
                            .padding(.horizontal, screenWidth * 0.03)
                            .padding(.vertical, screenHeight * 0.005)
                            .background(AppColors.primaryLight)
                            .cornerRadius(screenWidth * 0.05)
                    }
                    .padding(.top, screenHeight * 0.075)
                    .padding(.trailing, screenWidth * 0.03)
                }
                Spacer()
            }
            .frame(width: screenWidth, height: screenHeight)
            .edgesIgnoringSafeArea(.all)
        }
    }
}

#Preview{
    OnboardingView()
}
// MARK: - Preview
//struct OnboardingView_Previews: PreviewProvider {
//    static var previews: some View {
//        OnboardingView()
//            .environmentObject(AppState()) // Make sure AppState is injected
//    }
//}


//import SwiftUI
//
//struct OnboardingView: View {
//    @State private var currentPage = 0
//
//    // Define the pages with different background images and text
//    let onboardingPages = [
//        OnboardingPage(imageName: ImageUtils.OnboardingImages.onbording,subImage: ImageUtils.OnboardingImages.multiple,
//                       title: TextUtils.OnboardingText.title1,
//                       subtitle: TextUtils.OnboardingText.Subtitle1,
//                       description: TextUtils.OnboardingText.description1),
//        
//        OnboardingPage(imageName: ImageUtils.OnboardingImages.onbording2,
//                       subImage: ImageUtils.OnboardingImages.multiple2,
//                       title: TextUtils.OnboardingText.title2,
//                       subtitle: TextUtils.OnboardingText.Subtitle2,
//                       description: TextUtils.OnboardingText.description2),
//        
//      
//    ]
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                TabView(selection: $currentPage) {
//                                    ForEach(0..<onboardingPages.count, id: \.self) { index in
//                                        OnboardingPageView(page: onboardingPages[index], currentPage: $currentPage, totalPages: onboardingPages.count)
//                                            .tag(index)
//                                            .padding(0) // No padding to ensure the image takes full space
//                                            .edgesIgnoringSafeArea(.all) // Ensure image covers full screen including safe areas
//                                    }
//                }
//                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // Hide the page indicator
//            }
//                .navigationBarHidden(true)
//        }
//    }
//}
//
//struct OnboardingPage {
//    let imageName: String
//    let subImage: String
//    let title: String
//    let subtitle: String
//    let description: String
//}
//
//struct OnboardingPageView: View {
//    let page: OnboardingPage
//        @Binding var currentPage: Int
//        let totalPages: Int
//    @State private var navigateToHome = false
//    let h = UIScreen.main.bounds.height
//    let w = UIScreen.main.bounds.width
//    @EnvironmentObject var appState: AppState
//
//    var body: some View {
//        ZStack {
//            
//            // Full-screen background image from the "Onboarding" folder
//            Image(page.imageName)
//                .resizable()
//                .scaledToFill() // Ensure the image covers the entire screen
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                .clipped()
//                .background(Color.white)
//                .edgesIgnoringSafeArea(.all) // Ensure the image fills the safe area
//
//            // Text and buttons on top of the image
//            VStack {
//                // Skip button at the top-right corner
//                
//                HStack {
//                    
//                    
//                    Button(action: {
//                        appState.currentRoute = .home
//                        // Skip onboarding action
//                        print("Skip onboarding")
//                    }) {
//                        MyMontserratText(text: TextUtils.ButtonText.Skip) .padding(.horizontal, 10) // Horizontal padding
//                            .padding(.vertical, 5) // Vertical padding
//                            .background(AppColors.primaryLight) // Dark background
//                            .cornerRadius(30) // Rounded corners for the button
////                     + button
////                        NavigationLink(destination:  BottomNavBar(), isActive: $navigateToHome) {
////                                            EmptyView() // An empty view that will be triggered when the navigation flag is true
////                                        }
//                    }
//                    .padding(.top,h/300) // Padding from top edge
//                    .padding(.trailing, 5) // Padding from right edge
//                   
//                }
//                .frame(maxWidth: .infinity, alignment: .trailing) // Align to right side
//                Image(page.subImage)
//                    .resizable()
//                    .scaledToFit()
//                    .padding()
//                    .padding(.vertical,h/60)
//                    .frame(width: w/1.1 ,height: h/1.8)
//                
//                
//                
//                MyMontserratText(text:page.title,fontSize:w*0.064, color: AppColors.primary,fontWeight: .bold, maxLines: 3) .padding(.bottom, h*0.005) // Minimize the space between title and subtitle
//                    .padding(.leading,w*0.015)
//                    .frame(maxWidth: .infinity, alignment: .leading) // Align to left side
////
//                
//                
//                MyMontserratText(text:page.description,fontSize:w*0.04,fontWeight: .regular, maxLines: 30) .padding(.bottom, h*0.005) // Minimize the space between title and subtitle
//                    .padding(.leading,w*0.015)
//                    .frame(maxWidth: .infinity, alignment: .leading) // Align to left
//
//               
//                    HStack(spacing: 1) {
//                                            ForEach(0..<totalPages, id: \.self) { index in
//                                                Rectangle()
//                                                    .frame(width: currentPage == index ? 35 : 15, height: 8) // Change width when selected
//                                                    .foregroundColor(currentPage == index ? AppColors.primary : Color.gray)
//                                                    .cornerRadius(15) // Optional: make the corners rounded
//                                                    .padding(.leading,5)
//                                            }
//                                        
//                                        .frame(maxWidth: .infinity, alignment: .leading) // A   lign to the left side
//
//                        
//                                        Button(action: {
//                                            print("Left Arrow Clicked")
//                                            if currentPage < totalPages - 1 {
//                                                                   currentPage += 1
//                                                               }
//                                            else {
//                                                                        // On last page, navigate to BottomNavBar
//                                                                        navigateToHome = true
//                                                                    }
//                                        }) {
//                                            Image(systemName: "arrow.right")
//                                                .resizable()
//                                                .scaledToFit()
//                                                .foregroundColor(Color.white)
//                                                .frame(width: 30, height: 30)
//                                                .padding()
//                                                
//                                        }
//                                        .frame(width: 60, height: 60)
//                                        .background(AppColors.primary) // Background color
//                                        .cornerRadius(20) // Rounded corners for the button box
//                                        .padding(.bottom, 20)
//                                        .padding(.leading , 240)
//                                    }
//                    .frame(maxWidth: .infinity, alignment: .trailing)
//                }
//                .padding(.bottom, 60)
//                .padding(.horizontal, 25)
//                .edgesIgnoringSafeArea(.all)
//                Spacer() // To push content downwards
//            }
//    }
////        .edgesIgnoringSafeArea(.all)
////      /* */ .edgesIgnoringSafeArea(.all) // Ensure the content is spread across the whole screen
//    
//}
//
//struct OnboardingView_Previews: PreviewProvider {
//    static var previews: some View {
//        OnboardingView()
//    }
//}
