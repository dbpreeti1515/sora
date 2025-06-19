import SwiftUI

struct userProfile: View {
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
    @State private var showLanguageSheet = false
    @State private var showCountrySheet = false
    @StateObject var localizationManager = LocalizationManager.shared
    // Sample toggle state for Notifications
    @State private var notificationsEnabled = true
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        
        NavigationView {
            ScrollView{
                VStack(spacing: 15) {
                    // Header
                    HStack {
                        MyMontserratText(text:"Settings" , fontSize:  w * 0.045, fontWeight: .bold)
                        
                        
                        
                        
                        
                        
                    }
                    .padding(.top, h * 0.02)
                    .padding(.horizontal, w * 0.04)
                    
                    // Profile Card
                    HStack(spacing: w * 0.05) {
                        ZStack {
                            Circle()
                                .fill(AppColors.primaryLight)
                                .frame(width: w * 0.15, height: w * 0.15)
                                .shadow(radius: 4) // Optional shadow to match the style
                            
                            // Avatar Icon (You can replace this with any image or icon)
                            Image(ImageUtils.ProfileScreen.userAvtar)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(red: 0.44, green: 0.25, blue: 0.2)) // Same brown color from the image
                                .frame(width: w * 0.1, height: w * 0.1)
                        }
                        
                        VStack(alignment: .leading, spacing: h * 0.005) {
                            Text("Fahad Alajmi") // Change name dynamically
                                .font(.system(size: 18))
                                .fontWeight(.semibold)
                                .foregroundColor(.black)
                            
                            Text("+965 9876 5432") // Change phone number dynamically
                                .font(.body)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            // Edit profile action
                        }) {
                            Image(ImageUtils.ProfileScreen.pensil) // Using system image for simplicity
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.08, height: h * 0.07)
                                .foregroundColor(Color.primary)
                        }
                    }
                    .padding(.horizontal, w * 0.04)
                    
                    // Section Title
                    MyMontserratText(text: "Account" ,fontSize:  h * 0.028, color: AppColors.primary, fontWeight: .bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, w * 0.04)
                        .padding(.top, 20)
                    
                    // Account menu items
                    VStack(spacing: 5) {
                        
                        
                        Button(action: {
                            //                            router.navigate1(to: .myOrderView, inTab: 4)
                            
                            router.navigate(to: .myOrderView)
                        }){
                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.myorder, title: "My orders")
                        }
                        //                        NavigationLink(destination: MyOrderView()) {
                        //
                        //                        }
                        //                        .buttonStyle(PlainButtonStyle()) // To remove default button styling if needed
                        
                        //                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.myorder, title: "My orders")
                        
                        Divider().padding(.horizontal)
                        
                        
                        
                        Button(action: {
                            //                            router.navigate1(to: .myOrderView, inTab: 4)
                            
                            router.navigate(to: .myAddressView)
                        }){
                            ProfileMenuItem(iconName:ImageUtils.ProfileScreen.myaddress, title: "My Addresses")
                        }
                        Divider().padding(.horizontal)
                        //                        NavigationLink(destination: MyAddressesView()){
                        //                            ProfileMenuItem(iconName:ImageUtils.ProfileScreen.myaddress, title: "My Addresses")
                        //                        }.buttonStyle(PlainButtonStyle())
                        //
                        //                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                        //                            .padding(.horizontal)
                        ProfileMenuItem(iconName:ImageUtils.ProfileScreen.notification, title: "Notifications") {
                            Toggle("", isOn: $notificationsEnabled)
                                .toggleStyle(CustomToggleStyle(onColor: Color.brown, offColor: Color.gray.opacity(0.3), knobSize: 28))
                                .labelsHidden()
                        }
                        Divider().padding(.horizontal)
                        //                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                        //                            .padding(.horizontal)
                        Button(action: {
                            
                            showLanguageSheet = true
                        }) {
                            ProfileMenuItem(
                                iconName: ImageUtils.ProfileScreen.language,
                                title: "Languages",
                                trailingText: localizationManager.currentLanguage == "ar" ? "عربي" : "English"
                            )
                        }
                        .buttonStyle(PlainButtonStyle()) // so button looks like normal list row
                        //                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.language, title: "Languages", trailingText: "English")
                        .sheet(isPresented: $showLanguageSheet) {
                            SelectLanguageView()
                        }
                        
                        //                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                        //                            .padding(.horizontal)
                        //                        Button(action:{
                        //                            showCountrySheet = true
                        //                        }){
                        //
                        //                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.country, title: "Country", trailingText: "Kuwait")
                        //                        }
                        
