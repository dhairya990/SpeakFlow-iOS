//
//  AuthAvatar.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI
import UIKit

struct AuthAvatar: View {
    let image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image("AuthWelcomeAvatar")
                    .resizable()
                    .scaledToFill()
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(Circle())
        .accessibilityLabel(image == nil ? "Welcome illustration" : "Selected profile photo")
        .accessibilityHidden(image == nil)
    }
}
