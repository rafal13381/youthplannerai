//
//  TasksView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import SwiftUI
import SwiftData

struct TasksView: View {
    // Automatycznie pobiera wszystkie pozycje z bazy, sortując po dacie
    @Query(sort: \PlannerItem.startDate) private var items: [PlannerItem]
    @Environment(\.modelContext) private var modelContext

    // Logika filtrowania list
    private var todayItems: [PlannerItem] {
        items.filter { Calendar.current.isDateInToday($0.startDate) && $0.startDate >= Date() }
    }
    
    private var upcomingItems: [PlannerItem] {
        items.filter { !Calendar.current.isDateInToday($0.startDate) && $0.startDate >= Date() }
    }
    
    private var pastItems: [PlannerItem] {
        items.filter { $0.startDate < Date() }
    }

    var body: some View {
        NavigationView {
            List {
                // Ta sekcja imituje "Odliczanie" dla dzisiejszych zadań
                Section("Dziś (Odliczanie)") {
                    if todayItems.isEmpty {
                        Text("Brak zadań na dziś.")
                    }
                    ForEach(todayItems) { item in
                        EventRowView(item: item, showRelativeTime: true)
                    }
                    .onDelete { offsets in deleteItems(at: offsets, from: todayItems) }
                }
                
                // Ta sekcja to "Nadchodzące"
                Section("Nadchodzące") {
                    if upcomingItems.isEmpty {
                        Text("Brak nadchodzących zadań.")
                    }
                    ForEach(upcomingItems) { item in
                        EventRowView(item: item)
                    }
                    .onDelete { offsets in deleteItems(at: offsets, from: upcomingItems) }
                }
                
                Section("Przeszłe") {
                    if pastItems.isEmpty {
                        Text("Brak przeszłych zadań.")
                    }
                    ForEach(pastItems) { item in
                        EventRowView(item: item).opacity(0.6)
                    }
                    .onDelete { offsets in deleteItems(at: offsets, from: pastItems) }
                }
            }
            .navigationTitle("Zadania")
        }
    }
    
    // Funkcja do usuwania zadań (przesuń w lewo na liście)
    private func deleteItems(at offsets: IndexSet, from collection: [PlannerItem]) {
        for index in offsets {
            let item = collection[index]
            modelContext.delete(item)
        }
    }
}

// Mały, pomocniczy widok dla pojedynczego wiersza na liście
struct EventRowView: View {
    let item: PlannerItem
    var showRelativeTime: Bool = false // Kontroluje styl wyświetlania daty

    var body: some View {
        VStack(alignment: .leading) {
            Text(item.title)
                .font(.headline)
            
            if item.startDate > Date() {
                if showRelativeTime {
                    // Wyświetla "Za: 1 godzinę", "Za: 10 minut"
                    // To jest najbliższe "odliczaniu" bez skomplikowanego Timera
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
                    .strikethrough(true) // Przekreślenie dla przeszłych
            }
        }
        .padding(.vertical, 4)
    }
}