                        .sheet(isPresented: $showCountrySheet) {
                            SelectCountryView()
                        }
                        
                    }
                    .cornerRadius(10)
                    
                    
                    // Others Section
                    MyMontserratText(text: "Others" ,fontSize:  h * 0.028, color: AppColors.primary, fontWeight: .bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, w * 0.04)
                        .padding(.top, 10)
                    
                    VStack(spacing: 0) {
                        
                        
                        
                        Button(action: {
                            //                            router.navigate1(to: .myOrderView, inTab: 4)
                            
                            router.navigate(to: .termsAndcondationView)
                        }){
                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.tc, title: "Terms & Conditions")
                        }
                        Divider().padding(.horizontal)
                        
                        
                        //                        NavigationLink(destination: TermsConditionsView()){
                        //                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.tc, title: "Terms & Conditions")
                        //                        }.buttonStyle(PlainButtonStyle())
                        //
                        //
                        
                        //
                        //
                        //
                        
                        
                        Button(action: {
                            //                            router.navigate1(to: .myOrderView, inTab: 4)
                            
                            router.navigate(to: .privacyPolicyView)
                        }){
                            ProfileMenuItem(iconName:ImageUtils.ProfileScreen.privacypolicy, title: "Privacy policies")
                        }
                        Divider().padding(.horizontal)
                        //                        NavigationLink(destination: PrivacyPoliciesView()){
                        //                            ProfileMenuItem(iconName:ImageUtils.ProfileScreen.privacypolicy, title: "Privacy policies")
                        //                        }
                        
                        
                        
                        //
                        
                        
                        Button(action: {
                            //                            router.navigate1(to: .myOrderView, inTab: 4)
                            
                            router.navigate(to: .FAQView)
                        }){
                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.faq, title: "FAQ’s")
                        }
                        //                        NavigationLink(destination: FAQView()){
                        //
                        //                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.faq, title: "FAQ’s")
                        //                        }
                        Divider().padding(.horizontal)
                        
                        
                        
                        Button(action: {
                            //                            router.navigate1(to: .myOrderView, inTab: 4)
                            
                            router.navigate(to: .aboutUsView)
                        }){
                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.AboutUs, title: "About Us")
                        }
                        Spacer(minLength: h * 0.001) 
                        ContactUsButton()
                        Spacer(minLength: h * 0.01)
                        
                        MyMontserratText(text: TextUtils.userProfile.logout,
                                         fontSize: 16,
                                         
                                         color:  AppColors.primary, fontWeight: .semibold) .padding(.horizontal,w * 0.37   )
                            .frame(height: h * 0.075
                            )
                            .background(AppColors.primaryLight)
                            .cornerRadius(20)
                        
                        //                        NavigationLink(destination: AboutUsView()){
                        //
                        //                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.AboutUs, title: "About Us")
                        //                        }
                        
                        
                        
                        
                        
                        //                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.contactus, title: "Contact Us!")
                    }
                    //            .background(Color.white)
                    .cornerRadius(10)
                    //            .padding(.horizontal, w * 0.04)
                    //            .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
                    
                    Spacer()
                }
                .background(Color.white)
                .edgesIgnoringSafeArea(.bottom)
            }
            .navigationBarBackButtonHidden(true) // Hide the back button
            //            .navigationTitle("Profile")
            //            .toolbar {
            //                          ToolbarItem(placement: .navigationBarTrailing) {
            //                              NavigationLink(destination: notificationView()) {
            //                                  Image(systemName: "bell")
            //                                      .resizable()
            //                                      .scaledToFit()
            //                                      .frame(width: 50, height: 50)
            //                                      .foregroundColor(.black)
            //                                      .padding(13)
            //                                      .background(AppColors.primaryLight)
            //                                      .clipShape(Circle())
            //                              }
            //                          }
            //                      }
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.clear
                    .frame(height: 0)
                    .background(Color.white)
            }
        }
        .environmentObject(localizationManager)
        // if you want to hide default nav bar
    }
}


struct ContactUsButton: View {
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    
    var body: some View {
        HStack {
            Image(ImageUtils.ProfileScreen.whatsapp) // Replace with your desired WhatsApp icon if needed
                .resizable()
                .scaledToFit()
                .frame(width: w * 0.06, height: w * 0.06)
                .foregroundColor(Color.green) // Use your desired icon color
            MyMontserratText(text: TextUtils.userProfile.issue,
                             fontSize: 16,
                             
                             color:  AppColors.successColour, fontWeight: .semibold)
            //            Text(TextUtils.userProfile.issue)
            //                .font(.system(size: 16, weight: .semibold))
            //                .foregroundColor(Color.green) // Match the text color to your design
        }
        .padding(.horizontal,w * 0.14   )
        .frame(height: h * 0.080
        )
        .background(Color.green.opacity(0.1))
        .cornerRadius(20)
        //        .overlay(
        //            RoundedRectangle(cornerRadius: 12)
        //                .stroke(Color.green, lineWidth: 1)
        //        )
    }
}
struct SelectLanguageView: View {
    let h = UIScreen.main.bounds.height
    @Environment(\.dismiss) private var dismiss
    @StateObject var localizationManager = LocalizationManager.shared
    @State private var selectedLanguage: Language = .english
    
    private let w = UIScreen.main.bounds.width
    
    enum Language: String, CaseIterable, Identifiable {
        case english = "English"
        case arabic = "عربي"
        
        var id: String { rawValue }
        
