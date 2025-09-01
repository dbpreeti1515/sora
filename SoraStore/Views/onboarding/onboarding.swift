import SwiftUI

// MARK: - Main Onboarding View
struct OnboardingView: View {
    @State private var currentPage = 0
    @StateObject private var homeViewModel = HomeViewModel()
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @EnvironmentObject var router: AppRouter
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
           VStack(spacing: 0) {
               TabView(selection: $currentPage) {
                   ForEach(0..<onboardingPages.count, id: \.self) { index in
                       OnboardingPageView(
                           page: onboardingPages[index],
                           currentPage: index
                       )
                       .tag(index)
                       // The .edgesIgnoringSafeArea(.all) is handled by the ZStack within OnboardingPageView
                   }
               }
               .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

               // Page indicators and navigation button
               HStack(spacing: 8) {
                   ForEach(0..<onboardingPages.count, id: \.self) { index in
                       Rectangle()
                           .frame(
                               width: currentPage == index ? w * 0.107 : w * 0.0534, // Use fixed values or dynamic based on geometry
                               height: w * 0.0267
                           )
                           .foregroundColor(currentPage == index ? AppColors.primary : Color.gray.opacity(0.5))
                           .cornerRadius(5) // Half of height for pill shape if height is 8
                           .onTapGesture {
                               withAnimation {
                                   currentPage = index // Allow tapping indicators to change page
                               }
                           }
                   }

                   Spacer()

                   Button {
                       withAnimation {
                           if currentPage < onboardingPages.count - 1 {
                               currentPage += 1
                           } else {
                               router.navigate(to: .changeAccount)
                               SessionManager.shared.isfirstTimeInstall = true
                           }
                       }
                   } label: {
                       Image("imgNextArrow")
                           .padding(8.9)
                           .frame(width: 40, height: 40) // Fixed size for icon
                           .foregroundColor(.white)
                           .background(AppColors.primary)
                           .cornerRadius(w *  0.022) // Half of width/height for circular button
                   }
               }
               .padding(.horizontal, 20)
               .padding(.bottom, 40)
               //.background(AppColors.screenBg)
               // Adjust as needed for safe area
           }
           .task {
               await homeViewModel.fetchAllData()
             //  
           }
           .background(AppColors.screenBg)
           .navigationBarHidden(true) // Deprecated, use .toolbar(.hidden, for: .navigationBar)
           .toolbar(.hidden, for: .navigationBar) // Hide the navigation bar
           .edgesIgnoringSafeArea(.all) // Let the content extend to edges if needed for overall view, but handle safe areas for specific content within pages.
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
    let currentPage:Int
    
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        ZStack {
            // Background Image
            if currentPage == 0 {
                Image(page.imageName)
                    .resizable()
                    .scaledToFill() // Use scaledToFill to ensure it covers the entire screen
                    .ignoresSafeArea() // Let the image ignore all safe areas
            } else {
                Image(page.imageName)
                    .resizable()
                    .padding(.top, -20)
                    .scaledToFill() // Use scaledToFill to ensure it covers the entire screen
                    .ignoresSafeArea() // Let the image ignore all safe areas
            }
            VStack {
                Spacer() // Pushes content to the bottom

                // Sub Image
                if currentPage == 0 {
                    Image(page.subImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: UIScreen.main.bounds.width * 0.7) // Use width-based scaling
                        .padding(.bottom, 20) // Add some spacing below the sub-image
                } else {
                    Image(page.subImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: UIScreen.main.bounds.width * 0.92) // Use width-based scaling
                        .padding(.bottom, 20) // Add some spacing below the sub-image
                }
                
             

                VStack(alignment: .leading, spacing: 10) { // Align text to leading, add spacing
                    // Title Text
                    MyMontserratText(
                        text: page.title,
                        fontSize: w * 0.065, // Use more direct font sizes, or a scalable custom font helper
                        color: AppColors.primary,
                        fontWeight: .bold,
                        maxLines: 2
                    )

                    // Description Text
                    MyMontserratText(
                        text: page.description,
                        fontSize: w * 0.038, // More direct font size
                        color: AppColors.secondaryText,
                        fontWeight: .regular,
                        maxLines: nil // Allow description to take as many lines as needed
                    )
                }
                .padding(.horizontal, 10) // Padding for the text content
                .padding(.bottom, UIScreen.main.bounds.height * 0.13) // Adjust this to push text up from the bottom, leave space for indicators/button
            }
        }
    }
}

#Preview{
    OnboardingView()
}
