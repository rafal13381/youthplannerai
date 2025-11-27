//
//  CustomCalendarView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 15/11/2025.
//

import SwiftUI

struct CustomCalendarView: View {
    // 1. Dane wejściowe
    @Binding var selectedDate: Date
    let items: [PlannerItem] // Pełna lista zadań
    
    // 2. Stan wewnętrzny
    @State private var displayMonth: Date = Date()
    
    var body: some View {
        VStack {
            // 3. Nagłówek (teraz z DatePickerem)
            CalendarHeaderView(displayMonth: $displayMonth)
                .padding(.bottom, 8)
            
            // 4. Siatka Kalendarza
            CalendarGridView(displayMonth: displayMonth,
                             selectedDate: $selectedDate,
                             items: items)
        }
        .padding(16)
        .background(
            ZStack {
                Color.clear.background(.ultraThinMaterial)
                Color.white.opacity(0.05)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.15), radius: 10, y: 5)
        .onChange(of: displayMonth) {
            // To jest potrzebne, aby po wybraniu daty w Pickerze siatka się przeładowała
        }
    }
}

// --- WIDOK NAGŁÓWKA (ZMIENIONY) ---
fileprivate struct CalendarHeaderView: View {
    @Binding var displayMonth: Date
    
    var body: some View {
        HStack {
            // Przycisk "Poprzedni miesiąc"
            Button(action: { changeMonth(by: -1) }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
            }
            .padding(.leading)
            
            Spacer()
            
            // --- POCZĄTEK POPRAWKI ---
            // Zmieniliśmy '[.month, .year]' na '.date'
            DatePicker(
                "Wybierz miesiąc",
                selection: $displayMonth,
                displayedComponents: .date // <-- POPRAWKA BYŁA TUTAJ
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            .accentColor(.blue)
            .frame(maxWidth: 160)
            // --- KONIEC POPRAWKI ---
            
            Spacer()
            
            // Przycisk "Następny miesiąc"
            Button(action: { changeMonth(by: 1) }) {
                Image(systemName: "chevron.right")
                    .font(.title2)
            }
            .padding(.trailing)
        }
        .padding(.bottom, 10)
    }
    
    // Ta funkcja jest nadal potrzebna dla strzałek
    private func changeMonth(by amount: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: amount, to: displayMonth) {
            self.displayMonth = newMonth
        }
    }
}

// --- WIDOK SIATKI KALENDARZA (BEZ ZMIAN) ---
fileprivate struct CalendarGridView: View {
    let displayMonth: Date
    @Binding var selectedDate: Date
    let items: [PlannerItem]
    
    private let columns: [GridItem] = Array(repeating: GridItem(.flexible()), count: 7)
    private let daysOfWeek = ["Pn", "Wt", "Śr", "Cz", "Pt", "So", "Nd"]
    
    var body: some View {
        VStack {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                }
            }
            
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(getDatesForMonth(), id: \.self) { date in
                    DayCellView(date: date,
                                displayMonth: displayMonth,
                                selectedDate: $selectedDate,
                                items: items)
                }
            }
        }
        .padding(.horizontal)
    }
    
    private func getDatesForMonth() -> [Date] {
        guard let calendar = Calendar.current.dateInterval(of: .month, for: displayMonth) else {
            return []
        }
        
        let firstDayOfMonth = calendar.start
        let weekdayOfFirstDay = Calendar.current.component(.weekday, from: firstDayOfMonth)
        let paddingDays = (weekdayOfFirstDay == 1) ? 6 : (weekdayOfFirstDay - 2)
        
        var dates: [Date] = []
        
        for i in 0..<paddingDays {
            if let date = Calendar.current.date(byAdding: .day, value: -(paddingDays - i), to: firstDayOfMonth) {
                dates.append(date)
            }
        }
        
        let range = Calendar.current.range(of: .day, in: .month, for: displayMonth)!
        for i in 1...range.count {
            if let date = Calendar.current.date(byAdding: .day, value: i - 1, to: firstDayOfMonth) {
                dates.append(date)
            }
        }
        
        return dates
    }
}

// --- WIDOK POJEDYNCZEJ KOMÓRKI DNIA (BEZ ZMIAN) ---
fileprivate struct DayCellView: View {
    let date: Date
    let displayMonth: Date
    @Binding var selectedDate: Date
    let items: [PlannerItem]
    
    private var isCurrentMonth: Bool {
        return Calendar.current.isDate(date, equalTo: displayMonth, toGranularity: .month)
    }
    
    private var isToday: Bool {
        return Calendar.current.isDateInToday(date)
    }
    
    private var isSelected: Bool {
        return Calendar.current.isDate(date, inSameDayAs: selectedDate)
    }
    
    private var dotPriority: Priority {
        let itemsOnDay = items.filter {
            Calendar.current.isDate($0.startDate, inSameDayAs: date)
        }
        guard !itemsOnDay.isEmpty else { return .none }
        let maxPriority = itemsOnDay
            .map(\.priority)
            .max(by: { $0.rawValue < $1.rawValue }) ?? .none
        return maxPriority
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text(dayFormatter.string(from: date))
                .font(.system(size: 14))
                .fontWeight(isToday ? .bold : .regular)
                .foregroundColor(isCurrentMonth ? .primary : .secondary)
                .frame(maxWidth: .infinity)
                .padding(6)
                .background(
                    ZStack {
                        if isSelected {
                            Circle()
                                .fill(Color.blue.opacity(0.6))
                                .shadow(color: .blue.opacity(0.5), radius: 5, y: 2)
                                .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1))
                        }
                        
                        if isToday && !isSelected {
                            Circle()
                                .stroke(Color.gray.opacity(0.7), lineWidth: 1)
                        }
                    }
                )
            
            if dotPriority != .none && isCurrentMonth {
                Circle()
                    .fill(dotPriority.color)
                    .frame(width: 6, height: 6)
            } else {
                Circle().fill(Color.clear).frame(width: 6, height: 6)
            }
        }
        .opacity(isCurrentMonth ? 1.0 : 0.6)
        .onTapGesture {
            selectedDate = date
        }
    }
    
    private var dayFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }
}

#Preview {
    @State var date = Date()
    return ZStack {
        Color.gray.ignoresSafeArea()
        CustomCalendarView(selectedDate: $date, items: [])
    }
}
