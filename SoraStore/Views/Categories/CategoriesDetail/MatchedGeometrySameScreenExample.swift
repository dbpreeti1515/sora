//
//  MatchedGeometrySameScreenExample.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI

struct MatchedGeometrySameScreenExample: View {
    // 1. Declare a Namespace in the parent view
    @Namespace var animationNamespace
    
    // 2. State to toggle between the small and expanded card
    @State private var isExpanded: Bool = false
    
    var body: some View {
        VStack {
            Spacer() // Pushes content to center/top
            
            if isExpanded {
                // Expanded Card View
                VStack {
                    Image(systemName: "photo.fill")
                        .resizable()
                        .scaledToFit()
                        // 3. Apply matchedGeometryEffect with the same ID
                        .matchedGeometryEffect(id: "cardImage", in: animationNamespace)
                        .frame(width: 200, height: 200)
                        .cornerRadius(15)
                        .shadow(radius: 5)
                    
                    Text("Expanded Card Title")
                        .font(.title)
                        .fontWeight(.bold)
                        .matchedGeometryEffect(id: "cardTitle", in: animationNamespace) // Match title
                    
                    Text("This is the detailed content of the card, showing more information.")
                        .font(.body)
                        .padding(.horizontal)
                    
                    Button("Close") {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isExpanded = false
                        }
                    }
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue.opacity(0.2))
                .cornerRadius(20)
                .shadow(radius: 10)
                .padding()
                // Optional: You can apply a transition here if you want the whole VStack
                // to fade or scale in/out, but matchedGeometryEffect handles the inner parts.
                .transition(.opacity)
                .zIndex(1) // Ensure expanded view is on top
                
            } else {
                // Small Card View
                HStack {
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        // 3. Apply matchedGeometryEffect with the same ID
                        .matchedGeometryEffect(id: "cardImage", in: animationNamespace)
                        .frame(width: 50, height: 50)
                        .cornerRadius(8)
                    
                    Text("Small Card")
                        .font(.headline)
                        .matchedGeometryEffect(id: "cardTitle", in: animationNamespace) // Match title
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .shadow(radius: 3)
                .padding()
                
                // Button to expand the card
                Button("Expand Card") {
                    // 4. Wrap state change in withAnimation
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        isExpanded = true
                    }
                }
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)
                .padding(.top)
            }
            
            Spacer() // Pushes content to center/bottom
        }
    }
}

// You can preview this in Xcode
struct MatchedGeometrySameScreenExample_Previews: PreviewProvider {
    static var previews: some View {
        MatchedGeometrySameScreenExample()
    }
}
