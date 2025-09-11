//
//  FAQResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import ObjectMapper


struct FAQResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var faq : [FAQModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        faq <- map["faqs"]
    
    }

}


struct FAQModel: Mappable, Identifiable {
    var id: Int?
    var question: String?
    var answer: String?
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        question <- map["question"]
        answer <- map["answer"]
    }
}

