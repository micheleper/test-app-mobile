//
//  SuggestionsView.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import SwiftUI

struct SuggestionsView: View {
    @EnvironmentObject var aiAgent: AIAgent
    @State private var selectedCategory: AISuggestion.SuggestionCategory?

    var filteredSuggestions: [AISuggestion] {
        if let category = selectedCategory {
            return aiAgent.suggestions.filter { $0.category == category }
        }
        return aiAgent.suggestions
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if aiAgent.suggestions.isEmpty && !aiAgent.isAnalyzing {
                    EmptySuggestionsView()
                } else {
                    // Filtri per categoria
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryFilterChip(
                                title: "Tutti",
                                isSelected: selectedCategory == nil,
                                action: { selectedCategory = nil }
                            )

                            CategoryFilterChip(
                                title: "Alimentazione",
                                isSelected: selectedCategory == .nutrition,
                                action: { selectedCategory = .nutrition }
                            )

                            CategoryFilterChip(
                                title: "Attività",
                                isSelected: selectedCategory == .exercise,
                                action: { selectedCategory = .exercise }
                            )

                            CategoryFilterChip(
                                title: "Stile di Vita",
                                isSelected: selectedCategory == .lifestyle,
                                action: { selectedCategory = .lifestyle }
                            )

                            CategoryFilterChip(
                                title: "Salute",
                                isSelected: selectedCategory == .health,
                                action: { selectedCategory = .health }
                            )
                        }
                        .padding()
                    }
                    .background(Color(UIColor.systemBackground))

                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredSuggestions) { suggestion in
                                SuggestionCard(suggestion: suggestion)
                            }
                        }
                        .padding()
                    }
                }

                if aiAgent.isAnalyzing {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Analisi in corso...")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                if let errorMessage = aiAgent.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .navigationTitle("Suggerimenti AI")
        }
    }
}

struct EmptySuggestionsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("Nessun Suggerimento")
                .font(.title)
                .fontWeight(.bold)

            Text("Vai alla Dashboard e premi 'Analizza con AI' per ricevere suggerimenti personalizzati basati sui tuoi dati di salute.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct CategoryFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(UIColor.secondarySystemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct SuggestionCard: View {
    let suggestion: AISuggestion

    var categoryColor: Color {
        switch suggestion.category {
        case .nutrition:
            return .green
        case .exercise:
            return .orange
        case .lifestyle:
            return .purple
        case .health:
            return .red
        }
    }

    var categoryIcon: String {
        switch suggestion.category {
        case .nutrition:
            return "fork.knife"
        case .exercise:
            return "figure.run"
        case .lifestyle:
            return "house.fill"
        case .health:
            return "heart.fill"
        }
    }

    var priorityColor: Color {
        switch suggestion.priority {
        case .high:
            return .red
        case .medium:
            return .orange
        case .low:
            return .blue
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: categoryIcon)
                        .foregroundColor(categoryColor)
                    Text(suggestion.category.rawValue)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(categoryColor)
                }

                Spacer()

                Text(suggestion.priority.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(priorityColor.opacity(0.2))
                    .foregroundColor(priorityColor)
                    .cornerRadius(8)
            }

            Text(suggestion.title)
                .font(.headline)
                .fontWeight(.bold)

            Text(suggestion.description)
                .font(.body)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(suggestion.timestamp, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct SuggestionsView_Previews: PreviewProvider {
    static var previews: some View {
        SuggestionsView()
            .environmentObject(AIAgent())
    }
}