        var flagImageName: String {
            switch self {
            case .english:
                return ImageUtils.CountryFlag.English_flag  // Add this asset in your project
            case .arabic:
                return ImageUtils.CountryFlag.United_Arab_Emirates // Add this asset in your project
            }
        }
        
        var languageCode: String {
            switch self {
            case .english:
                return "en" // Add this asset in your project
            case .arabic:
                return "ar" // Add this asset in your project
            }
        }
        
    }
    
    init() {
        let current = LocalizationManager.shared
        _selectedLanguage = State(initialValue: current.currentLanguage == "ar" ? .arabic : .english)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Header with title and close button
            HStack {
                MyMontserratText(text: "Select Language",
                                 fontSize: w * 0.045,
                                 color: AppColors.primary,fontWeight: .bold )
                
                Spacer()
                
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.gray)
                        .font(.system(size: w * 0.06, weight: .semibold))
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            Divider()
            
            // Language options
            VStack(spacing: 15) {
                ForEach(Language.allCases) { language in
                    Button(action: {
                        selectedLanguage = language
                    }) {
                        HStack {
                            Image(language.flagImageName)
                                .resizable()
                                .frame(width: w*0.1, height: w*0.1)
                                .clipShape(RoundedRectangle(cornerRadius: w*0.05))
                            MyMontserratText(text:language.rawValue,fontWeight: .medium)
                            
                            Spacer()
                            
                            if selectedLanguage == language {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color.green)
                                    .font(.system(size: w * 0.06))
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if language != Language.allCases.last {
                        Divider()
                            .padding(.leading, 50)
                    }
                }
            }
            
            Spacer()
            
            // Continue button
            
            CustomButton(title: "Continue") {
                print("Selected language: \(selectedLanguage.rawValue)")
                if selectedLanguage == .english {
                    localizationManager.changeLanguage(to: "en")
                } else {
                    localizationManager.changeLanguage(to: "ar")
                }
                dismiss()
            }
            
            
        }
        
        .presentationDetents([.fraction(0.45)]) // iOS 16+ sheet height control
        .background(Color.white)
        .cornerRadius(25)
        .padding()
        
    }
}






struct SelectCountryView: View {
    //    let screenWidth = UIScreen.main.bounds.width
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCountry: Country = .kuwait
    
    enum Country: String, CaseIterable, Identifiable {
        case kuwait = "Kuwait"
        case saudiArabia = "Kingdom of Saudi Arabia"
        case uae = "United Arab Emirates"
        case qatar = "Qatar"
        case oman = "Oman"
        case bahrain = "Bahrain"
        
        var id: String { rawValue }
        
        var flagImageName: String {
            switch self {
            case .kuwait: return ImageUtils.CountryFlag.Kuwait
            case .saudiArabia: return ImageUtils.CountryFlag.Kingdom_of_Saudi_Arabia
            case .uae: return ImageUtils.CountryFlag.United_Arab_Emirates
            case .qatar: return ImageUtils.CountryFlag.Qatar
            case .oman: return ImageUtils.CountryFlag.Oman
            case .bahrain: return ImageUtils.CountryFlag.Bahrain
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with title and close button
            HStack {
                MyMontserratText(text: "Select Country",
                                 fontSize: w*0.045,
                                 color: AppColors.primary,fontWeight: .bold )
                
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(.gray)
                        .font(.system(size: w * 0.06, weight: .semibold))
                }
            }
            .padding(.horizontal)
            .padding(.vertical, h*0.03)
            
            Divider()
            
            // Country list
            VStack(spacing: 10) {
                ForEach(Country.allCases) { country in
                    Button {
                        selectedCountry = country
                    } label: {
                        HStack(spacing: 15) {
                            Image(country.flagImageName)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: w * 0.08, height: w * 0.08)
                                .clipShape(Circle())
                            
                            
                            MyMontserratText(text:country.rawValue,fontWeight: .medium)
                            //
                            
                            Spacer()
                            
                            if selectedCountry == country {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color.green)
                                    .font(.system(size: w * 0.06))
                            }
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if country != Country.allCases.last {
                        Divider()
                            .padding(.leading, w * 0.18)
                    }
                }
            }
            .padding(.horizontal, 5)
            
            Spacer()
            
            // Continue button
            
            
            
            CustomButton(title: "Continue") {
                //                print("Selected language: \(sele.rawValue)")
                dismiss()
            }
        }
        .presentationDetents([.fraction( h*0.00085)]) // iOS 16+ sheet height control
        .background(Color.white)
        .cornerRadius(25)
        .padding(.horizontal)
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
                .foregroundColor(Color.brown)
                .frame(width: w * 0.07,height: h * 0.03)
            
            MyMontserratText(text: title, fontSize: h * 0.017, color: .black, fontWeight: .medium)
            
            
            Spacer()
            
            if let trailingText = trailingText {
                Text(trailingText)
                    .foregroundColor(Color.brown)
                    .fontWeight(.bold)
            }
            
            trailingView
        }
        .padding(.horizontal)
        .frame(height: 44)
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
    userProfile()
}

#Preview("Arbic"){
    userProfile().environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
    
}

