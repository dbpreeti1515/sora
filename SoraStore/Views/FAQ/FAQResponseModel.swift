//
//  FAQResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

struct FAQResponseModel: Codable {
    let status: Bool
    let message: String
    let faqs: [FAQModel]
}

struct FAQModel: Codable, Identifiable {
    let id: Int
    let question: String
    let answer: String
}
