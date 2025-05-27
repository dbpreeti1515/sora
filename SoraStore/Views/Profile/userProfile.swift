import SwiftUI

struct userProfile: View {
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
    @State private var showLanguageSheet = false

    // Sample toggle state for Notifications
    @State private var notificationsEnabled = true
    
    var body: some View {
        
        NavigationView {
            ScrollView{
                VStack(spacing: 15) {
                    // Header
                    HStack {
                        Text("Profile")
                            .font(TextStyle.black36.font)
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Button(action: {
                            // Notification bell action
                        }) {
                            Image(systemName: "bell")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.07, height: h * 0.04)
                                .foregroundColor(.black)
                                .padding(13)
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, h * 0.02)
                    .padding(.horizontal, w * 0.04)
                    
                    // Profile Card
                    HStack(spacing: w * 0.05) {
                        Image(ImageUtils.wellcomeImages.dummy) // Replace with your image asset
                            .resizable()
                            .scaledToFill()
                            .frame(width: w * 0.18, height: w * 0.18)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(AppColors.primary, lineWidth: 2))
                        
                        VStack(alignment: .leading, spacing: h * 0.005) {
                            Text("Leslie Alexander")
                                .font(TextStyle.Small18.font)
                                .fontWeight(.semibold)
                                .foregroundColor(.black)
                            
                            Text("(308) 555-0121")
                                .font(.body)
                                .foregroundColor(.black)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            // Edit profile action
                        }) {
                            Image(ImageUtils.ProfileScreen.pensil)
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.08, height: h * 0.07)
                                .foregroundColor(AppColors.primary)
                        }
                    }
                    .padding(.horizontal, w * 0.04)
                    
                    // Section Title
                    Text("Account")
                        .font(TextStyle.Medium24.font)
                        .foregroundColor(AppColors.primary)
                        .bold()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, w * 0.04)
                        .padding(.top, 20)
                    
                    // Account menu items
                    VStack(spacing: 0) {
                        
                        NavigationLink(destination: MyOrderView()) {
                            ProfileMenuItem(iconName: ImageUtils.ProfileScreen.myorder, title: "My orders")
                        }
                        .buttonStyle(PlainButtonStyle()) // To remove default button styling if needed

//                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.myorder, title: "My orders")
                        
                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                            .padding(.horizontal)
                        
                        NavigationLink(destination: MyAddressesView()){
                            
                            ProfileMenuItem(iconName:ImageUtils.ProfileScreen.myaddress, title: "My Addresses")

                        }.buttonStyle(PlainButtonStyle())
               
                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                            .padding(.horizontal)
                        ProfileMenuItem(iconName:ImageUtils.ProfileScreen.notification, title: "Notifications") {
                            Toggle("", isOn: $notificationsEnabled)
                                .toggleStyle(CustomToggleStyle(onColor: Color.brown, offColor: Color.gray.opacity(0.3), knobSize: 28))
                                .labelsHidden()
                        }
                        
                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                            .padding(.horizontal)
                        Button(action: {
                            print("DDDDDD")
                                       showLanguageSheet = true
                                   }) {
                                       ProfileMenuItem(
                                           iconName: ImageUtils.ProfileScreen.language,
                                           title: "Languages",
                                           trailingText: "English"
                                       )
                                   }
                                   .buttonStyle(PlainButtonStyle()) // so button looks like normal list row
//                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.language, title: "Languages", trailingText: "English")
                                   .sheet(isPresented: $showLanguageSheet) {
                                              SelectLanguageView()
                                          }
                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                            .padding(.horizontal)
                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.country, title: "Country", trailingText: "Kuwait")
                    }
                    //            .background(Color.white)
                    .cornerRadius(10)
                    //            .padding(.horizontal, w * 0.04)
                    //            .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
                    
                    // Others Section
                    Text("Others")
                        .font(TextStyle.Medium24.font)
                        .foregroundColor(AppColors.primary)
                        .bold()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, w * 0.04)
                        .padding(.top, 10)
                    
                    VStack(spacing: 0) {
                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.tc, title: "Terms & Conditions")
                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                            .padding(.horizontal)
                        ProfileMenuItem(iconName:ImageUtils.ProfileScreen.privacypolicy, title: "Privacy policies")
                        DottedDivider(color: Color.gray.opacity(0.5), dashWidth: 3, dashSpacing: 4, height: 1)
                            .padding(.horizontal)
                        ProfileMenuItem(iconName: ImageUtils.ProfileScreen.faq, title: "FAQ’s")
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
        }.navigationBarHidden(true)  // if you want to hide default nav bar

    }
}


struct SelectLanguageView: View {
    @Environment(\.dismiss) private var dismiss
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
                return ImageUtils.CountryFlag.Kwuait_flag // Add this asset in your project
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Header with title and close button
            HStack {
                Text("Select Language")
                    .font(.system(size: w * 0.07, weight: .bold))
                    .foregroundColor(Color("CustomBrown")) // Use your brown color here
                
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
                                .frame(width: 30, height: 20)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                            
                            Text(language.rawValue)
                                .font(.system(size: w * 0.045))
                                .foregroundColor(.primary)
                            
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
                dismiss()
            }
            
//            Button(action: {
//                // Handle continue action here
//                print("Selected language: \(selectedLanguage.rawValue)")
//                dismiss()
//            }) {
//                Text("Continue")
//                    .font(.system(size: w * 0.05, weight: .bold))
//                    .foregroundColor(.white)
//                    .frame(maxWidth: .infinity)
//                    .padding()
//                    .background(Color("CustomBrown"))
//                    .cornerRadius(15)
//                    .padding(.horizontal)
//            }
//            .padding(.bottom, 20)
        }
        .presentationDetents([.fraction(0.45)]) // iOS 16+ sheet height control
        .background(Color.white)
        .cornerRadius(25)
        .padding()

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
            
            Text(title)
                .font(TextStyle.small14.font)
                .fontWeight(TextStyle.small14.weight)
                .foregroundColor(.black)
            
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
#Preview
{
    userProfile()
}

