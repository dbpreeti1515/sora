
//
//  EmptyCartView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import SwiftUI

// MARK: - ShimmerEffect (Assuming this is defined elsewhere in your project)
// (Keeping it for context, although not directly used in EmptyCartView)
struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0

    let duration: Double
    let blendMode: BlendMode

    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(gradient: Gradient(colors: [.clear, Color.white.opacity(0.4), .clear]),
                               startPoint: .leading,
                               endPoint: .trailing)
                    .mask(content)
                    .offset(x: phase * 200)
                    .animation(
                        Animation.linear(duration: duration)
                            .repeatForever(autoreverses: false),
                        value: phase
                    )
            )
            .onAppear {
                phase = 1
            }
    }
}

extension View {
    func shimmer(duration: Double = 1.5, blendMode: BlendMode = .normal) -> some View {
        self.modifier(ShimmerEffect(duration: duration, blendMode: blendMode))
    }
}


// MARK: - Custom ButtonStyle for Press Effect (Kept for continuity)
struct ShrinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - AppColors (Example, replace with your actual app colors)
struct EmptyColors {
    static let primary = Color(red: 0.3, green: 0.5, blue: 0.9) // A nice blue
    static let categoryYellow = Color(red: 0.9, green: 0.7, blue: 0.2) // A warm yellow
    static let accentGreen = Color(red: 0.4, green: 0.8, blue: 0.4) // For falling items
    static let accentRed = Color(red: 0.9, green: 0.4, blue: 0.4) // For falling items
}

// MARK: - FallingItemView (New Helper View for Disappearing Items)
// This view represents a single item falling out of the cart.
struct FallingItemView: View {
    @State private var offset: CGSize
    @State private var opacity: Double = 1.0
    @State private var rotation: Double = 0.0 // For spinning as it falls
    private let initialOffset: CGSize
    private let targetOffset: CGSize
    private let duration: Double
    private let delay: Double
    private let size: CGFloat
    private let color: Color
    private let systemName: String // e.g., "circle.fill", "square.fill"

    init(initialX: CGFloat, initialY: CGFloat, targetX: CGFloat, targetY: CGFloat, duration: Double, delay: Double, size: CGFloat, color: Color, systemName: String) {
        _offset = State(initialValue: CGSize(width: initialX, height: initialY))
        self.initialOffset = CGSize(width: initialX, height: initialY)
        self.targetOffset = CGSize(width: targetX, height: targetY)
        self.duration = duration
        self.delay = delay
        self.size = size
        self.color = color
        self.systemName = systemName
    }

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size))
            .foregroundColor(color)
            .rotationEffect(.degrees(rotation))
            .offset(offset)
            .opacity(opacity)
            .onAppear {
                // Apply a slight delay before the item starts falling
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(.easeOut(duration: duration)) {
                        offset = targetOffset // Move to target position
                        opacity = 0.0         // Fade out
                        rotation = 360        // Spin
                    }
                }
            }
    }
}

// MARK: - EmptyCartView: More Effective Animations
struct EmptyCartView: View {
    // --- States for Entry Animations ---
    @State private var bagScale: CGFloat = 0.5 // Starts small
    @State private var bagOpacity: Double = 0.0 // Starts invisible
    @State private var bagYOffset: CGFloat = -50 // Starts slightly above center
    @State private var bagRotation: Double = -20 // Starts tilted

    @State private var titleOpacity: Double = 0.0
    @State private var titleYOffset: CGFloat = 20 // Starts below its final position

    @State private var descriptionOpacity: Double = 0.0
    @State private var descriptionYOffset: CGFloat = 20

    @State private var buttonScale: CGFloat = 0.8 // Starts slightly smaller
    @State private var buttonOpacity: Double = 0.0

    // --- States for Continuous Idle Animations ---
    @State private var idleBagBounce: CGFloat = 0.0 // For vertical bob
    @State private var idleBagRotationY: Double = 0.0 // For subtle Y-axis rotation
    @State private var idleBagScaleEffect: CGFloat = 1.0 // For subtle breathing scale
    @Binding var seletedToAdd:Int
    var fromWare:String?
    @EnvironmentObject var router:AppRouter
    
