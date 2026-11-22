//
//  AssessmentOnboardingView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct AssessmentOnboardingView: View {
    let onComplete: (_ childAge: Int) -> Void

    @State private var path: [AssessmentStep] = []
    @State private var dateOfBirth = Date()

    var body: some View {
        NavigationStack(path: $path) {
            introStep
                .navigationDestination(for: AssessmentStep.self) { step in
                    switch step {
                    case .dateOfBirth:
                        dateOfBirthStep
                    case .quickTestIntro:
                        quickTestIntroStep
                    }
                }
        }
        .tint(AppColors.primary)
        .environment(\.colorScheme, .light)
    }

    private var introStep: some View {
        AssessmentStepLayout(
            title: "Start your child assessment",
            message: "This test will give you a starting for proper intervention and support for your child",
            onNext: { path.append(.dateOfBirth) }
        ) {
            AssessmentImageCarousel(imageNames: ["AssessmentCarousel1", "AssessmentCarousel2"])
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var dateOfBirthStep: some View {
        AssessmentStepLayout(
            title: "Enter the DOB of your child",
            message: nil,
            onNext: { path.append(.quickTestIntro) }
        ) {
            AssessmentIllustration(imageName: "AssessmentDateOfBirth")
        } accessory: {
            DatePicker(
                "Date of birth",
                selection: $dateOfBirth,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var quickTestIntroStep: some View {
        AssessmentStepLayout(
            title: "Lets take a quick test",
            message: "We are trying to measure your current condition based on your Stuttering",
            onNext: { onComplete(AgeCalculator.age(from: dateOfBirth)) }
        ) {
            AssessmentIllustration(imageName: "AssessmentQuickTest")
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

enum AssessmentStep: Hashable {
    case dateOfBirth
    case quickTestIntro
}
