//
//  HeaderView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//

import SwiftUI

struct HeaderView: View {
    let width = UIScreen.main.bounds.width
    var title:String?
    var body: some View {
        ZStack {
            MyMontserratText(
                text: title ?? "Sora Store",
                fontSize: width * 0.043,
                fontWeight: .bold,
                textAlign: .center
            )
            

            HStack {
                BackButton().padding(.leading, 12)
                Spacer()
            }
        }
        .frame(height: width * 0.16)
    }
}

struct HeaderTitleView: View {
    let width = UIScreen.main.bounds.width
    var title:String?
    var body: some View {
        VStack {
            MyMontserratText(
                text: title ?? "Sora Store",
                fontSize: width * 0.043,
                fontWeight: .bold,
                textAlign: .center
            )
        }
        .frame(height: width * 0.16)
        //.frame(width: width)
       // .background(Color.red)
           

    }
}

struct HeaderView_Previews: PreviewProvider {
    static var previews: some View {
        CartView(fromWare: "red", selectedTab: .constant(0))
    }
}
