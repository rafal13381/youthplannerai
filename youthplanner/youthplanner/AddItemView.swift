//
//  AddItemView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import SwiftUI
import SwiftData

struct AddItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss // Do zamknięcia modalu

    // Stany dla pól formularza
    @State private var itemType: ItemType = .event
    @State private var title: String = ""
    @State private var isAllDay: Bool = false
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Date().addingTimeInterval(3600) // 1 godz. później

    var body: some View {
        NavigationView {
            Form {
                Section {
                    // Przełącznik "Wydarzenie" / "Zadanie"
                    Picker("Typ", selection: $itemType) {
                        ForEach(ItemType.allCases, id: \.self) { type in
                            Text(type.description).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    TextField("Dodaj tytuł", text: $title)
                }

                Section("Czas") {
                    Toggle("Cały dzień", isOn: $isAllDay)
                        .onChange(of: isAllDay) { _, _ in
                            // Jeśli cały dzień, dostosuj daty (opcjonalnie)
                        }
                    
                    DatePicker(
                        "Rozpoczyna się",
                        selection: $startDate,
                        displayedComponents: isAllDay ? .date : [.date, .hourAndMinute]
                    )
                    
                    DatePicker(
                        "Kończy się",
                        selection: $endDate,
                        displayedComponents: isAllDay ? .date : [.date, .hourAndMinute]
                    )
                }
                
                Section("Szczegóły") {
                    // Tutaj możesz dodać pola "Priorytet" i "Kategoria"
                    Text("Priorytet (placeholder)")
                    Text("Kategoria (placeholder)")
                }
            }
            .navigationTitle("Dodaj")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Przycisk "Anuluj"
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }
                // Przycisk "Dodaj" (Zapisz)
                ToolbarItem(placement: .confirmationAction) {
                    Button("Dodaj") {
                        saveItem()
                        dismiss()
                    }
                    .disabled(title.isEmpty) // Nie można dodać bez tytułu
                }
            }
        }
    }
    
    // Funkcja zapisująca nowy obiekt do bazy SwiftData
    private func saveItem() {
        let newItem = PlannerItem(
            title: title,
            startDate: startDate,
            endDate: endDate,
            isAllDay: isAllDay,
            itemType: itemType
        )
        modelContext.insert(newItem)
    }
}
