//
//  HealthAIAssistantApp.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import SwiftUI

@main
struct HealthAIAssistantApp: App {
    @StateObject private var healthKitManager = HealthKitManager()
    @StateObject private var aiAgent = AIAgent()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthKitManager)
                .environmentObject(aiAgent)
                .onAppear {
                    healthKitManager.requestAuthorization()
                }
        }
    }
}
