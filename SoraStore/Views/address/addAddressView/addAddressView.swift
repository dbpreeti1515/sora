////
////  addAddressView.swift
////  SoraStore
////
////  Created by Trilok Shivhare on 26/05/25.
////
//
//import SwiftUI
//
//import SwiftUI
//
//struct AddNewAddressView: View {
//    @State private var name: String = ""
//    @State private var phoneNumber: String = ""
//    @State private var address1: String = ""
//    @State private var address2: String = ""
//    @State private var zipCode: String = ""
//    @State private var city: String = ""
//    
//    // Dropdown selections
//    @State private var selectedCountry: AddressDropdownOption? = nil
//    @State private var selectedState: AddressDropdownOption? = nil
//    
//    // Sample options for countries and states
//    let countries = [
//        AddressDropdownOption(name: "Germany", flag: "🇩🇪"),
//        AddressDropdownOption(name: "USA", flag: "🇺🇸"),
//        AddressDropdownOption(name: "Canada", flag: "🇨🇦"),
//        AddressDropdownOption(name: "India", flag: "🇮🇳")
//    ]
//    
//    let states = [
//        AddressDropdownOption(name: "California"),
//        AddressDropdownOption(name: "New York"),
//        AddressDropdownOption(name: "Texas"),
//        AddressDropdownOption(name: "Florida")
//    ]
//    
//    @Environment(\.presentationMode) var presentationMode
//    
//    var body: some View {
//        NavigationView {
//            VStack {
//                // Header with back button and title
//                HStack {
//                    Button(action: {
//                        presentationMode.wrappedValue.dismiss()
//                    }) {
//                        Image(systemName: "arrow.left")
//                            .foregroundColor(.black)
//                            .frame(width: 36, height: 36)
//                            .background(Color.gray.opacity(0.2))
//                            .clipShape(Circle())
//                    }
//                    Spacer()
//                    Text("Add New Address")
//                        .font(.headline)
//                        .fontWeight(.bold)
//                    Spacer()
//                    // To keep title centered
//                    Spacer().frame(width: 36)
//                }
//                .padding(.horizontal)
//                .padding(.top, 20)
//                
//                ScrollView {
//                    VStack(spacing: 16) {
//                        // Name Field
//                        CustomRoundedTextField(placeholder: "Leslie Alexander", text: $name)
//                        
//                        // Phone Number with country selector
//                        PhoneNumberField(selectedCountry: $selectedCountry, phoneNumber: $phoneNumber, countries: countries)
//                        
//                        // Address 1 and 2
//                        CustomRoundedTextField(placeholder: "Address 1", text: $address1)
//                        CustomRoundedTextField(placeholder: "Address 2", text: $address2)
//                        
//                        // Country dropdown
////                        DropdownView(selectedOption: $selectedCountry, options: countries, label: "Select Country") { option in
////                            Text(option.flag ?? "") + Text(" ") + Text(option.name)
////                        }
//                        
//                        // Zip Code
//                        CustomRoundedTextField(placeholder: "Enter Zip Code", text: $zipCode)
//                            .keyboardType(.numberPad)
//                        
//                        // City
//                        CustomRoundedTextField(placeholder: "Enter City", text: $city)
//                        
//                        // State dropdown
////                        DropdownView(selectedOption: $selectedState, options: states, label: "Select State") { option in
////                            Text(option.name)
////                        }
//                        
//                        // Save button
//                        Button(action: {
//                            // Save action here
//                            print("Save tapped")
//                        }) {
//                            Text("Save")
//                                .foregroundColor(.white)
//                                .fontWeight(.bold)
//                                .frame(maxWidth: .infinity)
//                                .padding()
//                                .background(Color(red: 138/255, green: 76/255, blue: 61/255)) // brown color
//                                .cornerRadius(12)
//                        }
//                        .padding(.top, 20)
//                    }
//                    .padding()
//                }
//                
//                Spacer()
//            }
//            .navigationBarHidden(true)
//        }
//    }
//}
//
//// MARK: - Custom Rounded TextField
//
//struct CustomRoundedTextField: View {
//    var placeholder: String
//    @Binding var text: String
//    
//    var body: some View {
//        TextField(placeholder, text: $text)
//            .padding()
//            .background(Color.gray.opacity(0.15))
//            .cornerRadius(16)
//            .font(.system(size: 16))
//            .foregroundColor(.black)
//            .overlay(
//                RoundedRectangle(cornerRadius: 16)
//                    .stroke(Color.clear)
//            )
//    }
//}
//
//// MARK: - DropdownOption renamed
//
//struct AddressDropdownOption: Identifiable, Hashable {
//    let id = UUID()
//    let name: String
//    var flag: String? = nil
//}
//
//// MARK: - Dropdown View
//
////struct DropdownView<Content: View>: View {
////    @Binding var selectedOption: AddressDropdownOption?
////    var options: [AddressDropdownOption]
////    var label: String
////    var optionDisplay: (AddressDropdownOption) -> Content
////    
////    @State private var isExpanded = false
////    
////    var body: some View {
////        VStack(spacing: 0) {
////            Button(action: {
////                withAnimation {
////                    isExpanded.toggle()
////                }
////            }) {
////                HStack {
////                    if let selected = selectedOption {
////                        optionDisplay(selected)
////                            .foregroundColor(.black)
////                    } else {
////                        Text(label)
////                            .foregroundColor(Color.gray)
////                    }
////                    Spacer()
////                    Image(systemName: "chevron.down")
////                        .rotationEffect(Angle(degrees: isExpanded ? 180 : 0))
////                        .foregroundColor(.gray)
////                }
////                .padding()
////                .background(Color.gray.opacity(0.15))
////                .cornerRadius(16)
////            }
////            
////            if isExpanded {
////                ScrollView {
////                    VStack(alignment: .leading, spacing: 8) {
////                        ForEach(options) { option in
////                            Button(action: {
////                                selectedOption = option
////                                withAnimation {
////                                    isExpanded = false
////                                }
////                            }) {
////                                optionDisplay(option)
////                                    .foregroundColor(.black)
////                                    .padding(.vertical, 8)
////                                    .padding(.horizontal)
////                            }
////                            Divider()
////                        }
////                    }
////                }
////                .frame(maxHeight: 150)
////                .background(Color.white)
////                .cornerRadius(12)
////                .shadow(radius: 5)
////            }
////        }
////    }
////}
//
//// MARK: - Phone Number Field
//
//struct PhoneNumberField: View {
//    @Binding var selectedCountry: AddressDropdownOption?
//    @Binding var phoneNumber: String
//    
//    var countries: [AddressDropdownOption]
//    @State private var isCountryPickerPresented = false
//    
//    var body: some View {
//        HStack {
//            Button(action: {
//                isCountryPickerPresented.toggle()
//            }) {
//                HStack {
//                    if let selected = selectedCountry {
//                        Text(selected.flag ?? "")
//                        Text(selected.name)
//                            .foregroundColor(.black)
//                    } else {
//                        Text("🇩🇪 Germany")
//                            .foregroundColor(.gray)
//                    }
//                    Image(systemName: "chevron.down")
//                        .foregroundColor(.gray)
//                }
//                .padding(8)
//                .background(Color.gray.opacity(0.15))
//                .cornerRadius(16)
//            }
//            .sheet(isPresented: $isCountryPickerPresented) {
//                CountryPickerView(selectedCountry: $selectedCountry, countries: countries)
//            }
//            
//            Divider()
//                .frame(height: 30)
//            
//            TextField("(308) 555-0121", text: $phoneNumber)
//                .keyboardType(.phonePad)
//                .padding()
//                .background(Color.gray.opacity(0.15))
//                .cornerRadius(16)
//        }
//    }
//}
//
//// MARK: - Country Picker Sheet
//
//struct CountryPickerView: View {
//    @Binding var selectedCountry: AddressDropdownOption?
//    var countries: [AddressDropdownOption]
//    @Environment(\.presentationMode) var presentationMode
//    
//    var body: some View {
//        NavigationView {
//            List(countries, id: \.id) { country in
//                HStack {
//                    Text(country.flag ?? "")
//                    Text(country.name)
//                }
//                .onTapGesture {
//                    selectedCountry = country
//                    presentationMode.wrappedValue.dismiss()
//                }
//            }
//            .navigationTitle("Select Country")
//            .navigationBarItems(trailing: Button("Close") {
//                presentationMode.wrappedValue.dismiss()
//            })
//        }
//    }
//}
//
//// MARK: - Preview
//
//struct AddNewAddressView_Previews: PreviewProvider {
//    static var previews: some View {
//        AddNewAddressView()
//    }
//}
