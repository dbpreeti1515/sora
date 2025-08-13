import SwiftUI

struct userProfile: View {
    

    @State private var showLanguageSheet = false
    @State private var showCountrySheet = false
    @StateObject var localizationManager = LocalizationManager.shared
    // Sample toggle state for Notifications
    @State private var notificationsEnabled = false
    @StateObject private var viewModel = UserProfileVideModel()
    @EnvironmentObject var router: AppRouter
    @State var showModal = false // logout
    @State private var hasLoaded = false
    @State private var newLoader = false // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 0.8 // Controls the opacity of the entire
    @Binding var selectedTab: Int
    // Added state for scaling animation
 
    
    var body: some View {
            VStack {
                HeaderTitleView(title: "Settings")
                ZStack{
                    ScrollView(showsIndicators: false){
                        VStack(spacing: 15) {
                            
                            if SessionManager.shared.isLoggedIn {
                                ProfileHeaderView()
                            } else if SessionManager.shared.isGuest {
                                GuestProfilerView()
                            }
                            
                            // Section Title
                            
                            // Section Title
                            VStack {
                                MyMontserratText(text: "Account" ,fontSize:  w * 0.043, color: AppColors.primary, fontWeight: .bold)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.top, 20)
                                
                                // Account menu items
                                VStack(spacing: 0) {
                                    
                                    
                                    Button(action: {
                                   NavigationCallbackManager.shared.onMyOrderCompletion = {
                                                selectedTab = 0
                                     }
                                    router.navigate(to: .myOrderView)
                                    }){
                                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.myorder, title: "My Orders") {
                                            NextArrowView()
                                        }
                                    }
                                    
                                    
                                    DottedDivider(color: AppColors.primary.opacity(0.1), dashWidth: 1, dashSpacing: 0, height: 0.5)
                                    
                                    Button(action: {
                                        router.navigate(to: .myAddressView(fromWare: 0))
                                    }){
                                        ProfileMenuItem(iconName:ImageUtils.ProfileScreen.myaddress, title: "myAddresses") {
                                            NextArrowView()
                                        }
                                    }
                                    
                                    
                                    DottedDivider(color: AppColors.primary.opacity(0.1), dashWidth: 1, dashSpacing: 0, height: 0.5)
                                    Button {
                                            router.navigate(to: .notificationView)
                                    } label: {
                                        ProfileMenuItem(iconName:ImageUtils.ProfileScreen.notification, title: "Notifications") {
                                            HStack {
                                                
                                                Toggle("",  isOn: Binding(
                                                    get: { notificationsEnabled },
                                                    set: { newValue in
                                                        notificationsEnabled = newValue
                                                        // ✅ Handle the value change here
                                                        if SessionManager.shared.isLoggedIn {
                                                            Task {
                                                                await viewModel.notificationOnAndOff(status: newValue) { status in
                                                                    // notificationsEnabled = true
                                                                }
                                                            }
                                                        } else if SessionManager.shared.isGuest {
                                                            router.navigate(to: .notificationView)
                                                            notificationsEnabled = false
                                                        }
                                                    }
                                                ))
                                                .toggleStyle(CustomToggleStyle(onColor: AppColors.primary, offColor: Color.gray.opacity(0.3), knobSize: 28))
                                                .labelsHidden()
                                                
                                                .onAppear {
                                                    Task {
                                                        if SessionManager.shared.isLoggedIn {
                                                            await viewModel.fetchNotificationStatus { status in
                                                                notificationsEnabled = status
                                                            }
                                                        }
                                                    }
                                                }
                                                NextArrowView()
                                            }
                                            
                                        }
                                    }
                                    
                                    
                                    
                                    
                                    DottedDivider(color: AppColors.primary.opacity(0.1), dashWidth: 1, dashSpacing: 0, height: 0.5)
                                    
                                    Button(action: {
                                        withAnimation {
                                            showLanguageSheet = true
                                        }
                                    }) {
                                        ProfileMenuItem(
                                            iconName: ImageUtils.ProfileScreen.language,
                                            title: "Languages",
                                            trailingText: localizationManager.currentLanguage == "ar" ? "الإنجليزية" : "English") {
                                                NextArrowView()
                                            }
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    
                                    
                                }
                                
                            }
                            
                            
                            
                            // Others Section
                            VStack {
                                MyMontserratText(text: "Others" ,fontSize:  w * 0.043, color: AppColors.primary, fontWeight: .bold)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.top, 19)
                                
                                
                                VStack(spacing: 0) {
                                    
                                    Button(action: {
                                        router.navigate(to: .termsAndcondationView(endPoints: APIConstants.Endpoints.termsAndConditions))
                                    }){
                                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.tc, title: "Terms & Conditions") {
                                            NextArrowView()
                                        }
                                    }
                                    
                                    
                                    
                                    DottedDivider(color: AppColors.primary.opacity(0.1), dashWidth: 1, dashSpacing: 0, height: 0.5)
                                    
                                    
                                    
                                    Button(action: {
                                        //                            router.navigate1(to: .myOrderView, inTab: 4)
                                        
                                        router.navigate(to: .termsAndcondationView(endPoints: APIConstants.Endpoints.privacyPolicy))
                                    }){
                                        ProfileMenuItem(iconName:ImageUtils.ProfileScreen.privacypolicy, title: "privacyPolicies") {
                                            NextArrowView()
                                        }
                                    }
                                    
                                    DottedDivider(color: AppColors.primary.opacity(0.1), dashWidth: 1, dashSpacing: 0, height: 0.5)
                                    
                                    
                                    Button(action: {
                                        //                            router.navigate1(to: .myOrderView, inTab: 4)
                                        
                                        router.navigate(to: .FAQView)
                                    }){
                                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.faq, title: "FAQ’s") {
                                            NextArrowView()
                                        }
                                    }
                                    
                                    
                                    DottedDivider(color: AppColors.primary.opacity(0.1), dashWidth: 1, dashSpacing: 0, height: 0.5)
                                    
                                    
                                    Button(action: {
                                        
                                        router.navigate(to: .termsAndcondationView(endPoints: APIConstants.Endpoints.aboutUs))
                                    }){
                                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.AboutUs, title: "About Us") {
                                            NextArrowView()
                                        }
                                    }
                                    
                                }
                            }
                            
