import SwiftUI

struct AddRatingAndReview: View {
    @State private var rating: Int = 3
    @State private var reviewText: String = ""

    var body: some View {
        VStack(spacing: 24) {
            // Back Button and Title
            HStack {
                Button(action: {
                    // Action for back button
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.black)
                        .font(.title2)
                }
                Spacer()
                Text("Add Rating & Review")
                    .font(.headline)
                    .bold()
                Spacer()
                // Empty space for alignment
                Color.clear.frame(width: 24, height: 24)
            }
            .padding(.horizontal)
            .padding(.top, 16)

            // Product Image with background shape
            ZStack {
                RoundedRectangle(cornerRadius: 40)
                    .fill(Color.yellow.opacity(0.4))
                    .frame(width: 160, height: 160)
                Image("soft_plush_bear") // Replace with your image name
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
            }

            // Product name
            Text("Soft Plush Bear Toy")
                .font(.title3)
                .bold()

            // Star Rating
            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .resizable()
                        .frame(width: 28, height: 28)
                        .foregroundColor(Color.yellow)
                        .onTapGesture {
                            rating = star
                        }
                }
            }

            // Review text box
            TextEditor(text: $reviewText)
                .frame(height: 120)
                .padding(8)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3))
                )
                .padding(.horizontal)

            // Submit button
            Button(action: {
                // Submit action here
                print("Rating: \(rating), Review: \(reviewText)")
            }) {
                Text("Submit")
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(red: 0.58, green: 0.3, blue: 0.22)) // Brown color
                    .cornerRadius(12)
                    .padding(.horizontal)
            }

            Spacer()
        }
    }
}

#Preview {
    AddRatingAndReview()
}
