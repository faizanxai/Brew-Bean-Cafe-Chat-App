//
//  ChatListView.swift
//  BrewBeanChatApp
//
//  Created by Faizan Nabi on 12/11/2026.
//

import SwiftUI
import SwiftData

struct ChatListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Chat.createdAt, order: .reverse) private var chats: [Chat]

    let networkMonitor: NetworkMonitor

    private let rowSurface = Color.white.opacity(0.85)
    private let cardTextColor = Color(red: 0.24, green: 0.14, blue: 0.08)

    var body: some View {
        NavigationStack {
            List {
                ForEach(chats) { chat in
                    NavigationLink(value: chat) {
                        ChatRowView(chat: chat)
                    }
                    .listRowBackground(rowSurface)
                }
                .onDelete(perform: deleteChats)
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Brew & Bean")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                        .foregroundStyle(.accent)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: addChat) {
                        Label("New Chat", systemImage: "plus")
                    }
                    .foregroundStyle(.accent)
                }
            }
            .overlay {
                if chats.isEmpty {
                    ContentUnavailableView {
                        Label("No Chats Yet", systemImage: "cup.and.saucer.fill")
                            .foregroundStyle(Color.appText)
                    } description: {
                        Text("Tap + to start a conversation")
                            .foregroundStyle(Color.appText.opacity(0.75))
                    }
                }
            }
            .navigationDestination(for: Chat.self) { chat in
                ChatDetailView(chat: chat, context: context, networkMonitor: networkMonitor)
            }
        }
    }

    private func addChat() {
        withAnimation {
            context.insert(Chat(title: "New Chat"))
        }
    }

    private func deleteChats(offsets: IndexSet) {
        withAnimation {
            offsets.forEach { context.delete(chats[$0]) }
        }
    }
}

#Preview {
    ChatListView(networkMonitor: NetworkMonitor())
        .modelContainer(for: [User.self, Chat.self, Message.self], inMemory: true)
}
