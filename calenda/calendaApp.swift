//
//  calendaApp.swift
//  calenda
//
//  Created by Eden Gilbert on 26/02/2026.
//

import SwiftUI

@main
struct calendaApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
