//
//  GroupService.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation
import Combine

@MainActor
class GroupService: ObservableObject {
    static let shared = GroupService()
    
    @Published var groups: [Group] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init() {}
    
    // MARK: - Create Group
    
    func createGroup(name: String, ownerId: String) async throws -> Group {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter l'appel API backend
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let group = Group(
            id: UUID().uuidString,
            name: name,
            ownerId: ownerId,
            memberIds: [ownerId],
            invitationLink: generateInvitationLink(),
            createdAt: Date(),
            color: generateGroupColor()
        )
        
        groups.append(group)
        isLoading = false
        return group
    }
    
    // MARK: - Join Group by Link
    
    func joinGroup(invitationLink: String, userId: String) async throws {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter l'appel API backend
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Trouver le groupe par le lien d'invitation
        if let groupIndex = groups.firstIndex(where: { $0.invitationLink == invitationLink }) {
            var updatedGroup = groups[groupIndex]
            var memberIds = updatedGroup.memberIds
            if !memberIds.contains(userId) {
                memberIds.append(userId)
                // TODO: Mettre à jour via l'API
                // Pour l'instant, mise à jour locale
                let newGroup = Group(
                    id: updatedGroup.id,
                    name: updatedGroup.name,
                    ownerId: updatedGroup.ownerId,
                    memberIds: memberIds,
                    invitationLink: updatedGroup.invitationLink,
                    createdAt: updatedGroup.createdAt,
                    color: updatedGroup.color
                )
                groups[groupIndex] = newGroup
            }
        }
        
        isLoading = false
    }
    
    // MARK: - Load User Groups
    
    func loadUserGroups(userId: String) async throws {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implémenter l'appel API backend
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Simulation - charger les groupes de l'utilisateur
        // groups = await api.getUserGroups(userId)
        
        isLoading = false
    }
    
    // MARK: - Get Group Members
    
    func getGroupMembers(groupId: String) async throws -> [User] {
        // TODO: Implémenter l'appel API backend
        guard let group = groups.first(where: { $0.id == groupId }) else {
            throw GroupError.groupNotFound
        }
        
        // TODO: Récupérer les utilisateurs depuis l'API
        // return await api.getUsers(group.memberIds)
        
        // Simulation
        return []
    }
    
    // MARK: - Helper Methods
    
    private func generateInvitationLink() -> String {
        // Générer un lien unique d'invitation
        return "brolendar://group/\(UUID().uuidString)"
    }
    
    private func generateGroupColor() -> String {
        let colors = [
            "#FF6B6B", "#4ECDC4", "#45B7D1", "#FFA07A",
            "#98D8C8", "#F7DC6F", "#BB8FCE", "#85C1E2"
        ]
        return colors.randomElement() ?? "#FF6B6B"
    }
}

enum GroupError: LocalizedError {
    case groupNotFound
    case invalidInvitationLink
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .groupNotFound:
            return "Groupe introuvable"
        case .invalidInvitationLink:
            return "Lien d'invitation invalide"
        case .networkError:
            return "Erreur réseau"
        }
    }
}

