//
//  AuthService.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation
import AuthenticationServices
import Combine

@MainActor
class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let userDefaults = UserDefaults.standard
    private let userKey = "currentUser"
    
    init() {
        loadCurrentUser()
    }
    
    // MARK: - Email/Password Authentication
    
    func signUp(email: String, password: String, name: String) async throws {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter l'appel API backend
        // Pour l'instant, simulation locale
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 seconde
        
        let user = User(
            id: UUID().uuidString,
            email: email,
            name: name,
            profileImageURL: nil,
            authProvider: .email,
            createdAt: Date()
        )
        
        currentUser = user
        isAuthenticated = true
        saveCurrentUser(user)
        isLoading = false
    }
    
    func signIn(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter l'appel API backend
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let user = User(
            id: UUID().uuidString,
            email: email,
            name: "Utilisateur",
            profileImageURL: nil,
            authProvider: .email,
            createdAt: Date()
        )
        
        currentUser = user
        isAuthenticated = true
        saveCurrentUser(user)
        isLoading = false
    }
    
    // MARK: - Google Sign-In
    
    func signInWithGoogle() async throws {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter Google Sign-In SDK
        // Nécessite l'ajout de GoogleSignIn SDK
        
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let user = User(
            id: UUID().uuidString,
            email: "user@gmail.com",
            name: "Google User",
            profileImageURL: nil,
            authProvider: .google,
            createdAt: Date()
        )
        
        currentUser = user
        isAuthenticated = true
        saveCurrentUser(user)
        isLoading = false
    }
    
    // MARK: - Apple Sign-In
    
    func signInWithApple(authorization: ASAuthorization) async throws {
        isLoading = true
        errorMessage = nil
        
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            throw AuthError.invalidCredential
        }
        
        let userIdentifier = appleIDCredential.user
        let email = appleIDCredential.email
        let fullName = appleIDCredential.fullName
        
        let name = [fullName?.givenName, fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")
        
        // TODO: Implémenter l'appel API backend avec le token
        let user = User(
            id: userIdentifier,
            email: email ?? "apple@icloud.com",
            name: name.isEmpty ? nil : name,
            profileImageURL: nil,
            authProvider: .apple,
            createdAt: Date()
        )
        
        currentUser = user
        isAuthenticated = true
        saveCurrentUser(user)
        isLoading = false
    }
    
    // MARK: - Sign Out
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        userDefaults.removeObject(forKey: userKey)
    }
    
    // MARK: - Private Methods
    
    private func saveCurrentUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            userDefaults.set(encoded, forKey: userKey)
        }
    }
    
    private func loadCurrentUser() {
        if let data = userDefaults.data(forKey: userKey),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
            isAuthenticated = true
        }
    }
}

enum AuthError: LocalizedError {
    case invalidCredential
    case networkError
    case invalidEmail
    case weakPassword
    
    var errorDescription: String? {
        switch self {
        case .invalidCredential:
            return "Identifiants invalides"
        case .networkError:
            return "Erreur réseau"
        case .invalidEmail:
            return "Email invalide"
        case .weakPassword:
            return "Mot de passe trop faible"
        }
    }
}

