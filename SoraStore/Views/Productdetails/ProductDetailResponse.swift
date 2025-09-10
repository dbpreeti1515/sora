//
//  ProductDetailResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import ObjectMapper
import Foundation

struct ProductDetailResponse : Mappable {
    var status : Bool?
    var message : String?
    var data : ProductDetail?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

struct ProductDetail : Mappable {
    var id : Int?
    var name : String?
    var description : String?
    var features : [String]?
    var images : [String]?
    var available_colors : [ColorOption]?
    var background_image : String?
    var price : String?
    var discounted_price : String?
    var discount_percentage : String?
    var brandname : String?
    var material : String?
    var shape : String?
    var usage : String?
    var available_stock : Int?
    var cartCounts : Int?
    var isfavourite : Bool?
    var added_to_cart : String?
    var category_id :[Int]?
    var subcategory_id :[Int]?
    var attributes : [ProductAttribute]?
    var similarProducts : [ProductModel]?
    var variants: Variants?
    var cartVariant: [CartVariant]?
    var outOfStock: Bool?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {
        available_stock <- map["available_stock"]
        cartVariant <- map["cartVariant"]
        outOfStock <- map["outOfStock"]
        subcategory_id <- map["subcategory_id"]
        category_id <- map["category_id"]
        variants <- map["variants"]
        isfavourite <- map["isfavourite"]
        cartCounts <- map["cartCount"]
      //  cartCount = 0
        added_to_cart <- map["added_to_cart"]
        id <- map["id"]
        name <- map["name"]
        description <- map["description"]
        features <- map["features"]
        images <- map["images"]
        available_colors <- map["available_colors"]
        background_image <- map["background_image"]
        price <- map["price"]
        discounted_price <- map["discounted_price"]
        discount_percentage <- map["discount_percentage"]
        brandname <- map["brandname"]
        material <- map["material"]
        shape <- map["shape"]
        usage <- map["usage"]
        attributes <- map["attributes"]
        similarProducts <- map["similarProducts"]
    }

}


// MARK: - Variants
class CartVariant: Mappable,Identifiable {
    let uuid = UUID()
    var attributes_choosen: [AttributesChoosenModel]?
    var quantity: Int?
    
    required init?(map: Map) {}
    
    func mapping(map: Map) {
        attributes_choosen  <- map["attributes_choosen"]
        quantity      <- map["quantity"]
    }

}



class Variants: Mappable {
    var single: SingleVariant?
    var color: [ColorVariant]?
    var size: [SizeVariant]?
    var sizeColor: [SizeColorVariant]?
    
    required init?(map: Map) {}
    
    func mapping(map: Map) {
        single     <- map["single"]
        color      <- map["color"]
        size       <- map["size"]
        sizeColor  <- map["size_color"]
    }

}

// MARK: - Single Variant
class SingleVariant: Mappable {
    var stock: String?
    var isAvailable: Bool?
    
    required init?(map: Map) {}
    
    func mapping(map: Map) {
        stock       <- map["stock"]
        isAvailable <- map["isAvailable"]
    }
}

// MARK: - Color Variant
class ColorVariant: Mappable, Identifiable {
    let id = UUID()
    var color: String?
    var stock: String?
    var colorImage: String?
    
    required init?(map: Map) {}
    
    func mapping(map: Map) {
        color      <- map["color"]
        stock      <- map["stock"]
        colorImage <- map["color_image"]
    }
}

// MARK: - Size Variant
class SizeVariant: Mappable,Identifiable {
    let id = UUID()
    var size: String?
    var stock: String?
    var isAvailable: Bool?
    
    required init?(map: Map) {}
    
    func mapping(map: Map) {
        size        <- map["size"]
        stock       <- map["stock"]
        isAvailable <- map["isAvailable"]
    }
}

// MARK: - Size + Color Variant
class SizeColorVariant: Mappable,Identifiable {
    let id = UUID()
    var color: String?
    var colorImage: String?
    var sizes: [SizeVariant]?
    
    required init?(map: Map) {}
    
    func mapping(map: Map) {
        color      <- map["color"]
        colorImage <- map["color_image"]
        sizes      <- map["sizes"]
    }
}


struct ColorOption : Mappable, Identifiable {
    let id = UUID()
    
    var color : String?
    var image_url : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        color <- map["color"]
        image_url <- map["image_url"]
    }

}

struct ProductAttribute : Mappable, Identifiable {
    let id = UUID()
    var name : String?
    var selectedValues : [SelectedValuesModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        name <- map["name"]
        selectedValues <- map["selectedValues"]
    }

}


struct SelectedValuesModel : Mappable {
    var value : String?
    var stock : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {
        stock <- map["stock"]
        value <- map["value"]
    }

}
