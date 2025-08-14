//
//  UserProfileVideModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation
import SDWebImage

@MainActor
class UserProfileVideModel : ObservableObject {
    @Published  var errorMessage = ""
    @Published  var isLoading = false
    @Published var profile:ProfileResponseModel?
    @Published var logoutErrorMessage = false
    
    @Published var validationMessage = ""
    @Published var validationField: FieldType = .none
    
    
    func getUserProfile(completion:@escaping (Bool) -> Void) async {
        errorMessage = ""
       // isLoading = true
         do {
               let response: ProfileResponseModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.profile,
                  method: .get,
                  responseType: ProfileResponseModel.self
               )
           // self.isLoading = false
             if response.status ?? false {
                  profile = response
                    //self.isLoggedIn = true
                    completion(true)
            } else {
                self.errorMessage = response.message ?? ""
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
//        LoaderManager.shared.show()
        
         do {
               let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.logout,
                  method: .post,
                  params,
                  responseType: AddToCartResponse.self
               )
//             LoaderManager.shared.hide()
             
                if response.status ?? false {
                      // Scenario 1: API reports successful logout
                      debugPrint("Logout success: \(response.message ?? "")")
                      completion(true) // Signal success

                      // Display a success message to the user
                      SnackBarManager.shared.show(
                          title: "LoggedOut",
                          message: response.message ?? "You have been successfully logged out.",
                          type: .success // Explicitly a success message
                      )
                      
                      // Crucial: Clear session data after successful logout
                     // Call a method to clear user defaults, tokens, user ID etc.
                   // SessionManager.shared.logout()

                  } else {
                      // Scenario 2: API reported a logical failure (e.g., session already invalid)
                      logoutErrorMessage = true // Set flag for internal use
                      let apiErrorMessage = response.message ?? "Couldn't log you out. Please try again."
                      self.errorMessage = apiErrorMessage // Set error message from API
                     // Signal failure
                     // SessionManager.shared.logout()
                      // Display an error message from the API or a friendly default
                      SnackBarManager.shared.show(
                          title: "LogoutFailed", // Clear title indicating the failure
                          message: apiErrorMessage,
                          type: .error // This is a specific error reported by the API
                      )
                    //  SessionManager.shared.logout()
                      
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
       // LoaderManager.shared.show()
         do {
               let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.deleteAccount,
                  method: .delete,
                  responseType: AddToCartResponse.self
               )
            // LoaderManager.shared.hide()
             if response.status ?? false {
                        // Scenario 1: API reports successful account deletion
                        debugPrint("Account deletion success: \(response.message ?? "")")
                        completion(true) // Signal success

                        SnackBarManager.shared.show(
                            title: "accountDeleted",
                            message: response.message ?? "Your account has been successfully deleted. We're sad to see you go!",
                            type: .success // Explicitly a success message
                        )

                        // Crucial: Clear all session data after successful account deletion
                        SessionManager.shared.logout() // Implement this to clear all user data and tokens

                    } else {
                        // Scenario 2: API reported a logical failure (e.g., re-authentication needed, unexpected error)
                        let apiErrorMessage = response.message ?? "We couldn't delete your account. Please try again."
                        self.errorMessage = apiErrorMessage // Set error message from API
                        completion(false) // Signal failure

                        SnackBarManager.shared.show(
                            title: "deletionFailed",
                            message: apiErrorMessage,
                            type: .error // This is a specific error reported by the API
                        )
                    }
           } catch {
               debugPrint("delete failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
           }
    }
    
    func uploadProfile(email:String?, name:String?, mobile:String?,countryCode:String?,profileData:Data? ,completionHandle:@escaping (Bool)-> Void) {
        
        guard let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            validationField = .fullName
            validationMessage = TextUtils.validation.messages.kFullName
                return
            }

            guard let mobiles = mobile?.removeSpaces(), !mobiles.isEmpty else {
                validationField = .phoneNumber
                validationMessage = TextUtils.validation.messages.kPhoneNumber
                return
            }
        
        guard let email = email, !email.trimmingCharacters(in: .whitespaces).isEmpty else {
            validationField = .email
            validationMessage = TextUtils.validation.messages.kEmailRequired
            return
        }
        
        guard ValidationManager.shared.isValidEmail(email) else {
            validationField = .email
            validationMessage = TextUtils.validation.messages.kEmailValid
            return
        }
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kName] = name
        params[APIConstants.bodyParams.kPhoneNumber] = mobile
        params[APIConstants.bodyParams.kCountryCode] = countryCode ?? ""
     
      //  self.isLoading = true
        self.errorMessage = ""
        LoaderManager.shared.show()

        NetworkService.shared.uploadImage(
            endPoint: APIConstants.Endpoints.updateProfile,
            parameters: params,
            imageData: profileData,
            fileName: APIConstants.bodyParams.kProfilePicture,
            responseType: ProfileResponseModel.self
        ) { [self] result in
          //  self.isLoading = false
            LoaderManager.shared.hide()
            switch result {
            case .success(let response):
                // Scenario 1: Image upload was successful according to the network service
              //  ImageCacheManager.shared.removeImage(forKey: response.data?.profilePicture ?? "")
              //  let imageCache = SDWebImageManager.shared.imageCache

                // Remove the image from cache
               // imageCache.removeImage?(forKey: response.data?.profilePicture ?? "", cacheType: .all)
                print("Image upload successful!")
                errorMessage = response.message ?? "" // This is for internal logging/debugging
                print("Response: Success=\(response.status ?? false), Message=\(response.message ?? "")")
                
                if response.status ?? false {
                    // Scenario 1a: API also reports success (status is true)
                    SnackBarManager.shared.show(
                        title: "msgProfileUpdated",
                        message: response.message ?? "Your profile picture has been updated successfully!",
                        type: .success // Explicitly a success message
                    )
                } else {
                    // Scenario 1b: Network service succeeded, but API reports a logical failure (status is false)
                    SnackBarManager.shared.show(
                        title: "updateFailed",
                        message: response.message ?? "We couldn't update your profile picture. Please try again.",
                        type: .error // API reported a specific error, so it's an error type
                    )
                }
                completionHandle(response.status ?? false) // Pass the API's actual success status to your handler
                
            case .failure(let error):
                // Scenario 2: Network service itself reported a failure (e.g., connectivity, server error, parsing)
                print("Image upload failed with error: \(error.localizedDescription)")
                errorMessage = error.localizedDescription // Primarily for internal debugging/logging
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
            debugPrint("get Notification fetch success: \(response.message ?? "")")
            isLoading = false
            // 6. Process the API response.
           
            // 6. Process the API response.
            if response.status ?? false {
                // Scenario 1: API reports successful notification setting update
                self.errorMessage = response.message ?? "" // This is for internal logging/debugging
                completion(true) // Signal success

                SnackBarManager.shared.show(
                    title: "success",
                    message: response.message ?? "Notification settings updated.",
                    type: .success // Explicitly a success message
                )
            } else {
                // Scenario 2: API reports a logical failure (e.g., specific setting failed)
                self.errorMessage = response.message ?? "" // Set error message from API
                completion(false) // Signal actual failure to your handler

                SnackBarManager.shared.show(
                    title: "updateFailed",
                    message: response.message ?? "Couldn't update notification settings. Please try again.",
                    type: .error // API reported a specific error
                )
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

            if response.status ?? false, let isOn = response.data?.notificationStatus {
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
            if response.status ?? false {
                  // Scenario 1: Language update successful
//                  SnackBarManager.shared.show(
//                      title: "success",
//                      message: response.message ?? "Language updated successfully!",
//                      type: .success // Indicate success
//                  )
                  completion(true, response.message ?? "")
              } else {
                  // Scenario 2: API reported a logical failure (e.g., invalid language code)
                  SnackBarManager.shared.show(
                      title: "updateFailed",
                      message: response.message ?? "Couldn't update language. Please try again.",
                      type: .error // Indicate a specific error from the API
                  )
                  completion(false, response.message ?? "")
              }
        } catch {
            completion(false, error.localizedDescription)
        }
    }
    
}
