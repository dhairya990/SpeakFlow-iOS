//
//  DailyPracticeView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct DailyPracticeView: View {
    @State private var selectedDay = 1
    @State private var greeting = DayGreeting()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ExerciseDaySelector(selectedDay: $selectedDay, days: 1...30)

                    VStack(spacing: 20) {
                        ExerciseGreetingBanner(greeting: greeting)

                        ForEach(ExerciseModule.allCases, id: \.self) { module in
                            NavigationLink(value: ExerciseSelection(module: module, day: selectedDay)) {
                                ExerciseModuleRow(module: module)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 12)
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .background(Color.white.ignoresSafeArea())
            .navigationTitle("Daily Practice")
            .navigationDestination(for: ExerciseSelection.self) { selection in
                ExercisePlayerView(selection: selection)
            }
            .onAppear { greeting = DayGreeting() }
        }
    }
}
