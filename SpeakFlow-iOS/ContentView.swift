//
//  ContentView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 08/11/25.
//

import SwiftUI

struct ContentView: View {
    @State private var route: AppRoute = .authentication

    var body: some View {
        switch route {
        case .authentication:
            AuthenticationView(onAuthenticated: { route = .home })
        case .home:
            HomeDashboardView()
        }
    }
}

private enum AppRoute {
    case authentication
    case home
}

#Preview {
    ContentView()
}
