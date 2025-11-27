//
//  EventRowView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import SwiftUI

// Mały, pomocniczy widok dla pojedynczego wiersza na liście
struct EventRowView: View {
    let item: PlannerItem
    var showRelativeTime: Bool = false

    var body: some View {
        HStack {
            // Kropka priorytetu
            if item.priority != .none {
                Circle()
                    .fill(item.priority.color)
                    .frame(width: 12, height: 12)
                    .padding(.trailing, 4)
            }
            
            VStack(alignment: .leading) {
                Text(item.title)
                    .font(.headline)
                
                if item.startDate > Date() {
                    if showRelativeTime {
                        Text("Za: \(item.startDate, style: .relative)")
                            .font(.caption)
                            .foregroundStyle(.blue)
                    } else {
                        Text("Termin: \(item.startDate, format: .dateTime.day().month().year())")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("Zakończono: \(item.startDate, format: .dateTime.day().month())")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .strikethrough(true)
                }
            }
            .padding(.vertical, 4)
            
            Spacer() // Wypełniacz
        }
    }
}

