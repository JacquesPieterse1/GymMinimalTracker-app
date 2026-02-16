//
//  AppRoute.swift
//  GymMinimalTracker
//
//  Created by Jacques Pieterse on 2026/02/16.
//

import Foundation

enum AppRoute: Hashable {
    case exerciseDetail(String)
    case editEntry(WorkoutEntry)

    func hash(into hasher: inout Hasher) {
        switch self {
        case .exerciseDetail(let name):
            hasher.combine(0)
            hasher.combine(name)
        case .editEntry(let entry):
            hasher.combine(1)
            hasher.combine(entry.id)
        }
    }

    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case (.exerciseDetail(let a), .exerciseDetail(let b)):
            return a == b
        case (.editEntry(let a), .editEntry(let b)):
            return a.id == b.id
        default:
            return false
        }
    }
}
