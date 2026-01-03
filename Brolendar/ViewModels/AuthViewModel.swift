//
//  AuthViewModel.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation
import AuthenticationServices
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var name = ""
    @Published var isSignUpMode = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    let authService: AuthService
    
    var isAuthenticated: Bool {
        authService.isAuthenticated
    }
    
    var currentUser: User? {
        authService.currentUser
    }
    
    init(authService: AuthService = AuthService.shared) {
        self.authService = authService
    }
    
    func signUp() async {
        guard !email.isEmpty, !password.isEmpty, !name.isEmpty else {
            showError(message: "Veuillez remplir tous les champs")
            return
        }
        
        guard isValidEmail(email) else {
            showError(message: "Email invalide")
            return
        }
        
        do {
            try await authService.signUp(email: email, password: password, name: name)
        } catch {
            showError(message: error.localizedDescription)
        }
    }
    
    func signIn() async {
        guard !email.isEmpty, !password.isEmpty else {
            showError(message: "Veuillez remplir tous les champs")
            return
        }
        
        do {
            try await authService.signIn(email: email, password: password)
        } catch {
            showError(message: error.localizedDescription)
        }
    }
    
    func signInWithGoogle() async {
        do {
            try await authService.signInWithGoogle()
        } catch {
            showError(message: error.localizedDescription)
        }
    }
    
    func signInWithApple(authorization: ASAuthorization) async {
        do {
            try await authService.signInWithApple(authorization: authorization)
        } catch {
            showError(message: error.localizedDescription)
        }
    }
    
    func signOut() {
        authService.signOut()
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
}

