import SwiftUI
import Combine
struct FilterOptionsView: View {
    @Binding var offersEnabled: Bool?
    @Binding var outOfStockHideEnabled: Bool?
    @Binding var minPrice: Double
    @Binding var maxPrice: Double
    
    var completionHandle:((_ offersEnabled:Bool?,_ outofStock:Bool?,_ minPrice:Double?,_ maxPrice:Double?)->Void)?
    
    
    @Environment(\.dismiss) private var dismiss
    let totalMin: Double = 0
    let totalMax: Double = 1200
    @State private var keyboardHeight: CGFloat = 0
    @State private var showKeyboard: Bool = false
    
    
    
    var body: some View {
        
        ZStack(alignment: .bottom) {
         
            AppColors.presentViewColor.opacity(0.2)
                         .ignoresSafeArea() // Extends across safe areas
            
            //Spacer()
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
                        MyMontserratText(text: "Filterby", fontSize: w * 0.0427, color: .black, fontWeight: .medium)
                        
                        Spacer()
                        
                        Image("imgCancel")
                            .padding(w * 0.03)
                            .frame(width: w * 0.1067, height: w * 0.1067)
                            .clipShape(Circle())
                            .onTapGesture {
                                dismiss()
                            }
                        
                        
                    }
                    .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
                    .padding(.top, 5)
                    
                    
                    Divider()
                }
                
                
                // ScrollView for sorting options
                    VStack(spacing: 20) {
                        
                        // Slider
                        VStack(spacing: 8) {
                            
                            RangeSliderView(minValue: $minPrice, maxValue: $maxPrice, totalRange: 0...1200)
                            
                            HStack {
                                MyMontserratText(text:localizationManager.currentLanguage == "ar" ? "الحد الأدنى: د.ك \(totalMin)" :  "Min: KD \(totalMin)", fontSize: w *  0.032, color: AppColors.threeText)
                                
                                Spacer()
                                MyMontserratText(text:localizationManager.currentLanguage == "ar" ? "الحد الأقصى: د.ك \(totalMax)" : "Max: KD \(totalMax)", fontSize: w *  0.032, color: AppColors.threeText)
                                
                            }
                            .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
                            .padding(.horizontal)
                        }
                        .padding(.horizontal)
                        .padding(.top, 40)
                        
                        
                        // From/To fields
                        HStack(spacing: 12) {
                            
                            HStack {
                                MyMontserratText(text: "from", fontSize: w *  0.043)
                                
                                TextField("",value: $minPrice, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.center)
                                    .frame(width: 60)
                                    .onChange(of: minPrice) { oldValue, newValue in
                                        if minPrice > totalMax {
                                            minPrice = totalMax
                                        }
                                    }
                                    .disabled(true)
                                
                                
                                MyMontserratText(text: "KD", fontSize: w * 0.043, fontWeight: .medium)
                            }
                            
                            .padding()
                            .background(Color.white)
                            .cornerRadius(10)
                            .shadow(radius: 1)
                            
                            HStack {
                                MyMontserratText(text: "to", fontSize: w *  0.043)
                                
                                TextField("",value: $maxPrice, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.center)
                                    .frame(width: 60)
                                    .onChange(of: maxPrice) { oldValue, newValue in
                                        if maxPrice >  totalMax {
                                            maxPrice = totalMax
                                        }
                                    }
                                    .disabled(true)
                                
                                MyMontserratText(text: "KD", fontSize: w *  0.043, fontWeight: .medium)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(10)
                            .shadow(radius: 1)
                            
                        }
                        .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
                        .padding(.horizontal)
                        
                        VStack {
                            HStack {
                                MyMontserratText(text: "Offers", fontSize: w *  0.043)
                                Spacer()
                                Toggle("",  isOn: Binding(
                                    get: { offersEnabled ?? false },
                                    set: { newValue in
                                        offersEnabled = newValue
                                        
                                    }
                                ))
                                .toggleStyle(CustomToggleStyle(onColor: AppColors.primary, offColor: Color.gray.opacity(0.3), knobSize: 28))
                                .labelsHidden()
                            }
                            
                            
                            HStack {
                                MyMontserratText(text: "hideStock", fontSize: w *  0.043)
                                Spacer()
                                Toggle("",  isOn: Binding(
                                    get: { outOfStockHideEnabled ?? false },
                                    set: { newValue in
                                        outOfStockHideEnabled = newValue
                                        
                                    }
                                ))
                                .toggleStyle(CustomToggleStyle(onColor: AppColors.primary, offColor: Color.gray.opacity(0.3), knobSize: 28))
                                .labelsHidden()
                            }
                            
                            HStack {
                                CustomButton(title: "Apply",height: w * 0.16,fontWeight: .bold) {
                                    
                                    completionHandle?(offersEnabled, outOfStockHideEnabled, minPrice, maxPrice)
                                    dismiss()
                                }
                                .shadow(radius: 4)
                                
                                CustomButton(title: "clear",titleColor: AppColors.primary,backgroundColor: .white,height: w * 0.16,fontWeight: .bold) {
                                    offersEnabled = false
                                    outOfStockHideEnabled = false
                                    minPrice = 0
                                    maxPrice = 1200
                                    completionHandle?(nil, nil, nil, nil)
                                    dismiss()
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: w * 0.0427)
                                        .stroke(AppColors.primary, lineWidth: 2)
                                        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
                                )
                                
                            }
                        }
                        .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
                        .padding(.horizontal)
                        
                        .padding(.horizontal)
                        
                    }
                    .padding(.bottom, w * 0.1)
               
            }
            .background(Color.white)
          
            .clipShape(RoundedCorner(radius: 16, corners: [.topLeft, .topRight]))
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5) // Shadow effect
            // .padding(.horizontal) // Optional padding to keep content inside the screen
            
        }
        .environmentObject(localizationManager)
        .onTapGesture {
            // Dismiss the keyboard on tap
            dismiss()
           // ValidationManager.shared.hideKeyboard()
        }
        .edgesIgnoringSafeArea(.bottom)
        .padding(.bottom, showKeyboard ? keyboardHeight : 0)
    }
    // private var cancellables = Set<AnyCancellable>()
}



