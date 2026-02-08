//
//  FlashcardsLearningApp.swift
//  FlashcardsLearning
//
//  Created by Thành Lộc Nguyễn Vương on 8/2/26.
//

import SwiftUI
internal import CoreData

@main
struct FlashcardsLearningApp: App {
    // Initialize CoreData persistence controller
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            DeckListView(
                viewModel: DeckListViewModel(persistenceController: persistenceController)
            )
            .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
