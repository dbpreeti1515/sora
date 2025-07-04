//
//  AppRouter.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 10/06/25.
//


import SwiftUI
import Combine

class AppRouter: ObservableObject {
    @Published var currentRoot: AppRoute = .splash
    @Published var path = NavigationPath() // Use for pushing within a tab's stack
    @Published var sheetRoute: AppRoute?
    @Published var fullScreenCoverRoute: AppRoute?

    func setRoot(_ route: AppRoute) {
        path = NavigationPath() // Clear path when changing major root
        currentRoot = route
    }

    func navigate(to route: AppRoute) {
        path.append(route)
    }

    func navigateBack() {
        path.removeLast()
    }

    func navigateToRootOfCurrentFlow() {
        path = NavigationPath()
    }

    func presentSheet(route: AppRoute) {
        sheetRoute = route
    }

    func dismissSheet() {
        sheetRoute = nil
    }

    func presentFullScreenCover(route: AppRoute) {
        fullScreenCoverRoute = route
    }

    func dismissFullScreenCover() {
        fullScreenCoverRoute = nil
    }

    @ViewBuilder
    func view(for route: AppRoute) -> some View {
        switch route {
        case .splash: SplashView().environmentObject(self)
        case .onboarding: OnboardingView().environmentObject(self)
        case .changeAccount: ChangeAccount().environmentObject(self)
        case .login: LoginView().environmentObject(self)
        case .signup: CreateAccountView().environmentObject(self)
        case .mainApp: BottomNavBar().environmentObject(self) // This is where BottomNavBar is used
        case .myOrderView: MyOrderView().environmentObject(self)
        case .myAddressView: MyAddressesView().environmentObject(self)
        case .termsAndcondationView: TermsConditionsView().environmentObject(self)
        case .privacyPolicyView: PrivacyPoliciesView().environmentObject(self)
        case .FAQView: FAQView().environmentObject(self)
        case .aboutUsView: AboutUsView().environmentObject(self)
        case .orderDetailView: OrderDetailView().environmentObject(self)
        case .addaddressView(let editAddress): AddNewAddressView(addressEdit: editAddress).environmentObject(self)
        case .productDetailView: ProductDetailView().environmentObject(self)
        case .categoryDetailview(let categorys): CategoryDetailView(categoryDetail: categorys).environmentObject(self)
        case .cartView(let fromWare): CartView(fromWare: fromWare).environmentObject(self)
        case .forgetPassword: ForgotPasswordView().environmentObject(self)
        case .otpVerification(let email): OTPVerificationView(email: email).environmentObject(self)
        case .resetPasswordView(email: let email): ResetPasswordView(email: email).environmentObject(self)
        case .editProfileView: EditProfileView().environmentObject(self)
        case .seeAllView : SeeAllView().environmentObject(self)
        case .paymentSuccessView:
            PaymentSuccessView().environmentObject(self)
        case .notificationView :
            notificationView().environmentObject(self)
        }
    }
}
