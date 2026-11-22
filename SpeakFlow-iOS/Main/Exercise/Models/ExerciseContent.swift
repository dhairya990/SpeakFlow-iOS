//
//  ExerciseContent.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import Foundation

enum ExerciseModule: CaseIterable, Hashable {
    case introduction
    case module
    case practice
    case conclusion

    var title: String {
        switch self {
        case .introduction: return "Introduction"
        case .module: return "Module"
        case .practice: return "Practice"
        case .conclusion: return "Conclusion"
        }
    }

    var duration: String {
        switch self {
        case .introduction: return "15 min"
        case .module: return "20 min"
        case .practice: return "30 min"
        case .conclusion: return "45 min"
        }
    }

    var imageName: String {
        switch self {
        case .introduction: return "ExerciseIntroduction"
        case .module: return "ExerciseModule"
        case .practice: return "ExercisePractice"
        case .conclusion: return "ExerciseConclusion"
        }
    }

    func clipNames(forDay day: Int) -> [String] {
        let isEvenDay = day % 2 == 0
        switch self {
        case .introduction:
            return isEvenDay ? ["even_audio1_intro", "even_audio1_module"] : ["odd_audio1_intro"]
        case .module:
            return isEvenDay ? ["even_audio1_module"] : ["even_audio1_intro", "even_audio1_intro"]
        case .practice:
            return isEvenDay ? ["even_audio1_module", "even_audio1_module"] : ["odd_audio1_practice"]
        case .conclusion:
            return isEvenDay ? ["even_audio1_module"] : ["odd_audio1_practice", "odd_audio1_practice"]
        }
    }
}

struct ExerciseSelection: Hashable {
    let module: ExerciseModule
    let day: Int
}

enum DayGreeting {
    case morning
    case afternoon
    case evening

    init(date: Date = Date(), calendar: Calendar = .current) {
        switch calendar.component(.hour, from: date) {
        case 6..<12: self = .morning
        case 12..<18: self = .afternoon
        default: self = .evening
        }
    }

    var title: String {
        switch self {
        case .morning: return "Good Morning"
        case .afternoon: return "Good Afternoon"
        case .evening: return "Good Evening"
        }
    }

    var imageName: String {
        self == .evening ? "ExerciseGreetingEvening" : "ExerciseGreetingDay"
    }
}
