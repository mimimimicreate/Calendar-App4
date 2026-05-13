//
//  Calendar_AppApp.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/12/26.
//
import SwiftUI

@main
struct CalendarAppApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
    }
}
