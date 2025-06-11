//
//  Function.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 15/05/25.
//

import SwiftUI

struct ProfileImageView: View {
    let defaultImageName: String
    let size: CGFloat
    let image: UIImage?   // Accept selected image from parent
    let onEdit: () -> Void
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if let uiImage = image {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.blue, lineWidth: 2))
            } else {
                Image(defaultImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.blue, lineWidth: 2))
            }
            
            Button(action: onEdit) {
                ZStack {
                    Circle()
                        .fill(AppColors.primary)
                        .frame(width: size * 0.36, height: size * 0.4)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    
                    Image(ImageUtils.wellcomeImages.camera)
                        .resizable()
                        .scaledToFit()
                        .clipShape(Circle())
                        .frame(width: 25)
                       
//                            .background(AppColors.primary)
//                            .foregroundColor(AppColors.primary)
                        
//                            .font(.system(size: size * 0.))
                }
            }
            .offset(x: size * 0.05, y: size * 0.05)
        }
        .frame(width: size, height: size)
    }
}





struct ImagePicker: UIViewControllerRepresentable {
@Binding var image: UIImage?
@Environment(\.presentationMode) var presentationMode

class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    let parent: ImagePicker
    init(_ parent: ImagePicker) { self.parent = parent }

    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let uiImage = info[.originalImage] as? UIImage {
            parent.image = uiImage
        }
        parent.presentationMode.wrappedValue.dismiss()
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        parent.presentationMode.wrappedValue.dismiss()
    }
}

func makeCoordinator() -> Coordinator { Coordinator(self) }

func makeUIViewController(context: Context) -> UIImagePickerController {
    let picker = UIImagePickerController()
    picker.delegate = context.coordinator
    return picker
}

func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
}
