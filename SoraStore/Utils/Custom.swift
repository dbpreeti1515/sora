import SwiftUI
struct AppColorsDropdown {
    static let primaryGray = Color.gray.opacity(0.1)
    static let textGray = Color.black
}
struct CustomAppBar: View {
    var logoImage: String
    var notificationAction: () -> Void
    var searchAction: () -> Void
    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width
    
    var body: some View {
        HStack {
            // Logo
            Image(logoImage)
                .resizable()
               
                .frame(width: screenWidth * 0.2056,height: screenWidth * 0.096 )
//                .padding()
            // Set a smaller height for the logo
            
            Spacer() // To push elements apart
            // Search Icon
//            Button(action: searchAction) {
//                Image(systemName: "magnifyingglass")
//                    .font(.title2)
//                    .foregroundColor(.black)
//                    .padding(10)// Adjust padding to reduce size
//                    .background(AppColors.primaryLight)
//                    .clipShape(Circle())
//                     
//            }
        }
        //.padding(.top, 3) // Adjust top padding to reduce the height of the app bar
        .padding(.vertical, screenWidth * 0.0348)
        .background(Color.white)
        // Add shadow for better appearance
    }
}

struct CustomAppBar_Previews: PreviewProvider {
    static var previews: some View {
        CustomAppBar(
            logoImage: "logo", // Pass the logo image name
            notificationAction: {
                print("Notification icon clicked")
            },
            searchAction: {
                print("Search icon clicked")
            }
        )
        .previewLayout(.sizeThatFits)
    }
}
struct CustomTextField: View {
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var icon: Image? = nil   // Optional icon
    
    var body: some View {
        HStack {
            if let icon = icon {
                icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(Color.black)
//                    .foregroundColor(AppColorsDropdown.textGray)
                    .padding(.leading, 15)
            }
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .padding()
                    .foregroundColor(AppColorsDropdown.textGray)
            } else {
                TextField(placeholder, text: $text)
                    .font(TextStyle.small14.font)
                    .foregroundColor(Color.black)
                    .padding()
//                    .foregroundColor(AppColorsDropdown.textGray)
            }
        }
        .background(AppColorsDropdown.primaryGray)
        .cornerRadius(25)
        .font(.system(size: 30))
    }
}

    

struct DropdownOption: Identifiable, Hashable {
    let id = UUID() // Conform to Identifiable
    let name: String
    
    // Optionally, implement Hashable if you need custom behavior
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
}

struct DropdownView<T: Hashable & Identifiable>: View {
    @Binding var selectedOption: T?
    let options: [T]
    let label: String
    let optionDisplay: (T) -> String
    
    @State private var showOptions = false
    
    var body: some View {
        VStack {
            HStack {
                Text(selectedOption == nil ? label : optionDisplay(selectedOption!)) // Show hint if no option is selected
                    .foregroundColor(selectedOption == nil ? .gray : .primary)
//                    .padding(.leading)
                
                Spacer()
                
                Image(systemName: "chevron.down")
//                    .foregroundColor(.gray)
                    .padding(.trailing, 15)
                    .rotationEffect(.init(degrees: showOptions ? 180 : 0)) // Rotate chevron when dropdown is open
            }
            .frame(height: 25)
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            .font(.system(size: 16))
//            .foregroundColor(.gray)
            .shadow(radius: 2)
            .onTapGesture {
                withAnimation(.spring()) {
                    showOptions.toggle() // Toggle dropdown visibility
                }
            }
            
            if showOptions {
                VStack {
                    ForEach(options) { option in
                        HStack {
                            Text(optionDisplay(option))
//                                .foregroundColor(selectedOption == option ? .blue : .black) // Highlight selected option
                            Spacer()
                            if selectedOption == option {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue) // Show checkmark on selected option
                            }
                        }
                        .padding(15)
                        .background(selectedOption == option ? Color.blue.opacity(0.1) : Color.clear) // Highlight selected item
                        .onTapGesture {
                            selectedOption = option // Update selected option
                            withAnimation(.spring()) {
                                showOptions.toggle() // Close dropdown on selection
                            }
                        }
                    }
                }
                .background(Color.white)
                .cornerRadius(8)
                .shadow(radius: 2)
            }
        }
//        .padding(.horizontal, 15)
    }
}


struct CountryPickerView: View {
    @Binding var selectedCountry: String
    @State private var presentSheet = false
    @State private var searchCountry: String = ""
    @State private var showOptions = false
    // Assuming you have a CPData model that contains a country name
    let countries: [CPData] = Bundle.main.decode("CountryNumbers.json") // Your country data

