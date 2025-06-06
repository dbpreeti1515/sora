//
//  reusableComponent.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 05/06/25.
//
import SwiftUI
struct HeadingWithSeeAll: View {
    let headingText: String
    let seeAllAction: () -> Void
    
    var body: some View {
        HStack {
            // Heading Text ("New Arrival")
            MyMontserratText(
                text: headingText,
                fontSize: UIScreen.main.bounds.width * 0.048, // Directly using the value
                fontWeight: .black
            )
            
            Spacer()
            
            // See All Button with Action
            Button(action: seeAllAction) {
                MyMontserratText(
                    text: TextUtils.HomeViewText.seeAll,
                    fontSize: UIScreen.main.bounds.width * 0.027, // Directly using the value
                    color: .gray,
                    fontWeight: .bold
                )
            }
        }
        .padding(.horizontal, UIScreen.main.bounds.width * 0.045) // Horizontal padding based on screen width
    }
}

/// banner view
///
/// import SwiftUI

import SwiftUI

struct BannerView: View {
    var banner: Banner
    var geometry: GeometryProxy

    var body: some View {
        ZStack {
            // Background Image
            Image(banner.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .cornerRadius(10)
                .clipShape(Rectangle())

            // Content Layer (Text and Button)
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(banner.title)
                        .font(TextStyle.Small12.font)
                        .fontWeight(TextStyle.Small15.weight)
                        .foregroundColor(Color.black)
                        .padding(.trailing, geometry.size.height * 1)
                        .padding(.top, geometry.size.height * 0.15)
                        .multilineTextAlignment(.leading)
                        .padding(.leading, geometry.size.width * 0.05)

                    Text(banner.subtitle)
                        .font(.system(size: 10))
                        .foregroundColor(.black)
                        .padding(.top, geometry.size.height * 0.0)
                        .padding(.trailing, geometry.size.height * 1)
                        .padding(.leading, geometry.size.width * 0.05)

                    Button(action: {
                        // Open the URL when the button is clicked
                        if let url = URL(string: banner.buttonActionURL) {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        Text(banner.buttonText)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 8)
                            .background(Color.black)
                            .cornerRadius(35)
                    }
                    .padding(.top, 5)
                    .padding(.leading, geometry.size.width * 0.05)
                    Spacer()
                }
            }
        }
    }
}

