//
//  createAccountModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation

struct CreateAccountModel: Codable {
    let status: Bool
    let message: String
    let data: SignupUserData?
}

struct SignupUserData: Codable {
    let userId: Int
    let name: String
    let role: Int
    let token: String
    let email: String
}
