//
//  LoginView.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showSignUp = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Logo ou titre
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    Text("Brolendar")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Trouvez vos créneaux communs")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 60)
                
                Spacer()
                
                if showSignUp {
                    signUpForm
                } else {
                    signInForm
                }
                
                Spacer()
                
                // Boutons de connexion sociale
                VStack(spacing: 12) {
                    SignInWithAppleButton(
                        onRequest: { request in
                            request.requestedScopes = [.fullName, .email]
                        },
                        onCompletion: { result in
                            if case .success(let authorization) = result {
                                Task {
                                    await authViewModel.signInWithApple(authorization: authorization)
                                }
                            }
                        }
                    )
                    .frame(height: 50)
                    .cornerRadius(8)
                    
                    Button(action: {
                        Task {
                            await authViewModel.signInWithGoogle()
                        }
                    }) {
                        HStack {
                            Image(systemName: "globe")
                            Text("Continuer avec Google")
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal)
                
                // Basculer entre connexion et inscription
                Button(action: {
                    withAnimation {
                        showSignUp.toggle()
                    }
                }) {
                    Text(showSignUp ? "Déjà un compte ? Se connecter" : "Pas encore de compte ? S'inscrire")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                .padding(.bottom, 20)
            }
            .padding()
            .alert("Erreur", isPresented: $authViewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(authViewModel.errorMessage)
            }
        }
    }
    
    private var signInForm: some View {
        VStack(spacing: 16) {
            TextField("Email", text: $authViewModel.email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
            
            SecureField("Mot de passe", text: $authViewModel.password)
                .textFieldStyle(.roundedBorder)
            
            Button(action: {
                Task {
                    await authViewModel.signIn()
                }
            }) {
                Text("Se connecter")
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding(.horizontal)
    }
    
    private var signUpForm: some View {
        VStack(spacing: 16) {
            TextField("Nom", text: $authViewModel.name)
                .textFieldStyle(.roundedBorder)
            
            TextField("Email", text: $authViewModel.email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
            
            SecureField("Mot de passe", text: $authViewModel.password)
                .textFieldStyle(.roundedBorder)
            
            Button(action: {
                Task {
                    await authViewModel.signUp()
                }
            }) {
                Text("S'inscrire")
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    LoginView()
}

