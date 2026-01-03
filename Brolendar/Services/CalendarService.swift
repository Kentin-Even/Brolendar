//
//  CalendarService.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation
import EventKit
import Combine

@MainActor
class CalendarService: ObservableObject {
    static let shared = CalendarService()
    
    @Published var events: [CalendarEvent] = []
    @Published var calendarSources: [CalendarSource] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let eventStore = EKEventStore()
    private var userColors: [String: String] = [:] // userId -> color
    
    init() {}
    
    // MARK: - Request Calendar Access
    
    func requestCalendarAccess() async -> Bool {
        let status = await eventStore.requestAccess(to: .event)
        return status
    }
    
    // MARK: - Import Native Calendar Events
    
    func importNativeCalendarEvents() async throws {
        isLoading = true
        errorMessage = nil
        
        let hasAccess = await requestCalendarAccess()
        guard hasAccess else {
            throw CalendarError.accessDenied
        }
        
        let calendars = eventStore.calendars(for: .event)
        var importedEvents: [CalendarEvent] = []
        
        let startDate = Calendar.current.startOfDay(for: Date())
        let endDate = Calendar.current.date(byAdding: .year, value: 1, to: startDate) ?? Date()
        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
        let ekEvents = eventStore.events(matching: predicate)
        
        for ekEvent in ekEvents {
            let event = CalendarEvent(
                id: ekEvent.eventIdentifier,
                title: ekEvent.title,
                startDate: ekEvent.startDate,
                endDate: ekEvent.endDate,
                description: ekEvent.notes,
                location: ekEvent.location,
                calendarId: ekEvent.calendar.calendarIdentifier,
                userId: "current_user", // TODO: Remplacer par l'ID utilisateur réel
                groupId: nil,
                source: .native,
                color: getColorForUser("current_user")
            )
            importedEvents.append(event)
        }
        
        events.append(contentsOf: importedEvents)
        
        // Ajouter la source de calendrier natif
        let nativeSource = CalendarSource(
            id: "native",
            name: "Calendrier iPhone",
            type: .native,
            userId: "current_user",
            isEnabled: true,
            color: getColorForUser("current_user")
        )
        
        if !calendarSources.contains(where: { $0.id == "native" }) {
            calendarSources.append(nativeSource)
        }
        
        isLoading = false
    }
    
    // MARK: - Import Google Calendar Events
    
    func importGoogleCalendarEvents() async throws {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter l'intégration Google Calendar API
        // Nécessite OAuth2 et Google Calendar API
        
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Simulation
        let googleEvents: [CalendarEvent] = []
        
        events.append(contentsOf: googleEvents)
        
        let googleSource = CalendarSource(
            id: "google",
            name: "Google Calendar",
            type: .google,
            userId: "current_user",
            isEnabled: true,
            color: getColorForUser("current_user")
        )
        
        if !calendarSources.contains(where: { $0.id == "google" }) {
            calendarSources.append(googleSource)
        }
        
        isLoading = false
    }
    
    // MARK: - Load Group Events
    
    func loadGroupEvents(groupId: String, members: [User]) async throws {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter l'appel API pour récupérer les événements du groupe
        // Pour chaque membre, récupérer ses événements et les ajouter avec sa couleur
        
        var groupEvents: [CalendarEvent] = []
        
        for member in members {
            let color = getColorForUser(member.id)
            // TODO: Récupérer les événements du membre depuis l'API
            // groupEvents.append(...)
        }
        
        // Filtrer les événements existants du groupe et ajouter les nouveaux
        events.removeAll { $0.groupId == groupId }
        events.append(contentsOf: groupEvents)
        
        isLoading = false
    }
    
    // MARK: - Helper Methods
    
    func getColorForUser(_ userId: String) -> String {
        if let color = userColors[userId] {
            return color
        }
        
        // Générer une couleur unique pour l'utilisateur
        let colors = [
            "#FF6B6B", "#4ECDC4", "#45B7D1", "#FFA07A",
            "#98D8C8", "#F7DC6F", "#BB8FCE", "#85C1E2",
            "#F8B739", "#52BE80", "#E74C3C", "#9B59B6"
        ]
        
        let index = abs(userId.hashValue) % colors.count
        let color = colors[index]
        userColors[userId] = color
        return color
    }
}

enum CalendarError: LocalizedError {
    case accessDenied
    case importFailed
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .accessDenied:
            return "Accès au calendrier refusé"
        case .importFailed:
            return "Échec de l'importation"
        case .networkError:
            return "Erreur réseau"
        }
    }
}

