//
//  ContentView.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some View {
        ZStack {
            if authViewModel.isAuthenticated {
                MainCalendarView()
            } else {
                LoginView()
            }
        }
        .environmentObject(authViewModel)
    }
}

#Preview {
    ContentView()
}