    var complationHandle:(()->Void)?
    

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            // MARK: - Animated Shopping Bag & Falling Items
            ZStack {
                // Background circle (part of entry animation)
                Circle()
                    .fill(AppColors.primary.opacity(0.1))
                    .frame(width: 120, height: 120)
                    .scaleEffect(bagScale)
                    .opacity(bagOpacity)
                    .offset(y: bagYOffset)
                    .animation(.spring(response: 0.7, dampingFraction: 0.5, blendDuration: 0).repeatForever(autoreverses: true), value: idleBagScaleEffect) // Make background subtly follow bag

                // Main Bag Icon
                Image("imgCart")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 75, height: 75)
                    .foregroundColor(AppColors.primary)
                    // Apply initial animation states
                    .scaleEffect(bagScale)
                    .opacity(bagOpacity)
                    .offset(y: bagYOffset)
                    .rotationEffect(.degrees(bagRotation))
                    // Apply continuous idle animations
                    .offset(y: idleBagBounce) // Vertical bob
                    .rotation3DEffect(
                        .degrees(idleBagRotationY),
                        axis: (x: 0, y: 1, z: 0) // Rotate around Y-axis
                    )
                    .scaleEffect(idleBagScaleEffect) // Subtle breathing scale
                    .animation(.spring(response: 0.8, dampingFraction: 0.6, blendDuration: 0).repeatForever(autoreverses: true), value: idleBagRotationY)
                    .animation(.spring(response: 1.0, dampingFraction: 0.7, blendDuration: 0).repeatForever(autoreverses: true), value: idleBagBounce)

 
                // MARK: - Falling "Items" (symbolizing emptiness)
                // These will animate downwards and disappear shortly after the view appears.
                FallingItemView(initialX: -40, initialY: -10, targetX: -60, targetY: 100, duration: 0.8, delay: 0.5, size: 15, color: EmptyColors.accentGreen, systemName: "circle.fill")
                FallingItemView(initialX: 30, initialY: -20, targetX: 50, targetY: 90, duration: 0.7, delay: 0.7, size: 12, color: EmptyColors.accentRed, systemName: "square.fill")
                FallingItemView(initialX: -10, initialY: 0, targetX: -20, targetY: 110, duration: 0.9, delay: 0.9, size: 10, color: EmptyColors.primary.opacity(0.7), systemName: "triangle.fill")
            }
            .onAppear {
                // Initial Entry Animation for the bag icon
                // It pops in, drops slightly, and then settles.
                withAnimation(.interpolatingSpring(stiffness: 100, damping: 10, initialVelocity: 5).delay(0.2)) {
                    bagScale = 1.0
                    bagOpacity = 1.0
                    bagYOffset = 0
                    bagRotation = 0
                }

                // Start continuous idle animations after the initial entry
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.6, blendDuration: 0).repeatForever(autoreverses: true)) {
                        idleBagRotationY = 10 // Start subtle Y-axis rotation
                        idleBagScaleEffect = 1.05 // Start subtle breathing scale
                    }
                    withAnimation(.spring(response: 1.0, dampingFraction: 0.7, blendDuration: 0).repeatForever(autoreverses: true)) {
                        idleBagBounce = -5 // Start subtle vertical bob
                    }
                }
            }


            // MARK: - Title with Entry Animation
            Text("Your Cart is Empty!")
                .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.08): .custom("Montserrat", size: w*0.08))
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .opacity(titleOpacity)
                .offset(y: titleYOffset)
                .onAppear {
                    // Title slides up and fades in after bag
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8)) {
                        titleOpacity = 1.0
                        titleYOffset = 0
                    }
                }

            // MARK: - Description with Entry Animation
            Text("Looks like you haven't added anything to your cart yet. Start exploring our amazing products!")
                .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.0428): .custom("Montserrat", size: w*0.0428))
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .padding(.top, 5)
                .opacity(descriptionOpacity)
                .offset(y: descriptionYOffset)
                .onAppear {
                    // Description slides up and fades in after title
                    withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(1.1)) {
                        descriptionOpacity = 1.0
                        descriptionYOffset = 0
                    }
                }

            // MARK: - Call to Action Button with Entry & Press Animation
            Button(action: {
                print("Go to shopping tapped!")
                // Add your navigation logic here (e.g., dismiss or navigate)
               // complationHandle?()
                // Trigger Haptic Feedback on button tap (iOS only)
                #if os(iOS)
                let impactMed = UIImpactFeedbackGenerator(style: .medium)
                impactMed.impactOccurred()
                #endif
                if fromWare == "showBackButton" {
                    router.navigateToRootOfCurrentFlow()
                    NavigationCallbackManager.shared.onMyOrderCompletion?()
                } else {
                    seletedToAdd = 0
                }
            }) {
                Text("Start Shopping")
                    .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.0428): .custom("Montserrat", size: w*0.0428))
                    .foregroundColor(.white)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 40)
                    .background(AppColors.primary)
                    .cornerRadius(30)
                    .shadow(radius: 5, x: 0, y: 5)
            }
            .buttonStyle(ShrinkButtonStyle()) // Applies the custom press effect
            .scaleEffect(buttonScale) // Entry scale effect
            .opacity(buttonOpacity) // Entry opacity effect
            .padding(.top, 20)
            .onAppear {
                // Button scales in and fades in after description
                withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(1.4)) {
                    buttonScale = 1.0
                    buttonOpacity = 1.0
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea()) // Ensures background covers full screen
        //.navigationTitle("My Cart") // Assumes it's embedded in a NavigationView
        .navigationBarTitleDisplayMode(.inline)
    }
}


// MARK: - Preview Provider (for Xcode Canvas)
struct EmptyCartView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView { // Wrap in NavigationView to see the navigation title
            EmptyCartView(seletedToAdd: .constant(0),fromWare: "back")
        }
    }
}
