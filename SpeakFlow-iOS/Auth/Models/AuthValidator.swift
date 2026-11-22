//
//  AuthValidator.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import Foundation

enum AuthValidator {
    static func isValidEmail(_ email: String) -> Bool {
        let parts = email.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: "@")
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".") && !parts[1].hasSuffix(".")
    }

    static func message(email: String, password: String) -> String? {
        guard isValidEmail(email) else {
            return "Enter a valid email address."
        }
        guard password.count >= 8 else {
            return "Use a password with at least 8 characters."
        }
        return nil
    }
}
