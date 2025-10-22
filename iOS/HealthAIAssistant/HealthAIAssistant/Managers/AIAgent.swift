//
//  AIAgent.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import Foundation

class AIAgent: ObservableObject {
    @Published var suggestions: [AISuggestion] = []
    @Published var isAnalyzing = false
    @Published var errorMessage: String?

    // NOTA: In produzione, l'API key dovrebbe essere gestita in modo sicuro
    // e le chiamate API dovrebbero passare attraverso un backend server
    private let apiKey = "YOUR_ANTHROPIC_API_KEY" // Da sostituire con la propria API key

    private let systemPrompt = """
    Sei un assistente AI specializzato in salute e benessere. Il tuo compito è analizzare i dati di salute
    dell'utente e fornire suggerimenti pratici e personalizzati per migliorare:
    - Alimentazione
    - Attività fisica
    - Stile di vita generale
    - Prevenzione di malattie

    Analizza i dati forniti e genera 3-5 suggerimenti concreti e attuabili. Per ogni suggerimento:
    1. Identifica la categoria (Alimentazione, Attività Fisica, Stile di Vita, o Salute)
    2. Fornisci un titolo breve e chiaro
    3. Descrivi il suggerimento in modo dettagliato ma comprensibile
    4. Assegna una priorità (Alta, Media, Bassa) basata sull'importanza per la salute dell'utente

    Rispondi SEMPRE in formato JSON con questa struttura:
    {
      "suggestions": [
        {
          "category": "Alimentazione|Attività Fisica|Stile di Vita|Salute",
          "title": "Titolo del suggerimento",
          "description": "Descrizione dettagliata del suggerimento",
          "priority": "Alta|Media|Bassa"
        }
      ]
    }

    Sii empatico, motivante e fornisci consigli basati su evidenze scientifiche.
    IMPORTANTE: Non fornire mai diagnosi mediche. Suggerisci di consultare un medico per questioni serie.
    """

    func analyzHealthData(_ metrics: HealthMetrics) {
        isAnalyzing = true
        errorMessage = nil

        let healthDataSummary = generateHealthDataSummary(metrics)

        Task {
            do {
                let generatedSuggestions = try await callClaudeAPI(healthData: healthDataSummary)
                await MainActor.run {
                    self.suggestions = generatedSuggestions
                    self.isAnalyzing = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Errore nell'analisi: \(error.localizedDescription)"
                    self.isAnalyzing = false
                }
            }
        }
    }

    private func generateHealthDataSummary(_ metrics: HealthMetrics) -> String {
        var summary = "Dati di salute dell'utente:\n\n"

        if let steps = metrics.steps {
            summary += "- Passi oggi: \(Int(steps))\n"
        }

        if let heartRate = metrics.heartRate {
            summary += "- Frequenza cardiaca media: \(Int(heartRate)) bpm\n"
        }

        if let sleepHours = metrics.sleepHours {
            summary += "- Ore di sonno: \(String(format: "%.1f", sleepHours)) ore\n"
        }

        if let activeEnergy = metrics.activeEnergyBurned {
            summary += "- Calorie bruciate (attività): \(Int(activeEnergy)) kcal\n"
        }

        if let dietaryCalories = metrics.dietaryCalories {
            summary += "- Calorie consumate: \(Int(dietaryCalories)) kcal\n"
        }

        if let bodyMass = metrics.bodyMass {
            summary += "- Peso corporeo: \(String(format: "%.1f", bodyMass)) kg\n"
        }

        if let systolic = metrics.bloodPressureSystolic, let diastolic = metrics.bloodPressureDiastolic {
            summary += "- Pressione sanguigna: \(Int(systolic))/\(Int(diastolic)) mmHg\n"
        }

        if let glucose = metrics.bloodGlucose {
            summary += "- Glicemia: \(Int(glucose)) mg/dL\n"
        }

        if let vo2Max = metrics.vo2Max {
            summary += "- VO2 Max: \(String(format: "%.1f", vo2Max)) mL/(kg·min)\n"
        }

        return summary
    }

    private func callClaudeAPI(healthData: String) async throws -> [AISuggestion] {
        // URL dell'API Claude
        let url = URL(string: "https://api.anthropic.com/v1/messages")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let requestBody: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 2048,
            "system": systemPrompt,
            "messages": [
                [
                    "role": "user",
                    "content": "Analizza questi dati di salute e fornisci suggerimenti personalizzati:\n\n\(healthData)"
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIAgentError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw AIAgentError.apiError(statusCode: httpResponse.statusCode)
        }

        // Parse della risposta
        let responseJSON = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let content = responseJSON?["content"] as? [[String: Any]],
              let firstContent = content.first,
              let text = firstContent["text"] as? String else {
            throw AIAgentError.invalidResponse
        }

        // Parse del JSON contenuto nel testo
        return try parseSuggestionsFromJSON(text)
    }

    private func parseSuggestionsFromJSON(_ jsonString: String) throws -> [AISuggestion] {
        // Trova il JSON nel testo (potrebbe contenere altro testo)
        guard let jsonData = extractJSON(from: jsonString)?.data(using: .utf8) else {
            throw AIAgentError.invalidJSONFormat
        }

        struct SuggestionResponse: Codable {
            let suggestions: [SuggestionData]
        }

        struct SuggestionData: Codable {
            let category: String
            let title: String
            let description: String
            let priority: String
        }

        let decoder = JSONDecoder()
        let response = try decoder.decode(SuggestionResponse.self, from: jsonData)

        return response.suggestions.compactMap { data in
            guard let category = AISuggestion.SuggestionCategory(rawValue: data.category),
                  let priority = AISuggestion.Priority(rawValue: data.priority) else {
                return nil
            }

            return AISuggestion(
                category: category,
                title: data.title,
                description: data.description,
                priority: priority
            )
        }
    }

    private func extractJSON(from text: String) -> String? {
        // Cerca il JSON nel testo
        if let startIndex = text.range(of: "{")?.lowerBound,
           let endIndex = text.range(of: "}", options: .backwards)?.upperBound {
            return String(text[startIndex..<endIndex])
        }
        return nil
    }

    enum AIAgentError: LocalizedError {
        case invalidResponse
        case apiError(statusCode: Int)
        case invalidJSONFormat

        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "Risposta API non valida"
            case .apiError(let statusCode):
                return "Errore API (Status: \(statusCode))"
            case .invalidJSONFormat:
                return "Formato JSON non valido nella risposta"
            }
        }
    }
}
