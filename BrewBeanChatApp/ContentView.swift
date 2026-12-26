// xcode: set sdk=iOS

//
//  ContentView.swift
//  BrewBeanChatApp
//
//  Created by Faizan Nabi on 11/11/2026.
//


import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @State private var authViewModel = AuthViewModel()
    @State private var networkMonitor = NetworkMonitor()
    @State private var uiTestChat: Chat?

    private var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("-uiTesting")
    }

    var body: some View {
        Group {
            if isUITesting, let uiTestChat {
                NavigationStack {
                    ChatDetailView(chat: uiTestChat, context: context, networkMonitor: networkMonitor)
                }
            } else if authViewModel.isAuthenticated {
                ChatListView(networkMonitor: networkMonitor)
            } else {
                AuthView(viewModel: authViewModel)
            }
        }
        .onAppear {
            if isUITesting, uiTestChat == nil {
                let chat = Chat(title: "UI Test Chat")
                context.insert(chat)
                try? context.save()
                uiTestChat = chat
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [User.self, Chat.self, Message.self], inMemory: true)
}
