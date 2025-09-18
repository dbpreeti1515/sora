//
//  ZoomableImageViewSingle.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 03/09/25.
//

import SwiftUI
import SDWebImageSwiftUI

struct ZoomableImageView: View {
    var animation: Namespace.ID
    @Binding var isZoomedIn: Bool
    @State private var isScrollingView = true
    
    let images: [String]?
    @Binding var currentPage: Int
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var isImageZoomed = true
    var body: some View {
        GeometryReader { geometry in
            
            VStack {
                if let images = images, !images.isEmpty {
                    
                    VStack {
                        // Close Button
                        HStack {
                            Spacer()
                            Button {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isZoomedIn = false
                                }
                            } label: {
                                Image("imgCancel")
                                    .padding(geometry.size.width * 0.03)
                                    .background(AppColors.textFieldBgColor)
                                    .frame(width: geometry.size.width * 0.1067,
                                           height: geometry.size.width * 0.1067)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Zoomable Images in TabView
                        TabView(selection: $currentPage) {
                            ForEach(Array(images.enumerated()), id: \.element) { index, url in
                                ZoomableImageViewSingle(imageURL: url, currentPage: $currentPage)
                                    .tag(index)
                                   // .matchedGeometryEffect(id: "\(url)", in: animation)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode:images.count == 1 ? .never : .always))
                        .matchedGeometryEffect(id: "image", in: animation)
                        .frame(height: geometry.size.height - 70)
                        .scrollDisabled(isImageZoomed)
                        .indexViewStyle(.page(backgroundDisplayMode: .always))
                        .onAppear {
                            UIPageControl.appearance().currentPageIndicatorTintColor = .brown
                            UIPageControl.appearance().pageIndicatorTintColor = .systemGray
                        }
                        
                        
                        Spacer()
                    }
                    
                }
            }
            .background(.ultraThinMaterial)
            .frame(height: h)
            
        }
    }
}


struct ZoomableImageViewSingle: View {
    let imageURL: String
    @Binding var currentPage: Int
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    var body: some View {
        GeometryReader { geo in
            WebImage(url: URL(string:imageURL),
                     options: [.highPriority, .retryFailed]) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: scale > 1 ? .fill : .fit)
                    .scaleEffect(scale)
                    .offset(offset)
                // ✅ Gestures go on image instead of TabView
                // Add this to your WebImage gestures
                    .onTapGesture(count: 2) {
                        withAnimation(.spring()) {
                            if scale == 1.0 {
                                scale = 2.0 // Or a predefined zoom level
                            } else {
                                scale = 1.0
                            }
                            lastScale = scale
                            offset = .zero
                            lastOffset = .zero
                        }
                    }
                    .gesture(
                        SimultaneousGesture(
                            // Pinch-to-zoom
                            MagnificationGesture()
                                .onChanged { value in
                                    let delta = value / lastScale
                                    lastScale = value
                                    var newScale = scale * delta
                                    newScale = min(max(newScale, 1), 4)
                                    scale = newScale
                                }
                                .onEnded { _ in
                                    lastScale = 1
                                },
                            // Only allow drag when zoomed
                            scale > 1 ?  DragGesture()
                                .onChanged { value in
                                    guard scale > 1 else { return }
                                    
                                    // Detect layout direction
                                    let isRTL = localizationManager.currentLanguage == "ar"
                                    let directionMultiplier: CGFloat = isRTL ? -1 : 1
                                    
                                    offset = CGSize(
                                        width: lastOffset.width + value.translation.width * directionMultiplier,
                                        height: lastOffset.height + value.translation.height
                                    )
                                }
                                .onEnded { _ in
                                    guard scale > 1 else { return }
                                    withAnimation {
                                        offset = boundedOffset(for: offset, in: geo.size)
                                        lastOffset = offset
                                    }
                                } : nil
                        )
                    )
                
                
            } placeholder: {
                Image("placeholder_image")
                    .resizable()
                    .scaledToFit()
                    .padding(10)
            }
            
            .indicator(.activity)
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .frame(width: geo.size.width,
                   height: geo.size.height)
            
        }
        .onChange(of: currentPage) { oldValue, newValue in
        .onChange(of: currentPage) { oldValue in
            withAnimation(.spring()) {
                scale = 1.0
                lastScale = 1.0
                offset = .zero
                lastOffset = .zero
            }
        }
        //        .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
        //        .environmentObject(localizationManager)
        
        
    }
    
    
    
    private func boundedOffset(for offset: CGSize, in size: CGSize) -> CGSize {
        let maxX = (scale - 1) * size.width / 2
        let maxY = (scale - 1) * size.height / 2
        
        let newX = min(max(offset.width, -maxX), maxX)
        let newY = min(max(offset.height, -maxY), maxY)
        
        return CGSize(width: newX, height: newY)
    }
}
