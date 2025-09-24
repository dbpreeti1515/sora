//
//  EditProfileView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 16/06/25.
//

import SwiftUI
import PhotosUI


// MARK: - EditProfileView
import SwiftUI
import UIKit // For UIScreen.main.bounds.size.width

struct EditProfileView: View {
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phoneNumber: String = ""
    @State private var countryCode: String = "+965"
    
    var w = UIScreen.main.bounds.size.width
    // Removed 'var profile:ProfileResponseModel?' from here.
    // It's better managed within the ViewModel and accessed via @StateObject.
    
    @StateObject private var viewModel = UserProfileVideModel() // Ensure this ViewModel is correctly defined
    
    @State private var profileImage: UIImage? = nil // Will hold the selected/captured image
    
    @State private var showingImagePicker: Bool = false
    @State private var imagePickerSourceType: UIImagePickerController.SourceType = .photoLibrary
    
    @State private var showingActionSheet: Bool = false // For older iOS (pre-iOS 15)
    @State private var showingConfirmationDialog: Bool = false // For iOS 15+
    
    @EnvironmentObject var router: AppRouter
    var profile:ProfileResponseModel?
    @State var showModal = false // delete account
    @State private var overlayOpacity: Double = 1.0
    // Calculate the approximate height of your fixed button area
    // This includes two buttons, their spacing, and padding below them.
    // w * 0.18 (button height) * 2 (for two buttons) + 16 (spacing) + 20 (bottom padding)
    let fixedButtonAreaHeight: CGFloat = (UIScreen.main.bounds.width * 0.18 * 2) + 16

