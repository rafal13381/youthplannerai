//
//  SmartAddView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//
import SwiftUI

// Główny widok "Inteligentne Dodawanie"
struct SmartAddView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Asystent Planowania")) {
                    
                    NavigationLink(destination: SmartLearningView()) {
                        SmartOptionRow(
                            title: "Inteligentna nauka",
                            subtitle: "Rozpisz naukę przed sprawdzianem",
                            icon: "books.vertical.fill",
                            color: .blue
                        )
                    }
                    
                    NavigationLink(destination: SmartChoresView()) {
                        SmartOptionRow(
                            title: "Inteligentne obowiązki",
                            subtitle: "Spraw, by obowiązki były mierzalne",
                            icon: "house.fill",
                            color: .green
                        )
                    }
                    
                    NavigationLink(destination: SmartProjectsView()) {
                        SmartOptionRow(
                            title: "Inteligentne projekty",
                            subtitle: "Podziel projekt na zadania i śledź postęp",
                            icon: "list.bullet.clipboard.fill",
                            color: .purple
                        )
                    }
                }
            }
            .navigationTitle("Inteligentne Dodawanie")
            // Zastosowanie niestandardowego tła
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
        }
    }
}

// Pomocniczy widok dla ładnego wiersza w menu
struct SmartOptionRow: View {
    var title: String
    var subtitle: String
    var icon: String
    var color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .padding(10)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    SmartAddView()
}
