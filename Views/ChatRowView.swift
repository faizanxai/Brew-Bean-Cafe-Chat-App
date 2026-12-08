//
//  ChatRowView.swift
//  BrewBeanChatApp
//
//  Created by Faizan Nabi on 12/11/2026.
//

import SwiftUI

struct ChatRowView: View {
    let chat: Chat

    private var latestMessage: Message? {
        chat.messages.max { $0.timestamp < $1.timestamp }
    }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.accentColor.gradient)
                .frame(width: 44, height: 44)
                .overlay {
                    Text(chat.title.prefix(1).uppercased())
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(chat.title)
                    .font(.headline)
                    .foregroundStyle(Color.appText)
                    .lineLimit(1)

                Text(latestMessage?.content ?? "No messages yet")
                    .font(.subheadline)
                    .foregroundStyle(Color.appText.opacity(0.75))
                    .lineLimit(1)
            }

            Spacer()

            Text(latestMessage?.timestamp ?? chat.createdAt, style: .relative)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color.appText.opacity(0.75))
        }
        .padding(.vertical, 4)
    }
}
