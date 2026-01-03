//
//  User.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation

struct User: Identifiable, Codable {
    let id: String
    let email: String
    let name: String?
    let profileImageURL: String?
    let authProvider: AuthProvider
    let createdAt: Date
    
    enum AuthProvider: String, Codable {
        case email
        case google
        case apple
    }
}

