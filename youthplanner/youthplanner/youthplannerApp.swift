//
//  youthplannerApp.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import SwiftUI
import SwiftData

@main
struct PlannerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Automatycznie konfiguruje SwiftData dla modelu PlannerItem
        .modelContainer(for: PlannerItem.self)
    }
}
