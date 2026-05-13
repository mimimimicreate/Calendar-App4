//
//  WelcomeView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/12/26.
//

import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSignUp = false
    @State private var showLogin = false
    @State private var animateIn = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.55, green: 0.80, blue: 1.0),
                    Color(red: 0.35, green: 0.65, blue: 0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Decorative circles
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 280)
                .offset(x: -100, y: -200)
            Circle()
                .fill(Color.white.opacity(0.06))
                .frame(width: 200)
                .offset(x: 140, y: 280)
            
            VStack(spacing: 0) {
                Spacer()
                
                // Calendar card
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(.white)
                        .shadow(color: .black.opacity(0.15), radius: 30, x: 0, y: 10)
                        .frame(width: 220, height: 220)
                    
                    VStack(spacing: 4) {
                        // Mini calendar header
                        HStack {
                            ForEach(["S","M","T","W","T","F","S"], id: \.self) { d in
                                Text(d)
                                    .font(.system(size: 9, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .foregroundStyle(Color(red: 0.4, green: 0.6, blue: 0.9))
                            }
                        }
                        .padding(.horizontal, 12)
                        
                        // Mini grid
                        let days = (1...28).map { $0 }
                        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
                        LazyVGrid(columns: columns, spacing: 2) {
                            ForEach(days, id: \.self) { d in
                                ZStack {
                                    if d == 12 {
                                        Circle()
                                            .fill(Color(red: 0.4, green: 0.65, blue: 0.95))
                                            .frame(width: 22, height: 22)
                                    }
                                    Text("\(d)")
                                        .font(.system(size: 9, weight: d == 12 ? .bold : .regular))
                                        .foregroundStyle(d == 12 ? .white : Color(red: 0.3, green: 0.3, blue: 0.4))
                                }
                                .frame(width: 22, height: 22)
                            }
                        }
                        .padding(.horizontal, 10)
                        
                        // Dot indicators
                        HStack(spacing: 3) {
                            Circle().fill(Color(red: 0.9, green: 0.4, blue: 0.4)).frame(width: 5, height: 5)
                            Circle().fill(Color(red: 0.4, green: 0.7, blue: 0.4)).frame(width: 5, height: 5)
                            Circle().fill(Color(red: 0.4, green: 0.6, blue: 0.95)).frame(width: 5, height: 5)
                        }
                        .padding(.top, 2)
                    }
                }
                .scaleEffect(animateIn ? 1 : 0.7)
                .opacity(animateIn ? 1 : 0)
                
                Spacer().frame(height: 40)
                
                // App title
                VStack(spacing: 6) {
                    Text("Chronicle")
                        .font(.custom("Georgia-Italic", size: 46))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                    
                    Text("Your life, beautifully organized")
                        .font(.system(size: 16, weight: .light))
                        .foregroundStyle(.white.opacity(0.88))
                        .tracking(0.5)
                }
                .offset(y: animateIn ? 0 : 20)
                .opacity(animateIn ? 1 : 0)
                
                Spacer().frame(height: 60)
                
                // Buttons
                VStack(spacing: 14) {
                    Button {
                        showSignUp = true
                    } label: {
                        Text("Sign Up")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(red: 0.55, green: 0.80, blue: 1.0))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(.white.opacity(0.5), lineWidth: 1.5)
                                    )
                            )
                            .foregroundStyle(.white)
                    }
                    
                    Button {
                        showLogin = true
                    } label: {
                        Text("Login")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(red: 0.2, green: 0.45, blue: 0.8))
                            )
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 36)
                .offset(y: animateIn ? 0 : 30)
                .opacity(animateIn ? 1 : 0)
                
                Spacer().frame(height: 60)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.2)) {
                animateIn = true
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView()
        }
        .sheet(isPresented: $showLogin) {
            LoginView()
        }
    }
}

struct SignUpView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 52))
                            .foregroundStyle(Color(red: 0.4, green: 0.65, blue: 0.95))
                        Text("Create Account")
                            .font(.custom("Georgia-Bold", size: 28))
                        Text("Start organizing your life")
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Fields
                    VStack(spacing: 14) {
                        AuthTextField(label: "Full Name", text: $name, icon: "person")
                        AuthTextField(label: "Email", text: $email, icon: "envelope")
                        AuthTextField(label: "Password", text: $password, icon: "lock", isSecure: true)
                        AuthTextField(label: "Confirm Password", text: $confirmPassword, icon: "lock.shield", isSecure: true)
                    }
                    .padding(.horizontal, 24)
                    
                    // Sign up button
                    Button {
                        appState.currentUser = UserAccount(name: name.isEmpty ? "User" : name, email: email.isEmpty ? "user@example.com" : email)
                        appState.isLoggedIn = true
                        dismiss()
                    } label: {
                        Text("Create Account")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(LinearGradient(colors: [Color(red: 0.4, green: 0.65, blue: 0.95), Color(red: 0.2, green: 0.45, blue: 0.8)], startPoint: .leading, endPoint: .trailing))
                            )
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Image(systemName: "calendar")
                            .font(.system(size: 52))
                            .foregroundStyle(Color(red: 0.4, green: 0.65, blue: 0.95))
                        Text("Welcome Back")
                            .font(.custom("Georgia-Bold", size: 28))
                        Text("Sign in to your account")
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 14) {
                        AuthTextField(label: "Email", text: $email, icon: "envelope")
                        AuthTextField(label: "Password", text: $password, icon: "lock", isSecure: true)
                    }
                    .padding(.horizontal, 24)
                    
                    Button {
                        appState.currentUser = UserAccount(name: "User", email: email.isEmpty ? "user@example.com" : email)
                        appState.isLoggedIn = true
                        dismiss()
                    } label: {
                        Text("Login")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(red: 0.2, green: 0.45, blue: 0.8))
                            )
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 24)
                    
                    // Quick demo login
                    Button("Continue without account") {
                        appState.currentUser = UserAccount(name: "Guest", email: "guest@chronicle.app")
                        appState.isLoggedIn = true
                        dismiss()
                    }
                    .font(.system(size: 15))
                    .foregroundStyle(Color(red: 0.4, green: 0.6, blue: 0.9))
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct AuthTextField: View {
    let label: String
    @Binding var text: String
    let icon: String
    var isSecure: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color(red: 0.4, green: 0.65, blue: 0.95))
                .frame(width: 20)
            if isSecure {
                SecureField(label, text: $text)
            } else {
                TextField(label, text: $text)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}
