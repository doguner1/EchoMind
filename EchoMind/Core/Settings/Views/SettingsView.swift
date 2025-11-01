//
//  SettingsView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @StateObject private var notificationManager = NotificationManager.shared
    
    @AppStorage("selectedTheme") private var selectedTheme = "system"
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("dailyReminderEnabled") private var dailyReminderEnabled = false
    @AppStorage("dailyReminderHour") private var dailyReminderHour = 20
    @AppStorage("weeklyReportEnabled") private var weeklyReportEnabled = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(for: colorScheme)
                    .ignoresSafeArea()
                
                List {
                    // Appearance Section
                    Section {
                        Picker("Tema", selection: $selectedTheme) {
                            Text("Sistem").tag("system")
                            Text("Açık").tag("light")
                            Text("Koyu").tag("dark")
                        }
                        .pickerStyle(.menu)
                    } header: {
                        Text("Görünüm")
                    }
                    
                    // Notifications Section
                    Section {
                        Toggle("Bildirimler", isOn: $notificationsEnabled)
                            .onChange(of: notificationsEnabled) { newValue in
                                if newValue {
                                    Task {
                                        await notificationManager.requestPermission()
                                    }
                                } else {
                                    notificationManager.cancelAllNotifications()
                                }
                            }
                        
                        if notificationsEnabled {
                            Toggle("Günlük Hatırlatıcı", isOn: $dailyReminderEnabled)
                                .onChange(of: dailyReminderEnabled) { newValue in
                                    if newValue {
                                        notificationManager.scheduleDailyReminder(hour: dailyReminderHour, minute: 0)
                                    } else {
                                        notificationManager.cancelDailyReminder()
                                    }
                                }
                            
                            if dailyReminderEnabled {
                                Picker("Saat", selection: $dailyReminderHour) {
                                    ForEach(0..<24) { hour in
                                        Text("\(hour):00").tag(hour)
                                    }
                                }
                                .onChange(of: dailyReminderHour) { newValue in
                                    notificationManager.scheduleDailyReminder(hour: newValue, minute: 0)
                                }
                            }
                            
                            Toggle("Haftalık Rapor", isOn: $weeklyReportEnabled)
                                .onChange(of: weeklyReportEnabled) { newValue in
                                    if newValue {
                                        notificationManager.scheduleWeeklyReportNotification()
                                    }
                                }
                        }
                    } header: {
                        Text("Bildirimler")
                    }
                    
                    // Account Section
                    Section {
                        NavigationLink {
                            ChangePasswordView()
                        } label: {
                            Label("Şifre Değiştir", systemImage: "lock.fill")
                        }
                        
                        NavigationLink {
                            ChangeEmailView()
                        } label: {
                            Label("Email Değiştir", systemImage: "envelope.fill")
                        }
                        
                        Button(role: .destructive) {
                            // TODO: Delete account
                        } label: {
                            Label("Hesabı Sil", systemImage: "trash.fill")
                        }
                    } header: {
                        Text("Hesap")
                    }
                    
                    // About Section
                    Section {
                        HStack {
                            Text("Versiyon")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(Color.secondaryText(for: colorScheme))
                        }
                    } header: {
                        Text("Hakkında")
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Bitti") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Change Password View
struct ChangePasswordView: View {
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.appBackground(for: colorScheme)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                SecureField("Mevcut Şifre", text: $currentPassword)
                    .textFieldStyle(.roundedBorder)
                
                SecureField("Yeni Şifre", text: $newPassword)
                    .textFieldStyle(.roundedBorder)
                
                SecureField("Yeni Şifre (Tekrar)", text: $confirmPassword)
                    .textFieldStyle(.roundedBorder)
                
                Button {
                    // TODO: Change password
                    dismiss()
                } label: {
                    Text("Şifreyi Değiştir")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.appAccent)
                        .cornerRadius(12)
                }
                .disabled(newPassword.isEmpty || newPassword != confirmPassword)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Şifre Değiştir")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Change Email View
struct ChangeEmailView: View {
    @State private var newEmail = ""
    @State private var password = ""
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.appBackground(for: colorScheme)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                TextField("Yeni Email", text: $newEmail)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                
                SecureField("Şifre", text: $password)
                    .textFieldStyle(.roundedBorder)
                
                Button {
                    // TODO: Change email
                    dismiss()
                } label: {
                    Text("Email'i Değiştir")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.appAccent)
                        .cornerRadius(12)
                }
                .disabled(newEmail.isEmpty || password.isEmpty)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Email Değiştir")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
}
