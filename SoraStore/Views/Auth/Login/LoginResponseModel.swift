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
    let userId: Int
    let name: String
  //  let role: Int
    let token: String
    let email: String
   // let cartItems: [CartItemModel]?
}

// MARK: - CartItem
struct CartItemModel: Codable {
    let productId: String
    let quantity: Int
}

//{
//    "status": true,
//    "message": "Signup successful",
//    "data": {
//        "userId": 342,
//        "name": "Dbanmol",
//        "role": 1,
//        "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MzQyLCJyb2xlIjoxLCJlbWFpbCI6InB0eTNAZ21haWwuY29tIiwiaWF0IjoxNzQ5NzAzMzc1LCJleHAiOjE3NTIyOTUzNzV9.M6-g_pK0sKnw0U5w2Hz_BRg0dKz0B8iRCeWNhUm2xJg",
//        "email": "pty3@gmail.com"
//    }
//}
