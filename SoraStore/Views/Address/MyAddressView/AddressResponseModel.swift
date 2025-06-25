//
//  AddressResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 18/06/25.
//


// MARK: - Main Response Model
import Foundation

struct AddressResponseModel: Codable {
    let status: Bool
    let message: String
    let data: [AddressModel]?
}


struct AddressModel: Codable, Identifiable, Hashable {
    let id: Int?
    let name: String?
    let countryCode: String?
    let phoneNumber: String?
    let city: String?
    let area: String?
    let block: String?
    let street: String?
    let houseNo: String?
    let additionalDetails: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case countryCode = "country_code"
        case phoneNumber = "phone_number"
        case city
        case area
        case block
        case street
        case houseNo = "house_no"
        case additionalDetails = "additional_details"
    }
}