    var body: some View {
        ZStack {
        ZStack { // This ZStack is crucial for layering content
            VStack(spacing: 16) { // Main content VStack for Header and ScrollView
                HeaderView(title: "editProfile")
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Profile image and edit button
                        ZStack {
                            if let uiImage = profileImage { // Using uiImage for clarity
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: w * 0.235, height: w * 0.235)
                                    .background(AppColors.buttonBgLightColor)
                                    .clipShape(Circle())
                                    .shadow(radius: 2)
                            } else if let imageUrl = viewModel.profile?.data?.profilePicture, !imageUrl.isEmpty {
                                ImageViewDetails(urlString: imageUrl, placeholderImage: "placeholder_image")
                                    .scaledToFill()
                                    .frame(width: w * 0.235, height: w * 0.235)
                                    .background(AppColors.buttonBgLightColor)
                                    .clipShape(Circle())
                                    .shadow(radius: 2)
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(AppColors.buttonBgLightColor)
                                        .frame(width: w * 0.235, height: w * 0.235)
                                    Image("imgUserName")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.135, height: w * 0.135)
                                        .background(AppColors.buttonBgLightColor)
                                        .clipShape(Circle())
                                }
                            }
                            
                            // Edit Button (camera icon)
                            Button(action: {
                                if #available(iOS 15.0, *) {
                                    showingConfirmationDialog = true
                                } else {
                                    showingActionSheet = true
                                }
                            }) {
                                Image("imgCamera")
                                    .resizable()
                                    .fixedSize()
                                    .frame(width: w * 0.064, height: w * 0.064)
                                    .foregroundColor(.white)
                                    .padding(2)
                                    .background(Circle().fill(AppColors.primary))
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: 2)
                                    )
                                    .shadow(radius: 1)
                            }
                            .offset(x: w * 0.172 / 3, y: w * 0.292 / 3) // Fine-tune position if needed
                        }
                        
                        // User info fields
                        VStack(alignment: .center, spacing: 6) {
                            InputField(icon: "imgUserName", placeholder: TextUtils.AuthKey.kFullName, fieldType: .fullName, text: $name, validationMessage: $viewModel.validationMessage, validationField: $viewModel.validationField)
                            Spacer(minLength: 6)
                            
                            PhoneNumberView(countryCode: $countryCode,
                                            fieldType: .phoneNumber,
                                            mobPhoneNumber: $phoneNumber,
                                            validationMessage: $viewModel.validationMessage,
                                            validationField: $viewModel.validationField)
                            Spacer(minLength: 6)
                            InputField(icon: "imgEmail", placeholder: TextUtils.AuthKey.kemail, fieldType: .email, text: $email,
                                       keyboardType: .emailAddress, validationMessage: $viewModel.validationMessage, validationField: $viewModel.validationField)
                        }
                        
                        // IMPORTANT: Add padding to the bottom of the ScrollView's content
                        // This ensures content scrolls above the fixed buttons.
                        Spacer()
                            .frame(height: fixedButtonAreaHeight) // Use the calculated height
                    }
                    .padding(.horizontal) // Apply horizontal padding to the scrollable content
                }
                
            }
            .background(Color.white.edgesIgnoringSafeArea(.all)) // Apply background to the entire view behind the overlay
            
            // --- Fixed Buttons at the bottom - Layered on top in ZStack ---
            VStack(spacing: 16) {
                CustomButton(title: "update", height: w * 0.18, fontWeight: .bold) {
                    ValidationManager.shared.hideKeyboard()
                    //overlayOpacity = 0.8
                  //  viewModel.isLoading = true
                    Task {
                        // Corrected call to uploadImage for ViewModel usage
                        uploadImage() // Calls the wrapper function which interacts with ViewModel
                    }
                    
                    
//                      DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
//                          withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
//                              overlayOpacity = 0.0 // Start the fade-out animation
//                          }
//
//                          // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
//                          // This duration should match or be slightly longer than the 'withAnimation' duration.
//                          DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
//                              viewModel.isLoading = false // Remove the loader entirely
//                          }
//                      }
                }
                
                CustomButton(title: "editDeleteAccount", titleColor: Color.red, backgroundColor: AppColors.buttonBgLightColor, height: w * 0.18, fontWeight: .bold) {
                    ValidationManager.shared.hideKeyboard()
                    showModal = true
                }
                .buttonStyle(PlainButtonStyle())
                //                .sheet(isPresented: $showModal) {
                //
                //
                //                }
            }
            .padding(.horizontal) // Apply horizontal padding to the button container
            .padding(.bottom, 20) // Padding from the bottom safe area
            .background(Color.white) // Solid background for the fixed button area
            //.shadow(radius: 5) // Optional: add a subtle shadow
            .frame(maxWidth: .infinity) // Make the button area span the full width
            .frame(maxHeight: .infinity, alignment: .bottom) // Pin this VStack to the bottom of the ZStack
            .ignoresSafeArea(.keyboard, edges: .bottom) // THIS IS KEY: Make the buttons move up with the keyboard
            
            
            
            if showModal {
                DeleteAccountView(isShowingDeleteConfirmation: $showModal) {
                    print("Delete account action performed!")
                    
                    Task {
                        viewModel.isLoading = true     // Show loader initially
                        overlayOpacity = 0.8
                        
                        await viewModel.deleteAccount { status in
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                                withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                                    overlayOpacity = 0.0 // Start the fade-out animation
                                }

                                // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                                // This duration should match or be slightly longer than the 'withAnimation' duration.
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                                    viewModel.isLoading = false // Remove the loader entirely
                                }
                            }
                            
                            if status {
                                SessionManager.shared.logout()
                                LocalizationManager.shared.changeLanguage(to: "en")
                                router.setRoot(.changeAccount)
                            } else {
                                // Handle deletion failure, e.g., show a SnackBar
                                SnackBarManager.shared.show(title: "Error", message: viewModel.errorMessage, type: .error)
                            }
                        }
                   

                    }
                }
                .transition(.opacity.animation(.easeOut(duration: 0.2)))
            }
        }
            
            if  viewModel.isLoading {
                Color.white
                    .ignoresSafeArea()
                    .opacity(overlayOpacity) // Apply opacity to the entire overlay
                    .overlay(
                        VStack {
                            LottieView1(localizationManager.currentLanguage == "ar" ? "loaderArabic" : "loading_animation")
                                .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                               
                        }
                    )
                    .transition(.opacity) // This transition applies when 'newLoader' changes
                    .zIndex(1)
            }
            
            
    }
        .enableSwipeBack()
        // MARK: Modifiers for Image Picker and Confirmation Dialogs (outside ZStack)
        .sheet(isPresented: $showingImagePicker) {
            LegacyUIImagePicker(selectedImage: $profileImage, sourceType: imagePickerSourceType)
        }
        .actionSheet(isPresented: $showingActionSheet) {
            ActionSheet(title: Text("Select Photo"), message: Text("Choose your profile picture"), buttons: [
                .default(Text("Photo Library")) {
                    self.imagePickerSourceType = .photoLibrary
                    self.showingImagePicker = true
                },
                .default(Text("Camera")) {
                    self.imagePickerSourceType = .camera
                    self.showingImagePicker = true
                },
                .cancel()
            ])
        }
        .confirmationDialog("Select Photo", isPresented: $showingConfirmationDialog, titleVisibility: .visible) {
                  Button("Photo Library") {
                      self.imagePickerSourceType = .photoLibrary
                      self.showingImagePicker = true
                  }
                  Button("Camera") {
                      self.imagePickerSourceType = .camera
                      self.showingImagePicker = true
                  }
        }
  
        .navigationBarBackButtonHidden()
        // Removed the safeAreaInset from top, as the ZStack structure handles safe areas implicitly better.
        
        .onAppear {
            viewModel.isLoading = true     // Show loader initially
            overlayOpacity = 0.8 // Ensure full opacity at the start
            // Initial load from the ViewModel's profile if already available
            if let initialProfileData = profile?.data {
                name = initialProfileData.name ?? ""
                email = initialProfileData.email ?? ""
                phoneNumber = initialProfileData.phoneNumber ?? ""
                if let countryCodes = initialProfileData.countryCode, !countryCodes.isEmpty {
                    countryCode = countryCodes
                } else {
                    countryCode = "+966"
                }
                
            }
            
      
            // Fetch the latest profile data on appear
            Task {
                await viewModel.getUserProfile { status in
                    if status, let fetchedProfileData = viewModel.profile?.data {
                        // Only update if the fetch was successful
                        name = fetchedProfileData.name ?? ""
                        email = fetchedProfileData.email ?? ""
                        phoneNumber = fetchedProfileData.phoneNumber ?? ""
                        if let countryCodes = fetchedProfileData.countryCode, !countryCodes.isEmpty {
                            countryCode = countryCodes
                        } else {
                            countryCode = "+966"
                        }
                    } else {
                        // Handle error in fetching profile data
                        SnackBarManager.shared.show(title: "Error", message: viewModel.errorMessage, type: .error)
                    }
                }
                
                
              
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                    withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                        overlayOpacity = 0.0 // Start the fade-out animation
                    }

                    // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                    // This duration should match or be slightly longer than the 'withAnimation' duration.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                        viewModel.isLoading = false // Remove the loader entirely
                    }
                }
            }
        }
    }
    
    // Helper function to call ViewModel's upload logic
    func uploadImage() {
        let imageData = profileImage?.pngData() // Get PNG data from UIImage
        
        viewModel.uploadProfile(email: email, name: name, mobile: phoneNumber, countryCode: countryCode, profileData: imageData) { status in
            debugPrint("Upload status: \(status)")
            if status {
                router.navigateBack() // Navigate back on success
                SnackBarManager.shared.show(title: "success", message: "profileupdate", type: .success)
            } else {
                SnackBarManager.shared.show(title: "Error", message: viewModel.errorMessage, type: .error)
            }
        }
    }
}

