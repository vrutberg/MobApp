//
//  MobAppApp.swift
//  MobApp
//
//  Created by Viktor Rutberg on 2026-03-08.
//

import SwiftUI

@main
struct MobApp: App {
    @State var contentViewModel = ContentViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: contentViewModel)
        }
    }
}
