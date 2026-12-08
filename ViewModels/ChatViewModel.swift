//
//  ChatViewModel.swift
//  BrewBeanChatApp
//
//  Created by Faizan on 27/11/2026.
//

import Foundation
import SwiftData
import Observation
import PhotosUI
import SwiftUI

@MainActor
@Observable
final class ChatViewModel {
    var messageText = ""
    var selectedImageData: Data?
    
    let chat: Chat
    let networkMonitor: NetworkMonitor
    
    private let messageService: MessageService
    private let currentUser = "Faizan"
    
    init(chat: Chat, messageService: MessageService, networkMonitor: NetworkMonitor) {
        self.chat = chat
        self.messageService = messageService
        self.networkMonitor = networkMonitor
    }
    
    func sendMessage() {
        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty || selectedImageData != nil else { return }
        
      
        let newMessage = Message(
            content: text,
            imageData: selectedImageData,
            senderName: currentUser,
            status: .sending
        )
        
        messageService.saveMessage(newMessage, to: chat)
        messageText = ""
        selectedImageData = nil
        
      
        guard networkMonitor.isConnected else {
            messageService.updateStatus(for: newMessage, to: .failed)
            return
        }
        
        
        Task {
            do {
                let serverReply = try await messageService.sendMessageToServer(text: text)
                
                messageService.updateStatus(for: newMessage, to: .sent)
                messageService.saveMessage(serverReply, to: chat)
                
              
                NotificationManager.shared.scheduleNotification(
                    title: "Brew & Bean",
                    body: serverReply.content
                )
                
            } catch {
                messageService.updateStatus(for: newMessage, to: .failed)
            }
        }
    }
}
