//
//  ProfileHeaderView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 16/06/25.
//

import SwiftUI

struct ProfileHeaderView: View {
    @StateObject private var viewModel = UserProfileVideModel()
    @EnvironmentObject var router : AppRouter
    var body: some View {
        VStack {
            if let profileData = viewModel.profile?.data {
                HStack(spacing: w * 0.02134) {
                    ImageViewDetails(urlString:  profileData.profilePicture ?? "", placeholderImage: ImageUtils.wellcomeImages.dummy)
                        .scaledToFill()
                        .frame(width: w * 0.11, height: w * 0.11)
                        .background(AppColors.buttonBgLightColor)
                        .clipShape(Circle())
                        .onTapGesture {
                            router.navigate(to: .editProfile(profile: viewModel.profile))
                        }
                       
                    
                    VStack(alignment: .leading, spacing: w * 0.02134) {
                        
                        MyMontserratText(text: profileData.name?.capitalized ?? ""
                                         ,fontSize: w * 0.0427,
                                         color: .black,
                                         fontWeight: .medium)
                        if let phoneNumber = profileData.phoneNumber, !phoneNumber.isEmpty {
                            MyMontserratText(text: (profileData.countryCode ?? "") + " " + phoneNumber
                                             ,fontSize: w * 0.0374,
                                             color: .black,
                                             fontWeight: .medium)
                        }
                    
                    }
                    Spacer()
                    
                    Button(action: {
                        // Edit profile action
                        router.navigate(to: .editProfile(profile: viewModel.profile))
                    }) {
                        Image(ImageUtils.ProfileScreen.pensil)
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.0535, height: h * 0.0247)
                            .foregroundColor(AppColors.primary)
                    }
                }
               
            } else {
                ShimmerProfileHeaderView()
            }
        }
        
        .onAppear {
            Task {
                await viewModel.getUserProfile { staus in
                    
                }
            }
        }
    }
}


// MARK: - ShimmerProfileHeaderView (New Helper View)
struct ShimmerProfileHeaderView: View {
    private let w = UIScreen.main.bounds.width
    private let h = UIScreen.main.bounds.height

    var body: some View {
        HStack(spacing: w * 0.05) {
            // MARK: - Image Placeholder
            Circle() // For profile picture, use a circle
                .fill(Color.gray.opacity(0.3))
                .frame(width: w * 0.18, height: w * 0.18)
                .shimmer()
            
            // MARK: - Details Section Placeholder (Name & Phone Number)
            VStack(alignment: .leading, spacing: h * 0.005) {
                // Name Placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: w * 0.4, height: 20) // Adjust width to mimic name length
                    .shimmer()
                
                // Phone Number Placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: w * 0.3, height: 16) // Adjust width to mimic phone number length
                    .shimmer()
            }
            
            Spacer() // Pushes content to sides
            
            // MARK: - Edit Button Placeholder (Pencil Icon)
            Circle() // Or RoundedRectangle, depending on what the pencil image actually is
                .fill(AppColors.primary.opacity(0.2)) // Mimics the button's background color
                .frame(width: w * 0.08, height: w * 0.08) // Matches button size
                .shimmer()
        }
        .padding(.horizontal, w * 0.04) // Apply padding similar to actual view
        .padding(.vertical, 8) // Add some vertical padding for visual separation
    }
}
