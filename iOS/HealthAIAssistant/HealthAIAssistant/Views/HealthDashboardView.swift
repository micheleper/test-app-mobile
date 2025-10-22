//
//  HealthDashboardView.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import SwiftUI

struct HealthDashboardView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager
    @EnvironmentObject var aiAgent: AIAgent

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if !healthKitManager.isAuthorized {
                        AuthorizationPromptView()
                    } else {
                        // Sezione Attività
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Attività")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                HealthMetricCard(
                                    title: "Passi",
                                    value: healthKitManager.currentMetrics.steps.map { "\(Int($0))" } ?? "N/A",
                                    icon: "figure.walk",
                                    color: .green,
                                    unit: "passi"
                                )

                                HealthMetricCard(
                                    title: "Calorie Attive",
                                    value: healthKitManager.currentMetrics.activeEnergyBurned.map { "\(Int($0))" } ?? "N/A",
                                    icon: "flame.fill",
                                    color: .orange,
                                    unit: "kcal"
                                )
                            }
                            .padding(.horizontal)
                        }

                        // Sezione Vitali
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Parametri Vitali")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                HealthMetricCard(
                                    title: "Battito",
                                    value: healthKitManager.currentMetrics.heartRate.map { "\(Int($0))" } ?? "N/A",
                                    icon: "heart.fill",
                                    color: .red,
                                    unit: "bpm"
                                )

                                HealthMetricCard(
                                    title: "Sonno",
                                    value: healthKitManager.currentMetrics.sleepHours.map { String(format: "%.1f", $0) } ?? "N/A",
                                    icon: "bed.double.fill",
                                    color: .purple,
                                    unit: "ore"
                                )

                                if let systolic = healthKitManager.currentMetrics.bloodPressureSystolic,
                                   let diastolic = healthKitManager.currentMetrics.bloodPressureDiastolic {
                                    HealthMetricCard(
                                        title: "Pressione",
                                        value: "\(Int(systolic))/\(Int(diastolic))",
                                        icon: "waveform.path.ecg",
                                        color: .blue,
                                        unit: "mmHg"
                                    )
                                }

                                if let glucose = healthKitManager.currentMetrics.bloodGlucose {
                                    HealthMetricCard(
                                        title: "Glicemia",
                                        value: "\(Int(glucose))",
                                        icon: "drop.fill",
                                        color: .teal,
                                        unit: "mg/dL"
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }

                        // Sezione Nutrizione
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Nutrizione")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                HealthMetricCard(
                                    title: "Calorie",
                                    value: healthKitManager.currentMetrics.dietaryCalories.map { "\(Int($0))" } ?? "N/A",
                                    icon: "fork.knife",
                                    color: .yellow,
                                    unit: "kcal"
                                )

                                HealthMetricCard(
                                    title: "Peso",
                                    value: healthKitManager.currentMetrics.bodyMass.map { String(format: "%.1f", $0) } ?? "N/A",
                                    icon: "figure.stand",
                                    color: .indigo,
                                    unit: "kg"
                                )
                            }
                            .padding(.horizontal)
                        }

                        // Pulsante analisi AI
                        Button(action: {
                            aiAgent.analyzHealthData(healthKitManager.currentMetrics)
                        }) {
                            HStack {
                                if aiAgent.isAnalyzing {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: "sparkles")
                                }
                                Text(aiAgent.isAnalyzing ? "Analisi in corso..." : "Analizza con AI")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        .disabled(aiAgent.isAnalyzing)

                        if let errorMessage = healthKitManager.errorMessage {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .padding()
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Dashboard Salute")
            .refreshable {
                healthKitManager.fetchAllHealthData()
            }
        }
    }
}

struct AuthorizationPromptView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 80))
                .foregroundColor(.red)

            Text("Autorizzazione Necessaria")
                .font(.title)
                .fontWeight(.bold)

            Text("Per fornirti suggerimenti personalizzati, l'app ha bisogno di accedere ai tuoi dati di salute.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            Button(action: {
                healthKitManager.requestAuthorization()
            }) {
                Text("Autorizza Accesso")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal)
            }
        }
        .padding()
    }
}

struct HealthDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        HealthDashboardView()
            .environmentObject(HealthKitManager())
            .environmentObject(AIAgent())
    }
}
