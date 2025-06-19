
//
//  Untitled.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 16/06/25.
//

import Foundation

// MARK: - ProfileResponse
struct ProfileResponseModel: Codable, Hashable {
    let status: Bool
    let message: String
    let data: ProfileDataModel
}

// MARK: - ProfileData
struct ProfileDataModel: Codable, Hashable {
    let name: String
    let profilePicture: String
    let phoneNumber: String
    let email: String
    let countryCode:String
}
