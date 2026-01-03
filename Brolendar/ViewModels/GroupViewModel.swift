//
//  GroupViewModel.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation
import Combine

@MainActor
class GroupViewModel: ObservableObject {
    @Published var groups: [Group] = []
    @Published var groupName = ""
    @Published var invitationLink = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showCreateGroup = false
    
    private let groupService: GroupService
    
    init(groupService: GroupService = .shared) {
        self.groupService = groupService
    }
    
    init() {
        Task {
            await loadGroups()
        }
    }
    
    func loadGroups() async {
        isLoading = true
        do {
            try await groupService.loadUserGroups(userId: "current_user") // TODO: Remplacer par l'ID réel
            groups = groupService.groups
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func createGroup(ownerId: String) async {
        guard !groupName.isEmpty else {
            errorMessage = "Veuillez entrer un nom de groupe"
            return
        }
        
        isLoading = true
        do {
            let group = try await groupService.createGroup(name: groupName, ownerId: ownerId)
            groups.append(group)
            invitationLink = group.invitationLink
            groupName = ""
            showCreateGroup = false
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func joinGroup(link: String, userId: String) async {
        isLoading = true
        do {
            try await groupService.joinGroup(invitationLink: link, userId: userId)
            await loadGroups()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func shareInvitationLink(_ link: String) {
        // TODO: Implémenter le partage via UIActivityViewController
        invitationLink = link
    }
}

