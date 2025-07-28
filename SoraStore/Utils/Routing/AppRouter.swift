//
//  AppRouter.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 10/06/25.
//


import SwiftUI
import Combine

class AppRouter: ObservableObject {
    // This path is for NavigationStack pushes within a *single* flow.
    // For our distinct phases (splash, onboarding, mainApp), we'll update the 'root'
    // This is more flexible for the initial transitions.
    @Published var currentRoot: AppRoute = .splash // The very first state

    // For programmatic pushes/pops within a flow (e.g., within MainApp)
    @Published var path = NavigationPath()

    // For modal presentations (sheets, fullScreenCovers)
    @Published var sheetRoute: AppRoute?
    @Published var fullScreenCoverRoute: AppRoute?
    @Published var alertRoute: AppRoute? // If you want to route alerts too

    func setRoot(_ route: AppRoute) {
        // Clear any existing navigation stack when changing major app phases
        path = NavigationPath()
        currentRoot = route
    }

    // --- Navigation within the currentRoot (e.g., within MainApp) ---
    func navigate(to route: AppRoute) {
        path.append(route)
    }

    func navigateBack() {
        path.removeLast()
    }
    
    func navigationNumberOfBack(index:Int?) {
        let steps = min(index ?? 1, path.count)
        path.removeLast(steps)
    }

    func navigateToRootOfCurrentFlow() {
        path = NavigationPath()
    }

    // --- Modal Presentation Methods ---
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

    // Add other presentation methods as needed (e.g., alerts)


    // --- View Factory (Central place to create views for routes) ---
    @ViewBuilder
    func view(for route: AppRoute) -> some View {
        switch route {
        case .splash:
            SplashView()
                .environmentObject(self) // Pass router down
        case .onboarding:
            OnboardingView()
                .environmentObject(self)
        case .changeAccount:
            ChangeAccount()
                .environmentObject(self)
        case .login:
            LoginView()
                .environmentObject(self)
        case .signup:
            CreateAccountView()
                .environmentObject(self)
        case .mainApp:
            
            BottomNavBar() // This will be your TabBar/BottomBar
                .environmentObject(self) // Pass router down to main app content
        case .myOrderView:
            MyOrderView()
                .environmentObject(self)
        case .myAddressView(fromWare: let fromWare):
            MyAddressesView(fromWare: fromWare)
                .environmentObject(self)
        case .termsAndcondationView(endPoints: let endPoints):
            TermsConditionsView(endpoints: endPoints)
                .environmentObject(self)
        case .FAQView:
            FAQView()
                .environmentObject(self)
        case .orderDetailView(orderId: let orderId):
            OrderDetailView(orderId: orderId)
                .environmentObject(self)
        case .addaddressView(addressEdit: let address, fromWare: let fromWare):
            AddNewAddressView(addressEdit: address,fromWare:fromWare)
                .environmentObject(self)
        case .productDetailView(productId: let productID, let attributesSeletedChoosen):
            ProductDetailView(productId: productID ?? 0,attributesSeletedChoosen: attributesSeletedChoosen)
                .environmentObject(self)
        case .categoryDetailview(let category):
            CategoryDetailView(category: category)
                .environmentObject(self)
           
        case .cartView(let fromWare, let index):
            CartView(fromWare: fromWare,  selectedTab: .constant(index ?? 0))
                .environmentObject(self)
        
        case .editProfile(let profiles):
            EditProfileView(profile: profiles)
                .environmentObject(self)
        case .forgetPassword:
            ForgotPasswordView() .environmentObject(self)
        case .otpVerification(let email):
            OTPVerificationView(email: email)
                .environmentObject(self)
        case .resetPasswordView(email: let email):
            ResetPasswordView(email: email)
                .environmentObject(self)
        case .paymentSuccess(payment: let payment,fromWare:let fromWare):
            PaymentSuccessView(payment: payment,fromWare: .constant(fromWare ?? "0"))
                .environmentObject(self)
        case .notificationView:
            notificationView().environmentObject(self)
        case .searchScreen:
            SearchScreen().environmentObject(self)
        case .seeAllView(id: let id, name: let name):
            SeeAllView(categoriesId: id,categoriesName: name)
                .environmentObject(self)
        case .similarProductsView(id: let id, name: let name):
            SimilarProductsView(categoriesId: id,categoriesName: name)
                .environmentObject(self)
        case .homeView(index: let index):
            HomeView(selectedTab: .constant(index ?? 0))
                .environmentObject(self)
        }
    }
}
