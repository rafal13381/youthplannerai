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
    // 1. Musi odczytywać DOKŁADNIE ten sam klucz: "colorScheme"
    @AppStorage("colorScheme") private var selectedScheme = 0

    var body: some Scene {
        WindowGroup {
            ContentView()
                // 2. Ta linia stosuje motyw do całej aplikacji
                .preferredColorScheme(mapScheme(selectedScheme))
        }
        .modelContainer(for: PlannerItem.self)
    }
    
    /// 3. Ta funkcja tłumaczy Int (0, 1, 2) na motyw
    func mapScheme(_ scheme: Int) -> ColorScheme? {
        switch scheme {
        case 1:
            return .light // Jasny
        case 2:
            return .dark  // Ciemny
        default:
            return nil   // Systemowy (dla 0)
        }
    }
}
