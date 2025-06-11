//
//  LoginResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 10/06/25.
//

import Foundation

// MARK: - LoginResponse
struct LoginResponseModel: Codable {
    let status: Bool
    let message: String
    let data: UserDataModel?
}

// MARK: - UserData
struct UserDataModel: Codable {
    let id: Int
    let name: String
    let role: Int
    let token: String
    let email: String
    let cartItems: [CartItemModel]
}

// MARK: - CartItem
struct CartItemModel: Codable {
    let productId: String
    let quantity: Int
}
