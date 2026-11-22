//
//  CreateAccountView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import PhotosUI
import SwiftUI
import UIKit

struct CreateAccountView: View {
    let authService: AuthServicing
    let onCreateAccount: (AuthUser) -> Void

    @FocusState private var focusedField: AuthField?
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var validationMessage: String?
    @State private var infoMessage: String?
    @State private var isSubmitting = false
    @State private var profileImage: UIImage?
    @State private var isShowingImageSourceDialog = false
    @State private var isShowingCamera = false
    @State private var isShowingPhotoLibrary = false
    @State private var selectedPhotoItem: PhotosPickerItem?

    private var isCameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                profilePhotoSection

                VStack(spacing: 16) {
                    AuthLabeledField(title: "Name") {
                        TextField("Enter Name", text: $name)
                            .textContentType(.name)
                            .focused($focusedField, equals: .name)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .email }
                    }
    
                    AuthLabeledField(title: "Email Address") {
                        AuthEmailField(text: $email, focusedField: $focusedField) {
                            focusedField = .password
                        }
                    }
    
                    AuthLabeledField(title: "Password") {
                        AuthPasswordField(
                            text: $password,
                            field: .password,
                            contentType: .newPassword,
                            focusedField: $focusedField,
                            onSubmit: submit
                        )
                    }
    
                    AuthValidationMessage(message: validationMessage)
                    AuthValidationMessage(message: infoMessage, isError: false)
                }

                AuthPrimaryButton(title: "Create Account", isFullWidth: false, isLoading: isSubmitting, action: submit)
                    .padding(.top, 16)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColors.authSurface.ignoresSafeArea())
        .navigationTitle("Create Account")
        .navigationBarTitleDisplayMode(.large)
        .authKeyboardToolbar(focusedField: $focusedField)
        .confirmationDialog("Choose Image", isPresented: $isShowingImageSourceDialog, titleVisibility: .visible) {
            if isCameraAvailable {
                Button("Camera") { isShowingCamera = true }
            }
            Button("Photo Library") { isShowingPhotoLibrary = true }
            Button("Cancel", role: .cancel) {}
        }
        .photosPicker(isPresented: $isShowingPhotoLibrary, selection: $selectedPhotoItem, matching: .images)
        .fullScreenCover(isPresented: $isShowingCamera) {
            CameraPicker(image: $profileImage)
                .ignoresSafeArea()
        }
        .onChange(of: selectedPhotoItem) { item in
            loadProfileImage(from: item)
        }
    }

    private var profilePhotoSection: some View {
        VStack(spacing: 12) {
            AuthAvatar(image: profileImage)
                .frame(maxWidth: 170)

            Button("Upload Photo") {
                focusedField = nil
                isShowingImageSourceDialog = true
            }
            .font(.body)
            .foregroundStyle(AppColors.primary)
        }
        .frame(maxWidth: .infinity)
    }

    private func loadProfileImage(from item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                await MainActor.run {
                    validationMessage = "That photo couldn't be loaded. Try another one."
                }
                return
            }
            await MainActor.run {
                profileImage = image
            }
        }
    }

    private func submit() {
        focusedField = nil
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            validationMessage = "Enter your name to continue."
            return
        }
        if let message = AuthValidator.message(email: email, password: password) {
            validationMessage = message
            return
        }
        validationMessage = nil
        infoMessage = nil
        isSubmitting = true
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        Task {
            defer { isSubmitting = false }
            do {
                switch try await authService.signUp(name: trimmedName, email: normalizedEmail, password: password) {
                case .signedIn(let user):
                    onCreateAccount(user)
                case .confirmationRequired(let email):
                    infoMessage = "We've sent a confirmation link to \(email). Open it, then come back and log in."
                }
            } catch {
                validationMessage = error.localizedDescription
            }
        }
    }
}
