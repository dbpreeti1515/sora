//
//  AddressResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 18/06/25.
//

import Foundation

// MARK: - Main Response Model
struct AddressResponseModel: Codable {
    let status: Bool
   // let message:String
    let data: [AddressModel]
}

// MARK: - User Model
struct AddressModel: Codable {
    let id: Int
    let name: String
    let country: String
    let state: String
    let address1: String
    let address2: String
    let zipCode: String
    let countryCode: String
    let phoneNumber: String
    let city: String
    
    // Custom coding keys to match the JSON keys
    enum CodingKeys: String, CodingKey {
        case id, name, country, state, address1, address2, zipCode = "zip_code", countryCode = "country_code", phoneNumber = "phone_number", city
    }
}
