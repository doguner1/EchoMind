//
//  ChatView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI
import Supabase

struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    @StateObject private var cacheManager = CacheManager.shared
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(for: colorScheme)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Offline Banner
                    if cacheManager.isOffline {
                        HStack {
                            Image(systemName: "wifi.slash")
                                .foregroundColor(.white)
                            Text("İnternet bağlantısı yok")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(Color.orange)
                    }
                    
                    // Messages List
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.messages) { message in
                                    MessageBubble(message: message, colorScheme: colorScheme)
                                        .id(message.id)
                                        .transition(.asymmetric(
                                            insertion: .scale(scale: 0.8).combined(with: .opacity),
                                            removal: .opacity
                                        ))
                                }
                                
                                // Typing Indicator
                                if viewModel.isLoading {
                                    TypingIndicator(colorScheme: colorScheme)
                                }
                            }
                            .padding()
                        }
                        .onChange(of: viewModel.messages.count) { _ in
                            if let lastMessage = viewModel.messages.last {
                                withAnimation {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                    
                    // Input Bar
                    inputBar
                }
            }
            .navigationTitle("Sohbet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.clearMessages()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.appAccent)
                    }
                }
            }
            .task {
                viewModel.userId = authViewModel.currentUser?.id
                await viewModel.loadMessages()
            }
        }
    }
    
    // MARK: - Input Bar
    private var inputBar: some View {
        HStack(spacing: 12) {
            // Voice Button
            VoiceRecordButton(viewModel: viewModel)
            
            // Text Field
            TextField("Mesajınızı yazın...", text: $viewModel.inputText, axis: .vertical)
                .padding(12)
                .background(Color.cardBackground(for: colorScheme))
                .cornerRadius(20)
                .lineLimit(1...5)
                .disabled(viewModel.isLoading)
            
            // Send Button
            Button {
                Task {
                    await viewModel.sendMessage()
                }
            } label: {
                Image(systemName: viewModel.inputText.isEmpty ? "paperplane" : "paperplane.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        viewModel.inputText.isEmpty
                            ? LinearGradient(colors: [Color.gray], startPoint: .leading, endPoint: .trailing)
                            : Color.Gradients.primaryGradient
                    )
                    .clipShape(Circle())
            }
            .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
        }
        .padding()
        .background(Color.appBackground(for: colorScheme))
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: Message
    let colorScheme: ColorScheme
    
    var isUser: Bool {
        message.senderType == "user"
    }
    
    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }
            
            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(isUser ? .white : Color.primaryText(for: colorScheme))
                    .padding(12)
                    .background(
                        Group {
                            if isUser {
                                Color.Gradients.primaryGradient
                            } else {
                                Color.cardBackground(for: colorScheme)
                            }
                        }
                    )
                    .cornerRadius(16)
                
                Text(formatDate(message.createdAt))
                    .font(.caption2)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            
            if !isUser { Spacer(minLength: 60) }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Typing Indicator
struct TypingIndicator: View {
    let colorScheme: ColorScheme
    @State private var animationAmount = 0.0
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.appAccent)
                    .frame(width: 8, height: 8)
                    .scaleEffect(animationAmount == Double(index) ? 1.2 : 0.8)
                    .animation(
                        .easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                        value: animationAmount
                    )
            }
        }
        .padding(12)
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 60)
        .onAppear {
            animationAmount = 1.0
        }
    }
}

// MARK: - Voice Record Button
struct VoiceRecordButton: View {
    @ObservedObject var viewModel: ChatViewModel
    @StateObject private var audioService = AudioService.shared
    @State private var isRecording = false
    @State private var showPermissionAlert = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Button {
            if isRecording {
                stopRecording()
            } else {
                startRecording()
            }
        } label: {
            Image(systemName: isRecording ? "stop.circle.fill" : "mic.fill")
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(
                    isRecording
                        ? LinearGradient(colors: [Color.red], startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [Color.appAccent], startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(Circle())
                .scaleEffect(isRecording ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.3), value: isRecording)
        }
        .alert("Mikrofon İzni Gerekli", isPresented: $showPermissionAlert) {
            Button("Ayarlar'a Git") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("İptal", role: .cancel) { }
        } message: {
            Text("Sesli mesaj göndermek için mikrofon iznine ihtiyacımız var. Lütfen Ayarlar'dan izin verin.")
        }
    }
    
    private func startRecording() {
        Task {
            let hasPermission = await audioService.requestMicrophonePermission()
            if hasPermission {
                do {
                    try audioService.startRecording()
                    await MainActor.run {
                        isRecording = true
                    }
                } catch {
                    print("❌ Recording failed: \(error)")
                }
            } else {
                await MainActor.run {
                    showPermissionAlert = true
                }
            }
        }
    }
    
    private func stopRecording() {
        if let url = audioService.stopRecording() {
            print("Recording saved: \(url)")
            
            // Send voice message
            Task {
                await viewModel.sendVoiceMessage(audioURL: url)
            }
        }
        isRecording = false
    }
}

#Preview {
    ChatView()
        .environmentObject(AuthViewModel())
}
