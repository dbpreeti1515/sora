//
//  DropdownPicker.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//

import SwiftUI

struct DropdownTextField: View {
    @Binding var selectedItem: String
    var placeholder: String
    var options: [String]
    
    @State private var showOptions = false
    let width = UIScreen.main.bounds.width
    @Binding var validationMessage: String
    @Binding var validationField: FieldType
    var fieldType: FieldType
    
    var body: some View {
        VStack(alignment: .leading,spacing: 0) {
            TextField(text: $selectedItem) {
               MyMontserratText(text: placeholder, fontSize: width * 0.0375, color: AppColors.placeholderColor, fontWeight: .medium)
             }
            
                .frame(height: width * 0.08)
                .disabled(true)
                .font(.custom("Montserrat", size:  width * 0.04))
                .padding()
                .background(AppColors.textFieldBgColor)
                .cornerRadius(width * 0.053)
                .fontWeight(.medium)
                .overlay(
                    RoundedRectangle(cornerRadius: width * 0.053)
                        .stroke(validationField == fieldType ? Color.red : (selectedItem.isEmpty ? Color.clear : AppColors.secondary), lineWidth: validationField == fieldType ? 1 : (selectedItem.isEmpty ? 0 : 1))
                    .animation(.easeInOut(duration: 0.25), value: selectedItem)
                )
                .overlay(
                    HStack {
                        Spacer()
                        Image(systemName: showOptions ? "chevron.up" : "chevron.down")
                            .foregroundColor(.gray)
                            .padding(.trailing, 12)
                    }
                )
                .onTapGesture {
                    withAnimation {
                        showOptions.toggle()
                    }
                }
            
            if showOptions {
                VStack(spacing: 0) {
                    ForEach(options, id: \.self) { option in
                        Button(action: {
                            selectedItem = option
                            showOptions = false
                        }) {
                            HStack {
                                Text(option)
                                    .foregroundColor(.black)
                                Spacer()
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal)
                            .background(Color.white)
                        }
                        Divider().foregroundStyle(AppColors.cartBorderColor)
                    }
                }
                .background(Color.white)
                .cornerRadius(10)
                .shadow(radius: 0)
                .padding(.top, 5)
            }
            
            if validationField == fieldType {
                MyMontserratText(text: validationMessage, fontSize: width * 0.03, color: .red, fontWeight: .medium)
                    .padding(.leading, 12)
            }
            
        }
       
    }
}

