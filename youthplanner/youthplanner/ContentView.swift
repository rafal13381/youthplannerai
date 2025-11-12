//
//  ContentView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import SwiftUI

struct ContentView: View {
    // Śledzi, która zakładka jest aktywna. Zaczynamy od "Zadania" (tag 1)
    @State private var selectedTab: Int = 1
    // Kontroluje, czy modal "Dodaj" jest widoczny
    @State private var isShowingAddSheet = false

    var body: some View {
        TabView(selection: $selectedTab) {
            
            // 1. Zakładka Kalendarz
            CalendarView()
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Kalendarz")
                }
                .tag(0)

            // 2. Zakładka Zadania (Główna)
            TasksView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Zadania")
                }
                .tag(1)

            // 3. Przycisk "Dodaj" (Placeholder)
            // Ta zakładka nic nie wyświetla, służy tylko jako przycisk
            Text("Dodaj")
                .tabItem {
                    Image(systemName: "plus.app.fill") // Duża ikona "plus"
                    Text("Dodaj")
                }
                .tag(2)

            // 4. Zakładka AI
            Text("Widok AI (do zrobienia)")
                .tabItem {
                    Image(systemName: "sparkles")
                    Text("AI")
                }
                .tag(3)

            // 5. Zakładka Ustawienia
            Text("Widok Ustawień (do zrobienia)")
                .tabItem {
                    Image(systemName: "gear")
                    Text("Ustawienia")
                }
                .tag(4)
        }
        // Obserwuje zmianę zakładki
        .onChange(of: selectedTab) { _, newTab in
            if newTab == 2 { // Jeśli kliknięto "Dodaj"
                isShowingAddSheet = true // Pokaż modal
                selectedTab = 1 // Wróć do zakładki "Zadania"
            }
        }
        // Definicja modalu, który się wysunie
        .sheet(isPresented: $isShowingAddSheet) {
            AddItemView()
                // Możesz ustawić wysokość modalu
                .presentationDetents([.medium, .large])
        }
    }
}
