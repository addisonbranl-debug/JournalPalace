//
//  ContentView.swift
//  JournalPalacetest
//
//  Created by Tola Oshomoji on 3/13/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @Query private var profiles: [UserProfile]

    var body: some View {
        Group {
            // We focus on isLoggedIn first.
            // The hasProfile check is good, but let's let the LoginView
            // handle the database work before we switch.
            if isLoggedIn && !profiles.isEmpty {
                MainTabView()
                    .transition(.opacity) // Smooth entry
            } else {
                LoginView(isLoggedIn: $isLoggedIn)
                    .transition(.opacity)
            }
        }
        .animation(.default, value: isLoggedIn) // Makes the switch smooth
        .onAppear {
            // Safety check: If AppStorage says logged in but DB is empty, fix it.
            if profiles.isEmpty {
                isLoggedIn = false
            }
        }
    }
}
