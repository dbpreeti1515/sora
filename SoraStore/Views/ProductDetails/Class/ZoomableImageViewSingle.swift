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
    @State private var isImageZoomed = false  // Start as false to enable scrolling initially
    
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
                                ZoomableImageViewSingle(
                                    imageURL: url,
                                    currentPage: $currentPage,
                                    animation: animation,
                                    index: index,
                                    onZoomedChange: { idx, zoomed in
                                        if idx == currentPage {
                                            withAnimation(.easeInOut(duration: 0.1)) {
                                                isImageZoomed = zoomed
                                            }
                                        }
                                    }
                                )
                                .tag(index)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: images.count == 1 ? .never : .always))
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
            .frame(height: geometry.size.height)
            .onChange(of: currentPage) { _, _ in
                isImageZoomed = false
            }
        }
    }
}

struct ZoomableImageViewSingle: View {
    let imageURL: String
    @Binding var currentPage: Int
    var animation: Namespace.ID
    let index: Int
    let onZoomedChange: (Int, Bool) -> Void
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    var body: some View {
        GeometryReader { geo in
            WebImage(url: URL(string: imageURL),
                     options: [.highPriority, .retryFailed]) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: scale > 1 ? .fill : .fit) // .fit centers at scale 1
                    .scaleEffect(scale)
                    .offset(offset)
                    .matchedGeometryEffect(id: "image_\(imageURL)", in: animation)
                    .onTapGesture(count: 2) {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { // Smoother spring for centering
                            if scale > 1.0 {
                                // Zoom out: Reset to center
                                scale = 1.0
                                offset = .zero
                            } else {
                                // Zoom in: Start from center
                                scale = 2.0
                                offset = .zero
                            }
                            lastScale = scale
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
                                    let newScale = scale * delta
                                    scale = min(max(newScale, 1), 4) // Prevent zoom below 1
                                }
                                .onEnded { value in
                                    lastScale = 1
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                        if scale <= 1.0 {
                                            // Explicitly zoom out to center if pinched below/near 1
                                            scale = 1.0
                                            offset = .zero // Center the image
                                        } else {
                                            // Bound offset for zoomed state
                                            offset = boundedOffset(for: offset, in: geo.size)
                                        }
                                        lastOffset = offset
                                    }
                                },
                            // Drag only when zoomed
                            scale > 1 ? DragGesture()
                                .onChanged { value in
                                    guard scale > 1 else { return }
                                    let isRTL = localizationManager.currentLanguage == "ar" // Assuming your LocalizationManager
                                    let directionMultiplier: CGFloat = isRTL ? -1 : 1
                                    offset = CGSize(
                                        width: lastOffset.width + value.translation.width * directionMultiplier,
                                        height: lastOffset.height + value.translation.height
                                    )
                                }
                                .onEnded { _ in
                                    guard scale > 1 else { return }
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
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
                    .frame(maxWidth: .infinity, maxHeight: .infinity) // Center placeholder
            }
            .indicator(.activity)
            .frame(width: geo.size.width, height: geo.size.height) // Full frame for centering
            .onChange(of: scale) { _, newValue in
                onZoomedChange(index, newValue > 1.0)
            }
        }
        .onChange(of: currentPage) { _, _ in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                scale = 1.0
                lastScale = 1.0
                offset = .zero // Center on page change
                lastOffset = .zero
            }
        }
    }
    
    private func boundedOffset(for offset: CGSize, in size: CGSize) -> CGSize {
        let maxX = (scale - 1) * size.width / 2
        let maxY = (scale - 1) * size.height / 2
        let newX = min(max(offset.width, -maxX), maxX)
        let newY = min(max(offset.height, -maxY), maxY)
        return CGSize(width: newX, height: newY)
    }
}