// MARK: - UIImagePickerController Bridge for SwiftUI
// Renamed to LegacyUIImagePicker to avoid ambiguity with other potential ImagePicker types.
struct LegacyUIImagePicker: UIViewControllerRepresentable {
    @Environment(\.presentationMode) var presentationMode
    @Binding var selectedImage: UIImage?
    var sourceType: UIImagePickerController.SourceType // .camera or .photoLibrary

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator // Set the coordinator as the delegate
        picker.sourceType = sourceType // Set camera or photo library
        picker.allowsEditing = true // Allow user to crop/edit the image
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
        // No updates needed for UIImagePickerController once it's created
    }

    // This class acts as the delegate for UIImagePickerController
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        var parent: LegacyUIImagePicker // Changed from ImagePicker

        init(_ parent: LegacyUIImagePicker) { // Changed from ImagePicker
            self.parent = parent
        }

        // Called when an image is selected or captured
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            // Get the edited image if available, otherwise the original image
            if let uiImage = info[.editedImage] as? UIImage {
                parent.selectedImage = uiImage
            } else if let uiImage = info[.originalImage] as? UIImage {
                parent.selectedImage = uiImage
            }
            parent.presentationMode.wrappedValue.dismiss() // Dismiss the picker
        }

        // Called if the user cancels the picker
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss() // Dismiss the picker
        }
    }
}





struct EditProfileView_Previews: PreviewProvider {
    static var previews: some View {
        EditProfileView()
    }
}


