
import SwiftUI
import Combine

struct PhoneNumberView: View {
    @State var presentSheet = false
    @Binding var countryCode : String
    @State var countryFlag : String = "🇰🇼"
    @State var countryPattern : String = "### ### ####"
    @State var countryLimit : Int = 17
    var fieldType: FieldType
    @Binding var mobPhoneNumber: String
    @State private var searchCountry: String = ""
    @Environment(\.colorScheme) var colorScheme
    @FocusState private var keyIsFocused: Bool
    let width = UIScreen.main.bounds.width
    let counrties: [CPData] = Bundle.main.decode("CountryNumbers.json")
    
    @Binding var validationMessage: String
    @Binding var validationField: FieldType
    //var validationRule: ((String) -> (Bool, String))? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 12) {
                        
                        HStack {
                            Button(action: {
                                presentSheet = true
                                keyIsFocused = false
                            } ){
                                HStack {
                                    Text("\(countryFlag)")
                                        .padding(.leading, 12)
                                        .foregroundColor(foregroundColor)
                                    MyMontserratText(text: "\(countryCode)", fontSize: width * 0.0375, color: AppColors.threeText, fontWeight: .medium)
                                }
                            }
                            .frame(height: width * 0.16)
                          
                            
                            Button {
                                presentSheet = true
                                keyIsFocused = false
                            } label: {
                                
                                Image(systemName: "chevron.down")
                                    .padding(.trailing, 12)
                                    .foregroundColor(AppColors.discountColor)
                            }
                           
                        }
                        .background(AppColors.textFieldBgColor) // Use custom primary gray background color
                        .cornerRadius(12)
                        .font(.system(size: 16))
                        .frame(height: width * 0.16)
                        .overlay(
                            RoundedRectangle(cornerRadius: width * 0.053)
                                .stroke(validationField == fieldType ? Color.red : (countryCode.isEmpty ? Color.clear : AppColors.secondary), lineWidth: validationField == fieldType ? 1 : (countryCode.isEmpty ? 0 : 1))
                        )
                        .animation(.easeInOut(duration: 0.2), value: countryCode)
                        
                        
                        Group {
                            TextField(text: $mobPhoneNumber) {
                               MyMontserratText(text: "phoneNumber", fontSize: width * 0.0375, color: AppColors.placeholderColor, fontWeight: .medium)
                            }
                                .keyboardType(.numbersAndPunctuation)
                                .focused($keyIsFocused)
                                .onReceive(Just(mobPhoneNumber)) { _ in
                                    applyPatternOnNumbers(&mobPhoneNumber, pattern: countryPattern, replacementCharacter: "#")
                                }
                                .padding(.horizontal, 16) // <-- Padding inside the field
                                .frame(height: width * 0.16)
                        }
                        .background(AppColors.textFieldBgColor)
                        .cornerRadius(width * 0.053)
                        .overlay(
                            RoundedRectangle(cornerRadius: width * 0.053)
                                .stroke(validationField == fieldType ? Color.red : (mobPhoneNumber.isEmpty ? Color.clear : AppColors.secondary), lineWidth: validationField == fieldType ? 1 : (mobPhoneNumber.isEmpty ? 0 : 1))
                        )
                       
                        .animation(.easeInOut(duration: 0.2), value: mobPhoneNumber)
                    
                   
                            
                    }
                    
                    if validationField == fieldType {
                        MyMontserratText(text: validationMessage, fontSize: width * 0.03, color: .red, fontWeight: .medium)
                            .padding(.leading, 12)
                    }
                    
                }
                .onAppear(perform: {
                    if countryCode != "" {
                        let country =  counrties.filter { $0.dial_code.contains(countryCode) }
                        countryFlag = country.first?.flag ?? ""
                        countryCode = country.first?.dial_code ?? ""
                        countryPattern =  country.first?.pattern ?? ""
                        self.countryLimit = country.first?.limit ?? 0
                    }
                })
            
            .onTapGesture {
                hideKeyboard()
            }
            .frame(height: width * 0.16)
            .fullScreenCover(isPresented: $presentSheet) {
                NavigationView {
                    List(filteredResorts) { country in
                        HStack {
                            Text(country.flag)
                            Text(country.name)
                                .font(.body)
                            Spacer()
                            Text(country.dial_code)
                                .foregroundColor(.secondary)
                        }
                        .onTapGesture {
                            self.countryFlag = country.flag
                            self.countryCode = country.dial_code
                            self.countryPattern = country.pattern
                            self.countryLimit = country.limit
                            presentSheet = false
                            searchCountry = ""
                        }
                    }
                    .listStyle(.plain)
                    .searchable(text: $searchCountry, prompt: "Search...")
                    .navigationTitle("Select Country")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") {
                                presentSheet = false
                            }
                        }
                    }
                }
            }
        
        .ignoresSafeArea(.keyboard)
    }
    
    var filteredResorts: [CPData] {
        if searchCountry.isEmpty {
            return counrties
        } else {
            return counrties.filter { $0.name.contains(searchCountry) }
        }
    }
    
    var foregroundColor: Color {
        if colorScheme == .dark {
            return Color(.white)
        } else {
            return Color(.black)
        }
    }
    
    var backgroundColor: Color {
        if colorScheme == .dark {
            return Color(.systemGray5)
        } else {
            return Color(.systemGray6)
        }
    }
    
    func applyPatternOnNumbers(_ stringvar: inout String, pattern: String, replacementCharacter: Character) {
        var pureNumber = stringvar.replacingOccurrences( of: "[^0-9]", with: "", options: .regularExpression)
        for index in 0 ..< pattern.count {
            guard index < pureNumber.count else {
                stringvar = pureNumber
                return
            }
            let stringIndex = String.Index(utf16Offset: index, in: pattern)
            let patternCharacter = pattern[stringIndex]
            guard patternCharacter != replacementCharacter else { continue }
            pureNumber.insert(patternCharacter, at: stringIndex)
        }
        stringvar = pureNumber
    }
}

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
            
            ZStack(alignment: alignment) {
                placeholder().opacity(shouldShow ? 1 : 0)
                self
            }
        }
}
extension View {
    func hideKeyboard() {
        let resign = #selector(UIResponder.resignFirstResponder)
        UIApplication.shared.sendAction(resign, to: nil, from: nil, for: nil)
    }
}
extension View {
    func disableWithOpacity(_ condition: Bool) -> some View {
        self
            .disabled(condition)
            .opacity(condition ? 0.6 : 1)
    }
}

//struct PhoneNumberView_Previews: PreviewProvider {
//    @State  var phoneNumber: String = ""
//    static var previews: some View {
//        PhoneNumberView(countryCode: "+1", countryFlag: "🇺🇸", countryPattern: "### ### ####", countryLimit: 17, mobPhoneNumber: $phoneNumber)
//    }
//}
