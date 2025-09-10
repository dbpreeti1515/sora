//
//  ColorsAndSizeView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 02/09/25.
//

import SwiftUI


#Preview {
    ProductDetailView(productId: 980)
}


struct ColorsAndSizeViewPreview: View {
    let variants: [SizeColorVariant]?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]]
    @Binding var selected: Bool
    let onSelectColorImage: (_ imageUrl:String) -> Void
    let onSelectColorAndSize: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let colors = variants, !colors.isEmpty {
                MyMontserratText(text: TextUtils.ProductViewText.availableColors, fontSize: 16, fontWeight: .bold)
                ColorsAndSizeView(
                    colors: colors,
                    geometry: geometry,
                    selectedValues: $selectedValues,
                    selected: $selected,
                    onSelectColorImage: onSelectColorImage,
                    onSelectColorAndSize: onSelectColorAndSize
                )
              //  selectionSummary
            }
        }
    }

    // Helper to fetch selected value by key
    private func value(for key: String) -> String? {
        selectedValues.first { $0["name"] == key }?["value"]
    }

    // A small summary line to show current picks
    private var selectionSummary: some View {
        HStack(spacing: 12) {
            if let c = value(for: "color"), !c.isEmpty {
                MyMontserratText(text: "Color: \(c)", fontSize: 14, fontWeight: .semibold)
            }
            if let s = value(for: "size"), !s.isEmpty {
                MyMontserratText(text: "Size: \(s)", fontSize: 14, fontWeight: .semibold)
            }
        }
        .padding(.top, 6)
    }
}

struct ColorsAndSizeView: View {
    let colors: [SizeColorVariant]
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]]
    @Binding var selected: Bool   // you can delete this if you no longer need it elsewhere
    let onSelectColorImage: (_ imageUrl:String) -> Void
    let onSelectColorAndSize: () -> Void
    private var selectedColorName: String? {
        selectedValues.first { $0["name"] == "color" }?["value"]
    }
    private var selectedColorVariant: SizeColorVariant? {
        guard let name = selectedColorName else { return nil }
        return colors.first { ($0.color ?? "") == name }
    }

    private var tileSize: CGFloat { geometry.size.width * 0.2134 }
    private var tileCorner: CGFloat { geometry.size.width * 0.0427 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Row 1: Colors (fixed height)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: geometry.size.width * 0.032) {
                    ForEach(colors) { color in
                        let isThisSelected = (selectedColorName == (color.color ?? ""))   // ⬅️ per-color check
                        ColorItemSizeView(
                            color: color,
                            geometry: geometry,
                            isSelected: isThisSelected,
                            onSelect: {
                                handleColorSelect(color)
                                onSelectColorImage(color.colorImage ?? "")
                            }
                        )
                    }
                }
                .padding(.vertical, 4)
                .padding(.leading, 4)
            }
            .frame(height: tileSize + 8)

            // Row 2: Sizes for selected color only
            if let variant = selectedColorVariant, let sizes = variant.sizes, !sizes.isEmpty {
                SizeVariantView(
                    attribute: sizes,
                    geometry: geometry,
                    selectedValues: $selectedValues,
                    onSelectColorAndSize: onSelectColorAndSize
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
                .animation(.easeInOut(duration: 0.2), value: selectedColorName)
            } else {
                SizeVariantView(
                    attribute: colors.first?.sizes,
                    geometry: geometry,
                    selectedValues: $selectedValues,
                    onSelectColorAndSize: onSelectColorAndSize
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
                .animation(.easeInOut(duration: 0.2), value: selectedColorName)
            }
        }
    }

    // MARK: - Logic
    private func handleColorSelect(_ color: SizeColorVariant) {
        // If tapping the already-selected color, keep selection (or toggle if you prefer)
        let tapped = (color.color ?? "")
        if selectedColorName == tapped { return }
        
        // Clear size when color changes
        selectedValues.removeAll { $0["name"] == "size" }
        onSelectColorAndSize()
        // Replace existing color selection
        selectedValues.removeAll { $0["name"] == "color" }
        selectedValues.append(["name": "color", "value": tapped])

        selected = true
    }
}

