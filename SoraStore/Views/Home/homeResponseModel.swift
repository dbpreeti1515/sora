//
//  homeResponseModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//


import Foundation
import ObjectMapper


// Root model
struct BannerResponse: Mappable {

    var status: Bool?
    var message: String?
    var data: [Banner1]?
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }
}

// Banner model
struct Banner1: Mappable, Identifiable {
    var id: Int?
    var title: String?
    var subtitle: String?
    var image: ImageModel?
    var category: CategoryModel?
    var type: String?
    var status: String?
    
   
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        title <- map["title"]
        subtitle <- map["subtitle"]
        
        image <- map["image"]
        category <- map["category"]
        type <- map["type"]
        status <- map["status"]
    }
}


struct ImageModel: Mappable {
    var arImage: String?
    var enImage: String?
 
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        arImage <- map["ar"]
        enImage <- map["en"]
   
    }
}






// MARK: - HomeCategoriesResponse
struct HomeCategoriesResponse: Mappable {
    var status: Bool?
    var message: String?
    var data: [HomeCategoryModel]?
    var categoryMeta: MetaModel?
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
        categoryMeta <- map["categoryMeta"]
    }
}


// MARK: - HomeCategoryModel
struct HomeCategoryModel: Mappable, Identifiable {
    var id: Int?
    var type: String?
    var products: [ProductModel]?
    var productMeta: MetaModel?


    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        type <- map["type"]
        products <- map["products"]
        productMeta <- map["categoryMeta"]
    }
}




//BrandModel



// MARK: - Brands Response
struct BrandsResponse: Mappable {
    var status: Bool?
    var message: String?
    var data: [Brand1]?
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }
    
}

// MARK: - Brand Model
struct Brand1: Mappable , Identifiable {
    var id: Int?
    var name: String?
    var logo: String?

   
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        name <- map["name"]
        logo <- map["logo"]
    }
}

