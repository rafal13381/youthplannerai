//
//  ContentView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//
import SwiftUI
import SwiftData

struct ContentView: View {
    // Śledzi, która zakładka jest aktywna. Zaczynamy od "Zadania" (tag 1)
    @State private var selectedTab: Int = 1
    // Kontroluje, czy modal "Dodaj" jest widoczny
    @State private var isShowingAddSheet = false

    var body: some View {
        TabView(selection: $selectedTab) {
            
            // 1. Kalendarz
            CalendarView()
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Kalendarz")
                }
                .tag(0)

            // 2. Zadania (Główna)
            TasksView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Zadania")
                }
                .tag(1)

            // 3. Przycisk "Dodaj" (Placeholder)
            Text("Dodaj")
                .tabItem {
                    Image(systemName: "plus.app.fill")
                    Text("Dodaj")
                }
                .tag(2)

            // 4. Inteligentne (Zgodnie z życzeniem - na dolnej belce)
            SmartAddView()
                .tabItem {
                    Image(systemName: "wand.and.stars")
                    Text("Inteligentne")
                }
                .tag(3)

            // 5. MENU (Więcej) - To tutaj wzywamy Twój nowy widok!
            MoreMenuView() // <--- TU JEST KLUCZOWA ZMIANA
                .tabItem {
                    Image(systemName: "square.grid.2x2.fill") // Ikona kafelków
                    Text("Menu")
                }
                .tag(4)
        }
        // Obserwuje zmianę zakładki (dla przycisku Dodaj)
        .onChange(of: selectedTab) { _, newTab in
            if newTab == 2 { // Jeśli kliknięto "Dodaj"
                isShowingAddSheet = true // Pokaż modal
                selectedTab = 1 // Wróć do zakładki "Zadania"
            }
        }
        // Definicja modalu, który się wysunie
        .sheet(isPresented: $isShowingAddSheet) {
            AddItemView()
                .presentationDetents([.medium, .large])
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: PlannerItem.self, inMemory: true)
}
