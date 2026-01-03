//
//  GroupManagementView.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import SwiftUI

struct GroupManagementView: View {
    @ObservedObject var viewModel: GroupViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showCreateGroup = false
    @State private var invitationLinkInput = ""
    
    var body: some View {
        NavigationStack {
            List {
                // Section créer un groupe
                Section {
                    Button(action: {
                        showCreateGroup = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                            Text("Créer un nouveau groupe")
                        }
                    }
                    
                    if showCreateGroup {
                        VStack(spacing: 12) {
                            TextField("Nom du groupe", text: $viewModel.groupName)
                                .textFieldStyle(.roundedBorder)
                            
                            Button(action: {
                                Task {
                                    await viewModel.createGroup(ownerId: "current_user") // TODO: Remplacer par l'ID réel
                                }
                            }) {
                                Text("Créer")
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                            .disabled(viewModel.groupName.isEmpty || viewModel.isLoading)
                        }
                        .padding(.vertical, 8)
                    }
                    
                    if !viewModel.invitationLink.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Lien d'invitation")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            HStack {
                                Text(viewModel.invitationLink)
                                    .font(.system(.body, design: .monospaced))
                                    .lineLimit(1)
                                
                                Button(action: {
                                    UIPasteboard.general.string = viewModel.invitationLink
                                }) {
                                    Image(systemName: "doc.on.doc")
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                // Section rejoindre un groupe
                Section("Rejoindre un groupe") {
                    HStack {
                        TextField("Coller le lien d'invitation", text: $invitationLinkInput)
                            .textFieldStyle(.roundedBorder)
                        
                        Button(action: {
                            Task {
                                await viewModel.joinGroup(link: invitationLinkInput, userId: "current_user")
                                invitationLinkInput = ""
                            }
                        }) {
                            Text("Rejoindre")
                                .frame(height: 44)
                                .padding(.horizontal)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        .disabled(invitationLinkInput.isEmpty || viewModel.isLoading)
                    }
                }
                
                // Section mes groupes
                Section("Mes groupes") {
                    if viewModel.groups.isEmpty {
                        Text("Aucun groupe")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        ForEach(viewModel.groups) { group in
                            GroupRow(group: group)
                        }
                    }
                }
            }
            .navigationTitle("Groupes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Terminer") {
                        dismiss()
                    }
                }
            }
            .alert("Erreur", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
}

struct GroupRow: View {
    let group: Group
    
    var body: some View {
        HStack {
            Circle()
                .fill(Color(hex: group.color))
                .frame(width: 12, height: 12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(group.name)
                    .font(.headline)
                Text("\(group.memberCount) membre\(group.memberCount > 1 ? "s" : "")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                UIPasteboard.general.string = group.invitationLink
            }) {
                Image(systemName: "square.and.arrow.up")
            }
        }
    }
}

#Preview {
    GroupManagementView(viewModel: GroupViewModel())
}

