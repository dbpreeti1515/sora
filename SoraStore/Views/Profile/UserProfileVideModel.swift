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
    @Published var profile:ProfileResponseModel?
    @Published var logoutErrorMessage = false
    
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
        logoutErrorMessage = false
        errorMessage = ""
        var params = [String:Any]()
        if SessionManager.shared.deviceToken != nil {
            params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        } else {
            params[APIConstants.bodyParams.kDeviceToken] = "123456"
        }
       
        
         do {
               let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.logout,
                  method: .post,
                  params,
                  responseType: AddToCartResponse.self
               )
            self.isLoading = false
            if response.status {
                 // profile = response
                    //self.isLoggedIn = true
                    completion(true)
            } else {
                logoutErrorMessage = true
               // self.errorMessage = response.message
                completion(false)
            }
           } catch {
               logoutErrorMessage = true
               debugPrint("logout failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
           }
    }
    
    func deleteAccount(completion:@escaping (Bool) -> Void) async {
         do {
               let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.deleteAccount,
                  method: .delete,
                  responseType: AddToCartResponse.self
               )
            self.isLoading = false
            if response.status {
                 completion(true)
            } else {
                self.errorMessage = response.message
                completion(false)
            }
           } catch {
               debugPrint("delete failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
           }
    }
    
    func uploadProfile(email:String?, name:String?, mobile:String?,countryCode:String?,profileData:Data? ,completionHandle:@escaping (Bool)-> Void) {
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email ?? ""
        params[APIConstants.bodyParams.kName] = name ?? ""
        params[APIConstants.bodyParams.kPhoneNumber] = mobile?.removeSpaces() ?? ""
        params[APIConstants.bodyParams.kCountryCode] = countryCode ?? ""
     
        self.isLoading = true
        self.errorMessage = ""

          NetworkService.shared.uploadImage(
               endPoint: APIConstants.Endpoints.updateProfile,
               parameters: params,
               imageData: profileData,
               fileName: APIConstants.bodyParams.kProfilePicture,
              responseType: ProfileResponseModel.self
         ) { [self] result in
             self.isLoading = false
               switch result {
               case .success(let response):
                   ImageCacheManager.shared.removeImage(forKey: response.data.profilePicture)
                   print("Image upload successful!")
                   errorMessage = response.message
                   print("Response: Success=\(response.status), Message=\(response.message)")
                   completionHandle(true)
               case .failure(let error):
                   print("Image upload failed with error: \(error.localizedDescription)")
                   errorMessage = error.localizedDescription
                   completionHandle(false)
               }
           }
    }
}
