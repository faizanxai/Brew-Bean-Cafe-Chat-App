//
//  ChatDetailView.swift
//  BrewBeanChatApp
//
//  Created by Faizan Nabi on 12/11/2026.
//

import SwiftUI
import SwiftData
import PhotosUI

struct ChatDetailView: View {
    @Environment(\.modelContext) private var context
    @State private var viewModel: ChatViewModel
    @Query private var messages: [Message]

    @State private var pickerItem: PhotosPickerItem?
    @FocusState private var isInputFocused: Bool

    let currentUser = "Faizan"

    private let cardTextColor = Color(red: 0.24, green: 0.14, blue: 0.08)

    init(chat: Chat, context: ModelContext, networkMonitor: NetworkMonitor) {
        let service = MockMessageService(context: context)
        _viewModel = State(initialValue: ChatViewModel(chat: chat, messageService: service, networkMonitor: networkMonitor))

        let chatID = chat.id
        _messages = Query(filter: #Predicate<Message> { $0.chat?.id == chatID }, sort: \.timestamp)
    }

    var body: some View {
        VStack(spacing: 0) {
            if !viewModel.networkMonitor.isConnected { offlineBanner }

            ZStack {
                Color.appbackground
                    .onTapGesture {
                        isInputFocused = false
                    }

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                messageBubble(for: message).id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) {
                        if let last = messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                if messages.isEmpty {
                    ContentUnavailableView {
                        Label("No Messages", systemImage: "bubble.left.and.bubble.right")
                            .foregroundStyle(Color.appText)
                    } description: {
                        Text("Send a message to start chatting with Brew & Bean.")
                            .foregroundStyle(Color.appText.opacity(0.75))
                    }
                }
            }

            if let imageData = viewModel.selectedImageData, let uiImage = UIImage(data: imageData) {
                HStack {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Button {
                        viewModel.selectedImageData = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.gray)
                    }
                    Spacer()
                }
                .padding()
                .background(Color.white)
            }

            HStack(spacing: 12) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(.accent)
                }
                .onChange(of: pickerItem) {
                    Task {
                        if let data = try? await pickerItem?.loadTransferable(type: Data.self) {
                            viewModel.selectedImageData = data
                        }
                    }
                }

                TextField("Message...", text: $viewModel.messageText, axis: .vertical)
                    .foregroundStyle(cardTextColor)
                    .tint(.accentColor)
                    .focused($isInputFocused)
                    .lineLimit(1...4)
                    .padding(12)
                    .background(Color.white, in: .rect(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.accentColor.opacity(0.3)))
                    .accessibilityIdentifier("messageComposer")

                Button {
                    isInputFocused = false
                    viewModel.sendMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(Color.accentColor, in: Circle())
                }
                .disabled(viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && viewModel.selectedImageData == nil)
                .accessibilityIdentifier("sendButton")
            }
            .padding()
            .background(Color.appbackground.shadow(.drop(radius: 2, y: -2)))
        }
        .background(Color.appbackground.ignoresSafeArea())
        .navigationTitle(viewModel.chat.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await NotificationManager.shared.requestPermission()
        }
    }

    private var offlineBanner: some View {
        Text("Offline Mode - Messages will fail to send")
            .font(.caption)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(6)
            .background(.red.opacity(0.8))
    }

    private func messageBubble(for message: Message) -> some View {
        let isMe = message.senderName == currentUser

        return HStack {
            if isMe { Spacer() }

            VStack(alignment: isMe ? .trailing : .leading, spacing: 4) {
                if let data = message.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: 200, maxHeight: 200)
                        .clipShape(.rect(cornerRadius: 12))
                }

                if !message.content.isEmpty {
                    Text(message.content)
                        .padding(12)
                        .background(isMe ? Color.accentColor : Color.white)
                        .foregroundStyle(isMe ? .white : cardTextColor)
                        .clipShape(.rect(cornerRadius: 16))
                }

                HStack(spacing: 4) {
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundStyle(Color.appText.opacity(0.75))
                    if isMe { statusIcon(for: message.status) }
                }
            }

            if !isMe { Spacer() }
        }
    }

    @ViewBuilder
    private func statusIcon(for status: MessageStatus) -> some View {
        switch status {
        case .sending:
            Image(systemName: "clock")
                .font(.caption2)
                .foregroundStyle(Color.appText.opacity(0.75))
        case .sent:
            Image(systemName: "checkmark")
                .font(.caption2)
                .foregroundStyle(.blue)
        case .failed:
            Image(systemName: "exclamationmark.circle")
                .font(.caption2)
                .foregroundStyle(.red)
        }
    }
}
