//
//  HealthData.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import Foundation
import HealthKit

struct HealthMetrics: Codable {
    var steps: Double?
    var heartRate: Double?
    var sleepHours: Double?
    var activeEnergyBurned: Double?
    var dietaryCalories: Double?
    var bodyMass: Double?
    var bloodPressureSystolic: Double?
    var bloodPressureDiastolic: Double?
    var bloodGlucose: Double?
    var vo2Max: Double?

    var date: Date = Date()

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = ["date": ISO8601DateFormatter().string(from: date)]

        if let steps = steps { dict["steps"] = steps }
        if let heartRate = heartRate { dict["heartRate"] = heartRate }
        if let sleepHours = sleepHours { dict["sleepHours"] = sleepHours }
        if let activeEnergyBurned = activeEnergyBurned { dict["activeEnergyBurned"] = activeEnergyBurned }
        if let dietaryCalories = dietaryCalories { dict["dietaryCalories"] = dietaryCalories }
        if let bodyMass = bodyMass { dict["bodyMass"] = bodyMass }
        if let bloodPressureSystolic = bloodPressureSystolic { dict["bloodPressureSystolic"] = bloodPressureSystolic }
        if let bloodPressureDiastolic = bloodPressureDiastolic { dict["bloodPressureDiastolic"] = bloodPressureDiastolic }
        if let bloodGlucose = bloodGlucose { dict["bloodGlucose"] = bloodGlucose }
        if let vo2Max = vo2Max { dict["vo2Max"] = vo2Max }

        return dict
    }
}

struct AISuggestion: Identifiable, Codable {
    let id: UUID
    let category: SuggestionCategory
    let title: String
    let description: String
    let priority: Priority
    let timestamp: Date

    enum SuggestionCategory: String, Codable {
        case nutrition = "Alimentazione"
        case exercise = "Attività Fisica"
        case lifestyle = "Stile di Vita"
        case health = "Salute"
    }

    enum Priority: String, Codable {
        case high = "Alta"
        case medium = "Media"
        case low = "Bassa"
    }

    init(id: UUID = UUID(), category: SuggestionCategory, title: String, description: String, priority: Priority, timestamp: Date = Date()) {
        self.id = id
        self.category = category
        self.title = title
        self.description = description
        self.priority = priority
        self.timestamp = timestamp
    }
}
