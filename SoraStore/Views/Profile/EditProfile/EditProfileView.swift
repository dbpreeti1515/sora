//
//  EditProfileView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 16/06/25.
//

import SwiftUI
import PhotosUI


// MARK: - EditProfileView
struct EditProfileView: View {
    @State private var name: String = "Leslie Alexander"
    @State private var email: String = "lesliealexandar@mail.com"
    @State private var phoneNumber: String = "(308) 555-0121"
    @State private var countryCode: String = "+91"
    var w = UIScreen.main.bounds.size.width
    var profile:ProfileResponseModel?
    @StateObject private var viewModel = UserProfileVideModel()
    
    @State private var profileImage: UIImage? = nil // Will hold the selected/captured image

    @State private var showingImagePicker: Bool = false
    @State private var imagePickerSourceType: UIImagePickerController.SourceType = .photoLibrary

    @State private var showingActionSheet: Bool = false // For older iOS (pre-iOS 15)
    @State private var showingConfirmationDialog: Bool = false // For iOS 15+
    
    @State private var errorMessageShow: Bool = false // error message
    
    @EnvironmentObject var router: AppRouter
    
    @State var showModal = false // delete account
    
    var body: some View {
        VStack {
            if viewModel.isLoading {
                LoaderView()
            }else {
                VStack {
                    HeaderView(title: "Edit Profile")
                    VStack(spacing:24) {
                        ZStack {
                            // Profile image
                            if let profile = profileImage {
                                Image(uiImage: profile) // Replace with actual image name or URL
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: w * 0.235, height: w * 0.235)
                                    .background(AppColors.buttonBgLightColor)
                                    .clipShape(Circle())
                                    .shadow(radius: 2)
                            } else if let imageUrl = profile?.data.profilePicture, !imageUrl.isEmpty {
                                ImageView(urlString: imageUrl)
                                
                                    .scaledToFill()
                                    .frame(width: w * 0.235, height: w * 0.235)
                                    .background(AppColors.buttonBgLightColor)
                                    .clipShape(Circle())
                                    .shadow(radius: 2)
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(AppColors.buttonBgLightColor) // Light brown/beige color
                                        .frame(width: w * 0.235, height: w * 0.235) // Adjust size as needed
                                    Image("imgUserName") // Replace with actual image name or URL
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.135, height: w * 0.135)
                                        .background(AppColors.buttonBgLightColor)
                                        .clipShape(Circle())
                                    
                                }
                            }
                            
                            // Edit Button (for changing profile picture)
                            Button(action: {
                                if #available(iOS 15.0, *) {
                                    showingConfirmationDialog = true
                                } else {
                                    showingActionSheet = true
                                }
                            }) {
                                Image(systemName: "camera.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: w * 0.03, height: w * 0.03)
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(Circle().fill(AppColors.primary))  // Solid background color
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: 2) // White border around the circle
                                    )
                                    .shadow(radius: 2)
                            }
                            .offset(x: w * 0.172 / 3, y: w * 0.292 / 3) // Fine-tune position if needed
                        }
                        
                        // User info fields
                        VStack(alignment: .center, spacing: 12) {
                            // Name field
                            
                            InputFieldImageFirst(icon: "imgUserName", placeholder: TextUtils.AuthKey.kFullName, text: $name,isEdittable: false)
                            // Phone number with flag
                            PhoneNumberView(countryCode: $countryCode, mobPhoneNumber:  $phoneNumber)
                            
                            // Email field
                            InputFieldImageFirst(icon: "imgEmail", placeholder: TextUtils.AuthKey.kemail, text: $email,isEdittable: true).keyboardType(.emailAddress)
                            
                            
                        }
                    }
                    .padding(.horizontal)
                    Spacer()
                    // Update Button
                    VStack (spacing: 16) {
                        CustomButton(title: "Update" , height: w * 0.18 , fontWeight: .bold) {
                            Task {
                                 uploadImage()
                            }
                        }
                        // Delete account
                        
                        CustomButton(title: "Delete account?"  , titleColor: Color.red, backgroundColor: AppColors.buttonBgLightColor ,height: w * 0.18 , fontWeight: .bold) {
                            showModal = true
                        }
                        .buttonStyle(PlainButtonStyle()) // so button looks like normal list row
                        .sheet(isPresented: $showModal) {
                            DeleteAccountView(isShowingDeleteConfirmation: $showModal) {
                                print("Delete account action performed!")
                                Task {
                                    await viewModel.deleteAccount { status in
                                        if status {
                                            SessionManager.shared.logout()
                                            router.setRoot(.changeAccount)
                                        }
                                    }
                                }
                                // You would put your actual account deletion logic here
                            }
                         }
                    }
                    .padding(.horizontal , 25)
                }
            }
        }
        .toast(
           message: viewModel.errorMessage,
           image: nil,
           backgroundColor: .black,
           isShowing: $errorMessageShow
        )
 
        .background(Color.white.edgesIgnoringSafeArea(.all))
          // MARK: Sheet for ImagePicker
          .sheet(isPresented: $showingImagePicker) {
              LegacyUIImagePicker(selectedImage: $profileImage, sourceType: imagePickerSourceType) // Changed from ImagePicker
          }
          // MARK: Action Sheet (iOS 14 and earlier)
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
          // MARK: Confirmation Dialog (iOS 15 and later)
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
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.white
                .frame(height: 0)
                .background(Color.white)
                .padding(.horizontal, h * 0.02)
        }
        .onAppear {
            if let profile = profile?.data {
                name = profile.name
                email = profile.email
                phoneNumber = profile.phoneNumber
            }
            Task {
                await viewModel.getUserProfile { status in
                    
                    if let profile = viewModel.profile?.data {
                        name = profile.name
                        email = profile.email
                        phoneNumber = profile.phoneNumber
                    }
                }
            }
        }
    }
    
    func uploadImage() {
        errorMessageShow = false
        let imageData = profileImage?.pngData()
         viewModel.uploadProfile(email: email, name: name, mobile: phoneNumber, countryCode: countryCode, profileData: imageData) { status in
            debugPrint(status)
            errorMessageShow = true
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


// MARK: - InputFieldImageFirst View
struct InputFieldImageFirst: View {
    var icon: String
    var placeholder: String
    @Binding var text: String
    var fontSize: CGFloat = 16
    let width = UIScreen.main.bounds.width
    var isEdittable:Bool = true
    

    var body: some View {
        HStack {
            Image(icon)
                .foregroundColor(AppColors.primary)
                .scaledToFit()
                .frame(width: width * 0.054, height: width * 0.054)
                .padding(.leading, 12)
          
                TextField(placeholder, text: $text)
                .font(.custom("Montserrat", size: width * 0.04))
                .fontWeight(.medium)
                .padding()
                .disabled(isEdittable)
                .frame(height: width * 0.16)
        }
        .background(AppColors.textFieldBgColor)
        .frame(height: width * 0.16)
        .cornerRadius(20)
    }
}