#Preview {
    FilterOptionsView(offersEnabled: .constant(true), outOfStockHideEnabled: .constant(true),minPrice: .constant(0),maxPrice: .constant(1200))
}

struct RangeSliderView: View {
    @Binding var minValue: Double
    @Binding var maxValue: Double
    let totalRange: ClosedRange<Double>
    
    private let circleSize: CGFloat = 20
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let isRTL = localizationManager.currentLanguage == "ar"
            
            ZStack {
                // Background track
                Capsule()
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(height: 6)
                
                // Active track
                let leftPosition = position(for: minValue, in: width, isRTL: isRTL)
                let rightPosition = position(for: maxValue, in: width, isRTL: isRTL)
                
                Capsule()
                    .fill(AppColors.primary)
                    .frame(width: abs(rightPosition - leftPosition), height: 6)
                    .offset(x: (leftPosition + rightPosition) / 2 - width / 2)
                
                // Min handle
                Circle()
                    .fill(Color.white)
                    .overlay(
                        Circle().stroke(AppColors.primary, lineWidth: 5)
                    )
                    .frame(width: circleSize, height: circleSize)
                    .overlay(
                        ZStack {
                            SpeechBubble().fill(Color.gray.opacity(0.55))
                                .frame(minWidth: 50, minHeight: 40)
                                .offset(y: -38)
                            MyMontserratText(
                                text: "\(Int(minValue))",
                                fontSize: w * 0.032,
                                color: .black,
                                fontWeight: .medium
                            )
                            .padding(.vertical, 4)
                            .offset(y: -42)
                        }
                    )
                    .position(x: leftPosition, y: 25)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                let newValue = self.value(from: value.location.x,
                                                          width: width,
                                                          isRTL: isRTL)
                                if newValue < maxValue && newValue >= totalRange.lowerBound {
                                    minValue = newValue
                                }
                            }
                    )
                
                // Max handle
                Circle()
                    .fill(Color.white)
                    .overlay(
                        Circle().stroke(AppColors.primary, lineWidth: 5)
                    )
                    .frame(width: circleSize, height: circleSize)
                    .overlay(
                        ZStack {
                            SpeechBubble().fill(Color.gray.opacity(0.55))
                                .frame(minWidth: 50, minHeight: 40)
                                .offset(y: -38)
                            MyMontserratText(
                                text: "\(Int(maxValue))",
                                fontSize: w * 0.032,
                                color: .black,
                                fontWeight: .medium
                            )
                            .padding(.vertical, 4)
                            .offset(y: -42)
                        }
                    )
                    .position(x: rightPosition, y: 25)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                let newValue = self.value(from: value.location.x,
                                                          width: width,
                                                          isRTL: isRTL)
                                if newValue > minValue && newValue <= totalRange.upperBound {
                                    maxValue = newValue
                                }
                            }
                    )
            }
            .frame(height: 50)
        }
        .frame(height: 50)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Position helper
    private func position(for value: Double, in width: CGFloat, isRTL: Bool) -> CGFloat {
        let ratio = (value - totalRange.lowerBound) / (totalRange.upperBound - totalRange.lowerBound)
        if isRTL {
            return width - CGFloat(ratio) * width
        } else {
            return CGFloat(ratio) * width
        }
    }
    
    // MARK: - Value helper
    private func value(from position: CGFloat, width: CGFloat, isRTL: Bool) -> Double {
        let ratio: Double
        if isRTL {
            ratio = max(0, min(1, (width - position) / width))
        } else {
            ratio = max(0, min(1, position / width))
        }
        let value = ratio * (totalRange.upperBound - totalRange.lowerBound) + totalRange.lowerBound
        return round(value)
    }
}


struct SpeechBubble: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let cornerRadius: CGFloat = 12
        let triangleHeight: CGFloat = 8
        let triangleWidth: CGFloat = 12
        
        // Rounded rectangle body
        let bodyRect = CGRect(x: 0, y: 0, width: rect.width, height: rect.height - triangleHeight)
        path.addRoundedRect(in: bodyRect, cornerSize: CGSize(width: cornerRadius, height: cornerRadius))
        
        // Triangle at the bottom center
        let midX = rect.midX
        path.move(to: CGPoint(x: midX - triangleWidth / 2, y: rect.height - triangleHeight))
        path.addLine(to: CGPoint(x: midX, y: rect.height))
        path.addLine(to: CGPoint(x: midX + triangleWidth / 2, y: rect.height - triangleHeight))
        path.closeSubpath()
        
        return path
    }
}