struct ColorItemSizeView: View {
    let color: SizeColorVariant
    let geometry: GeometryProxy
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        ImageView(urlString: color.colorImage ?? "")
            .scaledToFill()
            .frame(width: geometry.size.width * 0.2134,
                   height: geometry.size.width * 0.2134)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: geometry.size.width * 0.0427))
            .overlay(
                RoundedRectangle(cornerRadius: geometry.size.width * 0.0427)
                    .stroke(isSelected ? AppColors.primary : Color.gray.opacity(0.3), lineWidth: 2)
                    .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
            )
            .contentShape(RoundedRectangle(cornerRadius: geometry.size.width * 0.0427))
            .onTapGesture(perform: onSelect)
            .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

// MARK: - SIZE GRID

// MARK: - SIZE GRID (adaptive + even chips)
struct SizeVariantView: View {
    let attribute: [SizeVariant]?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]]
    let onSelectColorAndSize: () -> Void
    // Adaptive grid: fits as many chips as possible per row, evenly spaced
    private var chipMinWidth: CGFloat { max(64, geometry.size.width * 0.18) }
    private var hSpacing: CGFloat { geometry.size.width * 0.02 }

    private var adaptiveColumns: [GridItem] {
        [GridItem(.adaptive(minimum: chipMinWidth), spacing: hSpacing, alignment: .leading)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let values = attribute, !values.isEmpty {
                LazyVGrid(columns: adaptiveColumns, alignment: .leading, spacing: hSpacing) {
                    ForEach(values) { dict in
                        SizeView(
                            value: dict,
                            geometry: geometry,
                            selectedValues: $selectedValues,
                            onSelectColorAndSize: onSelectColorAndSize
                        )
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

struct SizeView: View {
    let value: SizeVariant?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]]
    @State private var shake = false
    let onSelectColorAndSize: () -> Void
    @StateObject private var viewModel = ProductDetailViewModel()
    private var isSelected: Bool {
        selectedValues.contains { $0["name"] == "size" && $0["value"] == value?.size }
    }

    private var isOutOfStock: Bool { (value?.stock ?? "0") == "0" }

    // Visual sizes (keeps chips consistent)
    private var chipHeight: CGFloat { max(36, geometry.size.height * 0.04) }
    private var corner: CGFloat { 16 }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onTap) {
                    MyMontserratText(
                        text: value?.size ?? "",
                        fontSize: 12,
                        color: isSelected ? .white : .black,
                        fontWeight: .bold
                    )
                    .frame(width: max(64, geometry.size.width * 0.18),
                           height: chipHeight)
                    .background(bgColor)
                    .clipShape(RoundedRectangle(cornerRadius: corner))
                    .overlay(
                        RoundedRectangle(cornerRadius: corner)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: corner))
            }
            .buttonStyle(.plain)
            .disabled(isOutOfStock)
            .opacity(isOutOfStock ? 0.55 : 1)
            .scaleEffect(isSelected ? 1.04 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.75), value: isSelected)

            if isOutOfStock {
                MyMontserratText(
                    text: "outofStock",
                    fontSize: geometry.size.width * 0.02,
                    color: .white,
                    fontWeight: .bold
                )
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(AppColors.redColor)
                .clipShape(Capsule())
                .offset(x: 6, y: -6)
                .transition(.opacity.combined(with: .scale))
                .animation(.easeInOut(duration: 0.3), value: value?.stock)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: value?.stock)
    }

    private var bgColor: Color {
        if isOutOfStock { return Color.gray.opacity(0.18) }
        return isSelected ? AppColors.primary : AppColors.primaryLight
    }

    private func onTap() {
        guard !isOutOfStock else { return }
        
        // Optional stock vs cart guard
        let available = Int(value?.stock ?? "0") ?? 0
        let inCart = viewModel.productDetail?.cartCounts ?? 0
        guard inCart < available else { return }

        withAnimation(.spring()) {
            selectedValues.removeAll { $0["name"] == "size" }
            selectedValues.append(["name": "size", "value": value?.size ?? ""])
            onSelectColorAndSize()
            shake.toggle()
        }
    }
}


//MyMontserratText(
//    text: value?.size ?? "",
//    fontSize: 12,
//    color: isSelected ? .white : .black,
//    fontWeight: .bold
//)


//MyMontserratText(
//    text: "Out of Stock",
//    fontSize: geometry.size.width * 0.02,
//    color: .white,
//    fontWeight: .bold
//)
//.padding(.horizontal, 6)
//.padding(.vertical, 2)
//.background(AppColors.redColor)
//.clipShape(Capsule())
//.offset(x: 6, y: -6)
//.transition(.opacity.combined(with: .scale))
//.animation(.easeInOut(duration: 0.3), value: value?.stock)