                            VStack(spacing: 16){
                                if SessionManager.shared.isLoggedIn {
                                    CustomButton(title: "Have an issue? Contact us",titleColor: AppColors.buttonwhatsAppColor,backgroundColor: AppColors.buttonwhatsAppColor.opacity(0.1), height: w * 0.182,fontWeight: .bold, imageName: "imgWhatsApp") {
                                        ValidationManager.shared.openWhatsApp(phoneNumber: WhatsAppNumber.phoneNumber, message: WhatsAppNumber.whatsMessage)
                                    }
                                    
                                    CustomButton(title: "Log out",titleColor: AppColors.primary,backgroundColor: AppColors.buttonBgLightColor, fontWeight: .bold) {
                                        showModal = true
                                    }
                                    .buttonStyle(PlainButtonStyle()) // so button looks like normal list row
                                    .sheet(isPresented: $showModal) {
                                        LogoutView(isShowingDeleteConfirmation: $showModal) {
                                            overlayOpacity = 0.8
                                            newLoader = true
                                            Task {
                                                await logoutApiCall()
                                            }
                                            
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                                                withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                                                    overlayOpacity = 0.0 // Start the fade-out animation
                                                }

                                                // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                                                // This duration should match or be slightly longer than the 'withAnimation' duration.
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                                                    newLoader = false // Remove the loader entirely
                                                }
                                            }

                                        }
                                    }
                                    
                                    
                                } else if SessionManager.shared.isGuest {
                                    CustomButton(title: "Log in",titleColor: AppColors.primary,backgroundColor: AppColors.buttonBgLightColor, fontWeight: .bold) {
                                        router.navigate(to: .changeAccount)
                                    }
                                    
                                    CustomButton(title: "Have an issue? Contact us",titleColor: AppColors.buttonwhatsAppColor,backgroundColor: AppColors.buttonwhatsAppColor.opacity(0.1), height: w * 0.182,fontWeight: .bold, imageName: "imgWhatsApp") {
                                        ValidationManager.shared.openWhatsApp(phoneNumber: WhatsAppNumber.phoneNumber, message: WhatsAppNumber.whatsMessage)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom , w * 0.05)
                        
                    }
                    if newLoader {
                        Color.white
    //                        .ignoresSafeArea()
                            .opacity(overlayOpacity) // Apply opacity to the entire overlay
                            .overlay(
                                VStack {
                                    LottieView1("loading_animation")
                                        .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                       
                                }
                            )
                            .transition(.opacity) // This transition applies when 'newLoader' changes
                            .zIndex(1)
                    }

                }
            }
            .navigationBarBackButtonHidden(true) // Hide the back button
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.clear
                    .frame(height: 0)
                    .background(Color.white)
            }
      
        .sheet(isPresented: $showLanguageSheet) {
          
            SelectLanguageView(showModal: $showModal) { status in
                print("Language updated!")
                 selectedTab = 0
            }
            .presentationBackground(AppColors.presentViewColor.opacity(0.8))
                .transition(.opacity.animation(.easeOut(duration: 0.2)))
        }
          .environmentObject(localizationManager)

    }
    
    func logoutApiCall() async {
        Task {
            await viewModel.logoutUser { status in
               // if status {
                    logoutAndReset()
               // }
            }
        }
    }
    
    func logoutAndReset() {
        SessionManager.shared.logout()
        BottomViewModel.shared.cartItemCount = 0
        router.setRoot(.changeAccount)
    }
}

