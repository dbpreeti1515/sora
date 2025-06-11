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
    
    
    var body: some View {
        VStack(spacing: 0) {
            TextField(placeholder, text: $selectedItem)
                .frame(height: width * 0.08)
                .disabled(true)
                .font(.custom("Montserrat", size:  width * 0.04))
                .padding()
                .background(AppColors.secondary.opacity(0.09))
                .overlay(
                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        selectedItem.isEmpty ? Color.clear : AppColors.secondary,
                                        lineWidth: selectedItem.isEmpty ? 0 : 1
                                    )
                                    .animation(.easeInOut(duration: 0.25), value: selectedItem)
                )
                .cornerRadius(12)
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
                        Divider()
                    }
                }
                .background(Color.white)
                .cornerRadius(10)
                .shadow(radius: 0)
                .padding(.top, 5)
            }
            
            
        }
       
    }
}

