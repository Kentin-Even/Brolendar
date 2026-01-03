//
//  ImportCalendarView.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import SwiftUI

struct ImportCalendarView: View {
    @ObservedObject var calendarViewModel: CalendarViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button(action: {
                        Task {
                            await calendarViewModel.importGoogleCalendar()
                        }
                    }) {
                        HStack {
                            Image(systemName: "globe")
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Google Calendar")
                                    .font(.headline)
                                Text("Importer vos événements Google")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button(action: {
                        Task {
                            await calendarViewModel.loadData()
                        }
                    }) {
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Calendrier iPhone")
                                    .font(.headline)
                                Text("Importer vos événements natifs")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Sources de calendrier")
                } footer: {
                    Text("Autorisez l'accès à vos calendriers pour synchroniser vos événements avec vos groupes.")
                }
                
                if !calendarViewModel.calendarSources.isEmpty {
                    Section("Calendriers importés") {
                        ForEach(calendarViewModel.calendarSources) { source in
                            HStack {
                                Circle()
                                    .fill(Color(hex: source.color))
                                    .frame(width: 12, height: 12)
                                Text(source.name)
                                Spacer()
                                if source.isEnabled {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Importer un calendrier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Terminer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ImportCalendarView(calendarViewModel: CalendarViewModel())
}

