//
//  ContentView.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager
    @EnvironmentObject var aiAgent: AIAgent

    var body: some View {
        TabView {
            HealthDashboardView()
                .tabItem {
                    Label("Salute", systemImage: "heart.fill")
                }

            SuggestionsView()
                .tabItem {
                    Label("Suggerimenti", systemImage: "sparkles")
                }

            SettingsView()
                .tabItem {
                    Label("Impostazioni", systemImage: "gear")
                }
        }
        .accentColor(.blue)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(HealthKitManager())
            .environmentObject(AIAgent())
    }
}
