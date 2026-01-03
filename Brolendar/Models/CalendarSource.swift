//
//  CalendarSource.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation

struct CalendarSource: Identifiable, Codable {
    let id: String
    let name: String
    let type: CalendarType
    let userId: String
    let isEnabled: Bool
    let color: String
    
    enum CalendarType: String, Codable {
        case native
        case google
        case apple
    }
}

