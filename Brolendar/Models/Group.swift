//
//  Group.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation

struct Group: Identifiable, Codable {
    let id: String
    let name: String
    let ownerId: String
    let memberIds: [String]
    let invitationLink: String
    let createdAt: Date
    let color: String // Couleur hex pour identifier le groupe
    
    var memberCount: Int {
        memberIds.count
    }
}

