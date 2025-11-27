//
//  CalendarView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    // Musimy pobrać wszystkie zadania, aby przekazać je do kalendarza
    @Query(sort: \PlannerItem.startDate) private var items: [PlannerItem]
    
    // Ta data będzie zmieniana przez nasz niestandardowy kalendarz
    @State private var selectedDate: Date = Date()
    
    // Filtr dla listy poniżej kalendarza
    private var itemsOnSelectedDate: [PlannerItem] {
        items.filter {
            Calendar.current.isDate($0.startDate, inSameDayAs: selectedDate)
        }
    }

    var body: some View {
        NavigationView {
            VStack {
                // --- ZMIANA ---
                // Używamy naszego nowego, czystego kalendarza SwiftUI
                CustomCalendarView(selectedDate: $selectedDate, items: items)
                    .padding(.horizontal)
                // --- KONIEC ZMIANY ---
                
                // Ta lista pozostaje bez zmian
                List {
                    Section {
                        if itemsOnSelectedDate.isEmpty {
                            Text("Brak wydarzeń na ten dzień.")
                        }
                        ForEach(itemsOnSelectedDate) { item in
                            EventRowView(item: item)
                        }
                    } header: {
                        HStack(spacing: 5) {
                            Text("Wydarzenia na")
                            Text(selectedDate, style: .date)
                        }
                        .textCase(nil)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color("AppBackground"))
            }
            .navigationTitle("Kalendarz")
            .background(Color("AppBackground").ignoresSafeArea())
        }
    }
}
