//
//  ErrorMessageView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//


import SwiftUI

struct ErrorMessageView: View {
    let message: String
    let w = UIScreen.main.bounds.size.width
    
    var body: some View {
        
        VStack {
            MyMontserratText(text: message,color: AppColors.primary, fontWeight: .bold , textAlign: .center)
        }.padding()
       
    }
}


#Preview {
    ErrorMessageView(message: "Hellofsfjsgf jskgfsjfgsjfsgfjhfgsghkfskhjf jfsg fjsg fjsf gsdj gsjfdgs af fds dsj")
}
