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
    @Published var profile:ProfileResponseModel?
    
    func getUserProfile(completion:@escaping (Bool) -> Void) async {
         do {
               let response: ProfileResponseModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.profile,
                  method: .get,
                  responseType: ProfileResponseModel.self
               )
            self.isLoading = false
            if response.status {
                  profile = response
                    //self.isLoggedIn = true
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
    
    func logoutUser(completion:@escaping (Bool) -> Void) async {
        var params = [String:Any]()
        params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        
         do {
               let response: ProfileResponseModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.logout,
                  method: .post,
                  params,
                  responseType: ProfileResponseModel.self
               )
            self.isLoading = false
            if response.status {
                  profile = response
                    //self.isLoggedIn = true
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