    var body: some View {
        VStack {
            HStack {
                // Country Picker Button
                Button(action: {
                    presentSheet = true
                }) {
                    Text(selectedCountry.isEmpty ? "Select Country" : selectedCountry)
//                        .padding(.leading, 15)
                        .foregroundColor(AppColorsDropdown.textGray)
                        .frame(minWidth: 80, minHeight: 47)
//                        .background(AppColorsDropdown.primaryGray)
                        .cornerRadius(12)
                }
                Spacer()
                
                // Down Arrow Button for opening picker
                Button(action: {
                    presentSheet = true
                }) {
                    Image(systemName: "chevron.down")
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                }
            }
            .frame(height: 25)
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            .font(.system(size: 16))
//            .foregroundColor(.gray)
            .shadow(radius: 2)
            .onTapGesture {
                withAnimation(.spring()) {
                    showOptions.toggle() // Toggle dropdown visibility
                }
            }

            // Country Picker Sheet
            .sheet(isPresented: $presentSheet) {
                NavigationView {
                    List(filteredCountries) { country in
                        HStack {
                            Text(country.name) // Display only the country name
                                .font(.body)
                            Spacer()
                        }
                        .onTapGesture {
                            self.selectedCountry = country.name
                            presentSheet = false
                            searchCountry = ""
                        }
                    }
                    .listStyle(.plain)
                    .searchable(text: $searchCountry, prompt: "Search for a country")
                }
                .presentationDetents([.medium, .large])
            }
        }
//        .padding(.horizontal)
    }
    
    var filteredCountries: [CPData] {
        if searchCountry.isEmpty {
            return countries
        } else {
            return countries.filter { $0.name.contains(searchCountry) }
        }
    }
    
//    var foregroundColor: Color {
//        return colorScheme == .dark ? Color.white : Color.black
//    }
}
struct CustomProfileTextField: View {
    var icon: Image? = nil   // Optional icon
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            if let icon = icon {
                icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 35, height: 30)
                    .foregroundColor(.white)
            } else {
                // Placeholder to keep space consistent when no icon
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: 0, height: 30)
            }
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .medium))
            } else {
                TextField(placeholder, text: $text)
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .medium))
            }
            
            Spacer()
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .background(Color(.systemGray6))
        .cornerRadius(25)
    }
}
struct DropdownViewProfile<T: Hashable & Identifiable>: View {
    @Binding var selectedOption: T?
    let options: [T]
    let label: String
    let optionDisplay: (T) -> String
    var icon: Image? = nil   // Optional icon to match textfield style
    
    @State private var showOptions = false
    
    var body: some View {
        VStack(spacing: 5) {
            // Dropdown label view styled like your textfield
            HStack(spacing: 12) {
                if let icon = icon {
                    icon
                        .resizable()
                        .scaledToFit()
                        .frame(width: 35, height: 30)
                        .foregroundColor(.white)
                } else {
                    Rectangle()
                        .fill(Color.clear)
                        .frame(width: 0, height: 30)
                }
                
                Text(selectedOption == nil ? label : optionDisplay(selectedOption!))
                    .foregroundColor(selectedOption == nil ? .gray : .black)
                    .font(.system(size: 16, weight: .medium))
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .padding(.trailing, 8)
                    .rotationEffect(.degrees(showOptions ? 180 : 0))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 16)
            .background(Color(.systemGray6))
            .cornerRadius(25)
            .onTapGesture {
                withAnimation(.spring()) {
                    showOptions.toggle()
                }
            }
            
            // Dropdown list
            if showOptions {
                VStack(spacing: 0) {
                    ForEach(options) { option in
                        HStack {
                            Text(optionDisplay(option))
                                .foregroundColor(selectedOption == option ? .blue : .black)
                            Spacer()
                            if selectedOption == option {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .background(selectedOption == option ? Color.blue.opacity(0.1) : Color.clear)
                        .onTapGesture {
                            selectedOption = option
                            withAnimation(.spring()) {
                                showOptions = false
                            }
                        }
                    }
                }
                .background(Color.white)
                .cornerRadius(12)
                .shadow(radius: 2)
            }
        }
    }
}
struct StateOptionItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
}


struct TermsCheckboxView: View {
    @Binding var agreed: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Toggle("", isOn: $agreed)
                .toggleStyle(CheckboxToggleStyle())
                .labelsHidden()
            
            // Text with mixed styles and tappable links (if needed)
            
            (Text("I agree to the ")
                .font(TextStyle.small14.font)
                + Text("Terms & Conditions")
                .font(TextStyle.small14.font)
                    .bold()
                    .underline()
                    .foregroundColor(.black)
                + Text(" and ")
                + Text(" Privacy Policy")
                    .bold()
                    .underline()
                    .foregroundColor(.black))
            .font(TextStyle.small14.font)
                .foregroundColor(.black)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal,10)
        .padding(.vertical,15)
    }
}

// Checkbox style to mimic a box instead of the default toggle switch
struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: { configuration.isOn.toggle() }) {
            Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                .foregroundColor(configuration.isOn ? AppColors.primary : .gray)
                .font(.system(size: 20))
        }
        .buttonStyle(PlainButtonStyle())
    }
}


//struct TermsCheckboxView_Previews: PreviewProvider {
//    static var previews: some View {
//        TermsCheckboxView()
//    }
//}

#Preview {
    HomeView(selectedTab: .constant(0))
}
