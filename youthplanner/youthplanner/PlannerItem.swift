//
//  PlannerItem.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//
import Foundation
import SwiftData
import SwiftUI

// --- KATEGORIE, PRIORYTETY, TYPY (Bez zmian) ---
enum Category: String, CaseIterable, Codable {
    case school = "Szkoła"
    case home = "Dom"
    case hobby = "Hobby"
    case other = "Inne"
    
    var icon: String {
        switch self {
        case .school: return "graduationcap.fill"
        case .home: return "house.fill"
        case .hobby: return "paintpalette.fill"
        case .other: return "folder.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .school: return .blue
        case .home: return .green
        case .hobby: return .pink
        case .other: return .gray
        }
    }
}

enum Priority: Int, CaseIterable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3
    
    var description: String {
        switch self {
        case .none: return "Brak"
        case .low: return "Niski"
        case .medium: return "Średni"
        case .high: return "Wysoki"
        }
    }
    
    var color: Color {
        switch self {
        case .none: return .clear
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        }
    }
}

enum ItemType: String, CaseIterable {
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
    
    var isCompleted: Bool = false
    var completedDate: Date? = nil
    
    // --- NOWOŚĆ: ZDJĘCIE ---
    // .externalStorage sprawia, że SwiftData zapisuje zdjęcie jako plik na dysku,
    // a nie w samej bazie SQL, dzięki czemu aplikacja działa szybciej.
    @Attribute(.externalStorage)
    var imageData: Data?
    // -----------------------
    
    var priorityValue: Int
    var itemTypeValue: String
    var categoryValue: String

    var priority: Priority {
        get { Priority(rawValue: self.priorityValue) ?? .none }
        set { self.priorityValue = newValue.rawValue }
    }
    
    var itemType: ItemType {
        get { ItemType(rawValue: self.itemTypeValue) ?? .task }
        set { self.itemTypeValue = newValue.rawValue }
    }
    
    var category: Category {
        get { Category(rawValue: self.categoryValue) ?? .other }
        set { self.categoryValue = newValue.rawValue }
    }
    
    init(title: String,
         startDate: Date,
         endDate: Date,
         isAllDay: Bool = false,
         itemType: ItemType = .task,
         priority: Priority = .none,
         category: Category = .other,
         imageData: Data? = nil) { // Dodany parametr w init
        
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        
        self.itemTypeValue = itemType.rawValue
        self.priorityValue = priority.rawValue
        self.categoryValue = category.rawValue
        
        self.imageData = imageData
    }
}
