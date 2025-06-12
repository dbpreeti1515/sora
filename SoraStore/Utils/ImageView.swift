//
//  ImageViewLoad.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI
struct ImageView: View {
    let urlString: String

    var body: some View {
        AsyncImage(url: URL(string: urlString)) { phase in
            switch phase {
            case .empty:
                // Show shimmer effect while loading
                ShimmerView(height: .infinity,width: .infinity)
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Color.gray.opacity(0.5)  // Show a gray color if the image fails to load
            @unknown default:
                EmptyView()
            }
        }
    }
}


//struct ImageView: View {
//    let urlString: String
//
//    var body: some View {
//        AsyncImage(url: URL(string: urlString)) { phase in
//            switch phase {
//            case .empty:
//                Color.random.opacity(0.5)
//            case .success(let image):
//                image
//                    .resizable()
//                    .scaledToFill()
//            case .failure:
//                Color.random.opacity(0.5)
//            @unknown default:
//                EmptyView()
//            }
//        }
//    }
//}
