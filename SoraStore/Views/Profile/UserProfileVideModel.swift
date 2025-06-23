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
        errorMessage = ""
        isLoading = true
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
        errorMessage = ""
        isLoading = true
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
    
    func notificationOnAndOff(status:Bool,completion: @escaping (Bool) -> Void) async {
        errorMessage = ""
        isLoading = true
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEnabled] = status
 
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.notificationsOff,
                method: .put, // Or .post, depending on your API
                params,
                responseType: AddToCartResponse.self
            )
            debugPrint("get Notification fetch success: \(response.message)")
            isLoading = false
            // 6. Process the API response.
            if response.status {
                self.errorMessage = response.message
                completion(true) // Signal success
            } else {
                self.errorMessage = response.message // Set error message from API
                completion(true) // Signal failure
            }

        } catch {
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("Notification fetch error: \(error.localizedDescription)")
            completion(false) // Signal failure
        }
    }
    
    func fetchNotificationStatus(completion: @escaping (Bool) -> Void) async {
        errorMessage = ""
        isLoading = true

        do {
            let response: NotificationStatusResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.notificationStatus,
                method: .get,
                responseType: NotificationStatusResponse.self
            )

            debugPrint("✅ Notification status fetch success:", response.message ?? "")

            if response.status, let isOn = response.data?.notificationStatus {
                // You can use this `isOn` to update UI or state
                completion(isOn)
            } else {
                errorMessage = response.message ?? "Failed to fetch notification status."
                completion(false)
            }

        } catch {
            errorMessage = error.localizedDescription
            debugPrint("❌ Notification status fetch error:", error.localizedDescription)
            completion(false)
        }

        isLoading = false
    }
    
    func updateLanguage(to languageCode: String, completion: @escaping (Bool, String) -> Void) async {
        let params = [APIConstants.bodyParams.kPreferredLanguage: languageCode]

        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.updateLanguage,
                method: .put,
                params,
                responseType: AddToCartResponse.self
            )
            completion(response.status, response.message)
        } catch {
            completion(false, error.localizedDescription)
        }
    }
    
}
