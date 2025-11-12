//
//  CalendarView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    // Pobiera wszystkie pozycje z bazy
    @Query(sort: \PlannerItem.startDate) private var items: [PlannerItem]
    // Przechowuje datę wybraną w kalendarzu
    @State private var selectedDate: Date = Date()
    
    // Filtruje pozycje tylko dla wybranego dnia
    private var itemsOnSelectedDate: [PlannerItem] {
        items.filter {
            // Porównuje tylko dzień, ignorując czas
            Calendar.current.isDate($0.startDate, inSameDayAs: selectedDate)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // To jest wbudowany kalendarz SwiftUI
                DatePicker(
                    "Wybierz datę",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .padding(.horizontal)
                
                // Lista wydarzeń pod kalendarzem
                // Poprawiony kod
                List {
                    Section { // <-- 1. Usuń tytuł z tego miejsca
                        
                        // ... cała zawartość sekcji zostaje bez zmian ...
                        if itemsOnSelectedDate.isEmpty {
                            Text("Brak wydarzeń na ten dzień.")
                        }
                        ForEach(itemsOnSelectedDate) { item in
                            EventRowView(item: item)
                        }
                        
                    } header: { // <-- 2. Dodaj ten blok "header"
                        
                        // 3. Stwórz widok nagłówka ręcznie
                        // Ten sposób działa od iOS 13
                        HStack(spacing: 5) {
                            Text("Wydarzenia na")
                            Text(selectedDate, style: .date)
                        }
                        .textCase(nil) // To sprawi, że tekst nie będzie pisany wielkimi literami
                    }
                }
                .navigationTitle("Kalendarz")
            }
        }
    }
}
