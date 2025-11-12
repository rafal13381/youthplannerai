//
//  PlannerItem.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import Foundation
import SwiftData

// Definiuje, czy to wydarzenie czy zadanie (jak na przełączniku)
enum ItemType: Codable, CaseIterable {
    case event
    case task
    
    var description: String {
        switch self {
        case .event: return "Wydarzenie"
        case .task: return "Zadanie"
        }
    }
}

@Model
final class PlannerItem {
    var title: String
    var startDate: Date
    var endDate: Date
    var isAllDay: Bool
    var itemType: ItemType // Przechowuje typ (Wydarzenie/Zadanie)
    
    // Inicjalizator
    init(title: String,
         startDate: Date,
         endDate: Date,
         isAllDay: Bool = false,
         itemType: ItemType = .task) {
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        self.itemType = itemType
    }
}
