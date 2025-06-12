//
//  UserProfileVideModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation

@MainActor
class UserProfileVideModel : ObservableObject {
    @Published  var errorMessage = ""
    @Published  var isLoading = false
    @Published  var isLoggedIn = false
    @Published var profile:CreateAccountModel?
    
    func getUserProfile(completion:@escaping (Bool) -> Void) async {
         do {
               let response: CreateAccountModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.profile,
                  method: .get,
                  responseType: CreateAccountModel.self
               )
            self.isLoading = false
            if response.status {
                    self.isLoggedIn = true
                    completion(true)
            } else {
                self.errorMessage = response.message
                completion(false)
            }
           } catch {
               debugPrint("Login failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
           }
    }
    
    func deleteAccount(completion:@escaping (Bool) -> Void) async {
         do {
               let response: CreateAccountModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.profile,
                  method: .delete,
                  responseType: CreateAccountModel.self
               )
            self.isLoading = false
            if response.status {
                    self.isLoggedIn = true
                    completion(true)
            } else {
                self.errorMessage = response.message
                completion(false)
            }
           } catch {
               debugPrint("Login failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
           }
    }
    
    func editProfile(completion:@escaping (Bool) -> Void) async {
         do {
               let response: CreateAccountModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.profile,
                  method: .put,
                  responseType: CreateAccountModel.self
               )
            self.isLoading = false
            if response.status {
                    self.isLoggedIn = true
                    completion(true)
            } else {
                self.errorMessage = response.message
                completion(false)
            }
           } catch {
               debugPrint("Login failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
           }
    }
}
