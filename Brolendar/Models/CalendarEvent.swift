//
//  CalendarEvent.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation

struct CalendarEvent: Identifiable, Codable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let description: String?
    let location: String?
    let calendarId: String
    let userId: String
    let groupId: String?
    let source: CalendarSource
    let color: String // Couleur hex pour identifier l'utilisateur
    
    enum CalendarSource: String, Codable {
        case native
        case google
        case apple
    }
}

