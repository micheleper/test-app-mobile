//
//  SettingsView.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Informazioni")) {
                    HStack {
                        Text("Versione")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Build")
                        Spacer()
                        Text("1")
                            .foregroundColor(.secondary)
                    }
                }

                Section(header: Text("Salute")) {
                    HStack {
                        Image(systemName: healthKitManager.isAuthorized ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(healthKitManager.isAuthorized ? .green : .red)
                        Text("Autorizzazione HealthKit")
                        Spacer()
                        Text(healthKitManager.isAuthorized ? "Attiva" : "Non attiva")
                            .foregroundColor(.secondary)
                    }

                    Button("Richiedi Autorizzazione") {
                        healthKitManager.requestAuthorization()
                    }
                    .disabled(healthKitManager.isAuthorized)

                    Button("Aggiorna Dati") {
                        healthKitManager.fetchAllHealthData()
                    }
                    .disabled(!healthKitManager.isAuthorized)
                }

                Section(header: Text("AI")) {
                    NavigationLink(destination: AIConfigView()) {
                        HStack {
                            Image(systemName: "cpu")
                            Text("Configurazione AI")
                        }
                    }
                }

                Section(header: Text("Privacy")) {
                    NavigationLink(destination: PrivacyView()) {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                            Text("Privacy e Sicurezza")
                        }
                    }
                }

                Section(header: Text("Supporto")) {
                    Link(destination: URL(string: "https://www.apple.com/healthcare/health-records/")!) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                            Text("Guida HealthKit")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Section {
                    Text("Questa app utilizza AI per analizzare i tuoi dati di salute e fornire suggerimenti personalizzati. Non sostituisce il parere medico professionale.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Impostazioni")
        }
    }
}

struct AIConfigView: View {
    var body: some View {
        List {
            Section(header: Text("Configurazione API")) {
                Text("Per utilizzare l'AI, è necessaria una chiave API di Anthropic.")
                    .font(.caption)
                    .foregroundColor(.secondary)

                NavigationLink(destination: Text("Istruzioni per configurare l'API Key")) {
                    Text("Come ottenere una API Key")
                }
            }

            Section(header: Text("Modello")) {
                HStack {
                    Text("Modello AI")
                    Spacer()
                    Text("Claude 3.5 Sonnet")
                        .foregroundColor(.secondary)
                }
            }

            Section(header: Text("Note")) {
                Text("In una versione di produzione, le chiamate API dovrebbero essere gestite attraverso un backend server sicuro per proteggere la tua API key.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Configurazione AI")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Group {
                    Text("Privacy e Sicurezza")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("I tuoi dati di salute")
                        .font(.headline)
                        .padding(.top)

                    Text("I tuoi dati di salute vengono letti dall'app Salute di iOS con il tuo esplicito consenso. Questi dati rimangono sul tuo dispositivo e vengono inviati solo al servizio AI per l'analisi.")
                        .foregroundColor(.secondary)

                    Text("Utilizzo dell'AI")
                        .font(.headline)
                        .padding(.top)

                    Text("L'app utilizza Claude di Anthropic per analizzare i tuoi dati e fornire suggerimenti. I dati vengono trasmessi in modo sicuro tramite HTTPS e non vengono memorizzati nei server di Anthropic.")
                        .foregroundColor(.secondary)

                    Text("I tuoi diritti")
                        .font(.headline)
                        .padding(.top)

                    Text("Puoi revocare l'accesso ai tuoi dati di salute in qualsiasi momento dalle impostazioni di iOS > Privacy > Salute.")
                        .foregroundColor(.secondary)

                    Text("Limitazioni")
                        .font(.headline)
                        .padding(.top)

                    Text("Questa app non fornisce diagnosi mediche. I suggerimenti sono di natura generale e non sostituiscono il parere di un medico professionista. Consulta sempre un medico per questioni di salute.")
                        .foregroundColor(.red)
                }
            }
            .padding()
        }
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(HealthKitManager())
    }
}
