//
//  AuthValidator.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import Foundation

enum AuthValidator {
    static func message(email: String, password: String) -> String? {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalizedEmail.contains("@") && normalizedEmail.contains(".") else {
            return "Enter a valid email address."
        }
        guard password.count >= 8 else {
            return "Use a password with at least 8 characters."
        }
        return nil
    }
}