// Reusable menu item view
struct ProfileMenuItem<TrailingView: View>: View {
    let iconName: String
    let title: String
    var trailingText: String? = nil
    var trailingView: TrailingView

    init(iconName: String, title: String, trailingText: String? = nil, @ViewBuilder trailingView: () -> TrailingView = { EmptyView() }) {
        self.iconName = iconName
        self.title = title
        self.trailingText = trailingText
        self.trailingView = trailingView()
    }
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
    var body: some View {
        HStack {
            Image(iconName)
                .resizable()
                .foregroundColor(AppColors.primary)
                .frame(width: w * 0.054,height: w * 0.054)
            
            MyMontserratText(text: title, fontSize: w * 0.038, color: .black, fontWeight: .medium)
               
            
            Spacer()
            
            if let trailingText = trailingText {
                MyMontserratText(text: trailingText, fontSize: w * 0.032, color: AppColors.primary, fontWeight: .bold)
            }
            
            trailingView
        }
       // .padding(.horizontal)
        .frame(height: h * 0.054)
    }
}


struct CustomToggleStyle: ToggleStyle {
    var onColor = Color.brown
    var offColor = Color.gray.opacity(0.3)
    var knobSize: CGFloat = 15
    var knobheight: CGFloat = 36
    
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            
            Spacer()
            
            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                RoundedRectangle(cornerRadius: knobSize / 2)
                    .fill(configuration.isOn ? onColor : offColor)
                    .frame(width: 55, height: knobSize)
                
                Circle()
                    .fill(Color.white)
                    .frame(width: 25, height: 20)
                    .shadow(radius: 1)
                    .padding(2)
                    .scaleEffect(configuration.isOn ? 1.1 : 1)
                    .animation(.easeInOut(duration: 0.2), value: configuration.isOn)
            }
            .onTapGesture {
                configuration.isOn.toggle()
            }
        }
        .frame(width: knobSize * 2, height: knobSize)
    }
}
struct DottedDivider: View {
    var color: Color = AppColors.primary
    var dashWidth: CGFloat = 4
    var dashSpacing: CGFloat = 4
    var height: CGFloat = 0.8

    var body: some View {
        Rectangle()
            .stroke(style: StrokeStyle(lineWidth: height, dash: [dashWidth, dashSpacing]))
            .foregroundColor(color)
            .frame(height: height)
            .edgesIgnoringSafeArea(.horizontal)
            .padding(.vertical,5)
    }
}
#Preview("English"){
    userProfile(selectedTab: .constant(0))
}

#Preview("Arbic"){
    userProfile(selectedTab: .constant(0)).environment(\.locale, Locale(identifier: "ar"))
                    .environment(\.layoutDirection, .rightToLeft)
                  
}



// The Next Screen View
struct NextArrowView: View {
    let width = UIScreen.main.bounds.width
    var body: some View {
        VStack {
            Image("imgNext") // Image displayed on the next screen
                .resizable()
                .scaledToFit()
                .frame(width: width * 0.043, height: width * 0.043) // Adjust size based on your design
            
        }
    }
}
