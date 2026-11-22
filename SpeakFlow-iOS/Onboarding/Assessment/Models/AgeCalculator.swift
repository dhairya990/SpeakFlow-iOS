//
//  AgeCalculator.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import Foundation

enum AgeCalculator {
    static func age(from dateOfBirth: Date, now: Date = Date(), calendar: Calendar = .current) -> Int {
        max(calendar.dateComponents([.year], from: dateOfBirth, to: now).year ?? 0, 0)
    }
}
