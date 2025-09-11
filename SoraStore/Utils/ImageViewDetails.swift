//
//  ImageViewDetails.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 04/09/25.
//

import SwiftUI
import SDWebImageSwiftUI
import SDWebImage

/// A custom image view that loads images from a URL, caches them, and displays a shimmer effect while loading.
struct ImageViewDetails: View {
    let urlString: String
    var placeholderImage: String? = "placeholder_image"
   
    let imageLoadingContext: [SDWebImageContextOption: Any] = [
        .imageScaleFactor: UIScreen.main.scale,
        .storeCacheType: SDImageCacheType.memory.rawValue,
        //.imageThumbnailPixelSize : CGSize(width: 200, height: 200)
    ]
    @State private var aspectRatio: CGFloat? = nil
    @State private var imageOpacity: Double = 0.0
    
    var body: some View {
        WebImage(url: URL(string: urlString),
                 options: [.highPriority, .retryFailed],
                 context: imageLoadingContext) { image in
            image
                .resizable()
                .scaledToFit()
                .opacity(imageOpacity)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        imageOpacity = 1.0
                    }
                }
            
        }
        
        placeholder: {
            Image("placeholder_image")
                .resizable()
                .scaledToFit()
                .padding(10)
        }
        //.transition(.fade(duration: 0.25))
        .transition(.opacity)
        .scaledToFill()
   
    }

}
