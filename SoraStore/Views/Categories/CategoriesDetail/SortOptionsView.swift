import SwiftUI

//FilterOptionsView

struct SortOption {
    var key: String // The key to display (e.g., "Most Recent")
    var value: String // The actual sorting action (e.g., "recent", "price_low_to_high", etc.)
}

struct SortOptionsView: View {
   @Binding var selectedSortOption: String?
    var completionHandle:((_ value:String)->Void)?
    
    @Environment(\.dismiss) private var dismiss
    @State private var options: [SortOption] = [
          SortOption(key: "Most Recent", value: "latest"),
          SortOption(key: "Lowest Price", value: "lowest"),
          SortOption(key: "Highest Price", value: "highest"),
          SortOption(key: "A to Z", value: "a-z"),
          SortOption(key: "Z to A", value: "z-a"),
          SortOption(key: "Best Selling", value: "bestselling")
      ]
    
    var body: some View {
        VStack {
            Spacer(minLength: h / 2.5)
            
            // Container for the options list
            VStack(spacing: 20) {
                VStack(spacing: 5) {
                    HStack {
                        Button {
                            // Cancel button action
                            // dismiss()
                        } label: {
                            Image("")
                                .padding(w * 0.03)
                                .frame(width: w * 0.1067, height: w * 0.1067)
                                .clipShape(Circle())
                        }
                        Spacer()
                        MyMontserratText(text: "Choose a sort option", fontSize: w * 0.0427, color: .black, fontWeight: .medium)
                        Spacer()
                        Button {
                            // Cancel button action
                            dismiss()
                        } label: {
                            Image("imgCancel")
                                .padding(w * 0.03)
                                .frame(width: w * 0.1067, height: w * 0.1067)
                                .clipShape(Circle())
                        }
                       
                    }
                    .padding(.top, 5)
                    Divider()
                }
               
                
                // ScrollView for sorting options
                ScrollView {
                    ForEach(options, id: \.value) { option in
                        HStack {
                            // Radio button
                            Image(systemName: selectedSortOption == option.value ? "record.circle" : "circle")
                                .foregroundColor(selectedSortOption == option.value ? AppColors.primary : Color.gray)
                            
                            MyMontserratText(text: option.key, fontSize: w * 0.034, color: .black, fontWeight: .medium)
                            Spacer()
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal)
                        .onTapGesture {
                            selectedSortOption = option.value
                            completionHandle?(option.value)
                            dismiss()
                        }
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedCorner(radius: 16, corners: [.topLeft, .topRight]))
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5) // Shadow effect
           // .padding(.horizontal) // Optional padding to keep content inside the screen
            
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}

#Preview {
    SortOptionsView(selectedSortOption:  .constant("value"), completionHandle: { value in
        
    })
}
