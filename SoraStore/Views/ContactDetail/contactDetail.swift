import SwiftUI
struct Country: Identifiable, Hashable {
    var id: Int
    var name: String
    var code: String
    let expectedDigits: Int
}
struct ContactDetailsView: View {
    @State private var name: String = ""
    @State private var phoneNumber: String = ""
    @State private var address1: String = ""
    @State private var address2: String = ""

    //    @State private var selectedCountry: String = "Select Country"
    @State private var zipCode: String = ""
    @State private var city: String = ""
    //    @State private var selectedState: String = "Select State"
    @State private var selecteCountry: String = "Select Country"
    
    let counrties: [CPData] = Bundle.main.decode("CountryNumbers.json")
    @Environment(\.presentationMode) var presentationMode
    //    let countries = ["Select Country", "Germany", "USA", "Canada", "India"]
    let states = ["Select State", "California", "New York", "Texas", "Florida"]
    //    @State private var selectedCountry = Country(id: 1, name: "United States", code: "+1")
    
    @State private var selectedCountry: CountryStateData? = nil
    //        @State private var selectedState: String = ""
    
    @State private var selectedOption: DropdownOption? = nil
    @State private var selectedState: DropdownOption? = nil
    //    @State private var selectedState: DropdownOption? = nil
    @State private var navigateToSuccessfull = false
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                VStack {
                    // Header
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(ImageUtils.ProductViewImage.leftArrow)
                                .resizable() // Make image scalable
                                .scaledToFit() // Maintain aspect ratio
                                .frame(width: geometry.size.width * 0.07, height: geometry.size.height * 0.04) // Smaller image size
                                .padding(5) // Padding around the image
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("Contact Details")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        Spacer()
                    }
                    .padding(.top, 20)
                    .padding(.horizontal)
                    
                    // Form Section
                    ScrollView {
                        VStack(spacing: 15) {
                            
                            CustomProfileTextField(placeholder: "Leslie Alexander", text: $name)
                           // PhoneNumberView()
                            //                            .frame(height: 10/*0*/)
                            //                            .background(Color.black)
                            
                            CustomProfileTextField(placeholder: "Address 1", text: $address1)
                            
                            
                            CustomProfileTextField(placeholder: "Address 2", text: $address2)
                            
                            // Name
                            
                            DropdownView(
                                selectedOption: $selectedState,
                                options: [
                                    DropdownOption(name: "Kuwait"),
                                    
                                ],
                                label: "Select Country",
                                optionDisplay: { $0.name }
                            )
                            
                            
                            //                        CustomDropdown(placeholder: "Select Country", selectedItem: .constant(""), options: ["USA", "Canada", "UK", "Australia", "India"])
                            
                            
                            
                            // Zip Code
                            CustomProfileTextField(placeholder: "Enter Zip Code", text: $zipCode)
                                .keyboardType(.numberPad)
                            
                            // City
                            CustomProfileTextField(placeholder: "Enter City", text: $city)
                            DropdownView(
                                selectedOption: $selectedOption,
                                options: [
                                    DropdownOption(name: "Al Ahmadi"),
                                    DropdownOption(name: "Al Asimah"),
                                    DropdownOption(name: "Al Farwaniyah"),
                                    DropdownOption(name: "Al Jahra"),
                                    DropdownOption(name: "Hawalli"),
                                    DropdownOption(name: "Mubarak Al-Kabeer")
                                ],
                                label: "Select State",
                                optionDisplay: { $0.name }
                            )
                            
                            
                            // Continue Button
                            Button(action: {
                                // Continue action
                                navigateToSuccessfull = true
                                print("Form Submitted")
                            }) {
                                Text("Continue")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(AppColors.primary)
                                    .cornerRadius(20)
                                    .padding(.top, 20)
                            }
                        }
                        .padding(.top, 20)
                        .background(
//                            NavigationLink(destination: PaymentSuccessView(, selectedTab: <#Binding<Int>#>), isActive: $navigateToSuccessfull) {
//                                EmptyView()
//                            }
//                                .hidden()
                        )
                        //                .cornerRadius(20)
                    }
                    .padding(.horizontal)
                }
                
                .navigationBarHidden(true)

            }
        }
    }
}



struct ContactDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        ContactDetailsView()
    }
}
