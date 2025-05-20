import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    
    // Define the pages with different background images and text
    let onboardingPages = [
        OnboardingPage(imageName: ImageUtils.OnboardingImages.onbording,subImage: ImageUtils.OnboardingImages.multiple,
                       title: TextUtils.OnboardingText.title1,
                       subtitle: TextUtils.OnboardingText.Subtitle1,
                       description: TextUtils.OnboardingText.description1),
        
        OnboardingPage(imageName: ImageUtils.OnboardingImages.onbording2,
                       subImage: ImageUtils.OnboardingImages.multiple2,
                       title: TextUtils.OnboardingText.title2,
                       subtitle: TextUtils.OnboardingText.Subtitle2,
                       description: TextUtils.OnboardingText.description2),
        
      
    ]

    var body: some View {
        NavigationView {
            VStack {
                TabView(selection: $currentPage) {
                                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                                        OnboardingPageView(page: onboardingPages[index], currentPage: $currentPage, totalPages: onboardingPages.count)
                                            .tag(index)
                                            .padding(0) // No padding to ensure the image takes full space
                                            .edgesIgnoringSafeArea(.all) // Ensure image covers full screen including safe areas
                                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // Hide the page indicator
            }
        }
    }
}

struct OnboardingPage {
    let imageName: String
    let subImage: String
    let title: String
    let subtitle: String
    let description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
        @Binding var currentPage: Int
        let totalPages: Int
    @State private var navigateToHome = false
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
    var body: some View {
        ZStack {
            
            // Full-screen background image from the "Onboarding" folder
            Image(page.imageName)
                .resizable()
                .scaledToFill() // Ensure the image covers the entire screen
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .background(Color.white)
                .edgesIgnoringSafeArea(.all) // Ensure the image fills the safe area

            // Text and buttons on top of the image
            VStack {
                // Skip button at the top-right corner
                
                HStack {
                    Button(action: {
                        navigateToHome = true
                        // Skip onboarding action
                        print("Skip onboarding")
                    }) {
                        Text(TextUtils.ButtonText.Skip)
                            .font(TextStyle.Small12.font)
                            .foregroundColor(TextStyle.Small12.color)
                            .padding(.horizontal, 10) // Horizontal padding
                            .padding(.vertical, 5) // Vertical padding
                            .background(AppColors.primaryLight) // Dark background
                            .cornerRadius(30) // Rounded corners for the button
                        NavigationLink(destination:  BottomNavBar(), isActive: $navigateToHome) {
                                            EmptyView() // An empty view that will be triggered when the navigation flag is true
                                        }
                    }
                    .padding(.top,h/300) // Padding from top edge
                    .padding(.trailing, 5) // Padding from right edge
                   
                }
                .frame(maxWidth: .infinity, alignment: .trailing) // Align to right side
                Image(page.subImage)
                    .resizable()
                    .scaledToFit()
                    .padding()
                    .padding(.vertical,h/60)
                    .frame(width: w/1.1 ,height: h/1.8)
//                    .background(Color.gray)
                
                // Title text ("Welcome to") with custom style
                Text(page.title)
                    .font(TextStyle.Medium24.font)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
                    .padding(.bottom, 2) // Minimize the space between title and subtitle
                    .padding(.leading,15)
                    .frame(maxWidth: .infinity, alignment: .leading) // Align to left side
                
                // Subtitle text ("Sora Store") with custom style
                
                // Description text with custom style
                Text(page.description)
                    .font(TextStyle.Body.font)
                    .fontWeight(TextStyle.Body.weight)
                    .foregroundColor(TextStyle.Body.color)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 20) // Add horizontal padding for readability
                    .padding(.vertical, 10)
                    .lineSpacing(TextStyle.Small10.lineHeight - 15) // line height adjustment
//                    .kerning(TextStyle.Small10.letterSpacing)
                    .frame(maxWidth: .infinity, alignment: .leading) // Align to left side
                
                // Next button (Arrow)
               
                    HStack(spacing: 1) {
                                            ForEach(0..<totalPages, id: \.self) { index in
                                                Rectangle()
                                                    .frame(width: currentPage == index ? 35 : 15, height: 8) // Change width when selected
                                                    .foregroundColor(currentPage == index ? AppColors.primary : Color.gray)
                                                    .cornerRadius(15) // Optional: make the corners rounded
                                                    .padding(.leading,5)
                                            }
                                        
                                        .frame(maxWidth: .infinity, alignment: .leading) // A   lign to the left side

                        
                                        Button(action: {
                                            print("Left Arrow Clicked")
                                            if currentPage < totalPages - 1 {
                                                                   currentPage += 1
                                                               }
                                            else {
                                                                        // On last page, navigate to BottomNavBar
                                                                        navigateToHome = true
                                                                    }
                                        }) {
                                            Image(systemName: "arrow.right")
                                                .resizable()
                                                .scaledToFit()
                                                .foregroundColor(Color.white)
                                                .frame(width: 30, height: 30)
                                                .padding()
                                                
                                        }
                                        .frame(width: 60, height: 60)
                                        .background(AppColors.primary) // Background color
                                        .cornerRadius(20) // Rounded corners for the button box
                                        .padding(.bottom, 20)
                                        .padding(.leading , 240)
                                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.bottom, 60)
                .padding(.horizontal, 25)
                .edgesIgnoringSafeArea(.all)
                Spacer() // To push content downwards
            }
    }
//        .edgesIgnoringSafeArea(.all)
//      /* */ .edgesIgnoringSafeArea(.all) // Ensure the content is spread across the whole screen
    
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
