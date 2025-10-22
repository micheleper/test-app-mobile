//
//  HealthMetricCard.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import SwiftUI

struct HealthMetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
                Spacer()
            }

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)

                Text(unit)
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

struct HealthMetricCard_Previews: PreviewProvider {
    static var previews: some View {
        HealthMetricCard(
            title: "Passi",
            value: "8,542",
            icon: "figure.walk",
            color: .green,
            unit: "passi"
        )
        .previewLayout(.sizeThatFits)
        .padding()
    }
}
