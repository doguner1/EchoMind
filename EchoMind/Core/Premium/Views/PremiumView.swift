//
//  PremiumView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

struct PremiumView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.appBackground(for: colorScheme)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    // Header
                    headerSection
                    
                    // Features
                    featuresSection
                    
                    // Pricing
                    pricingSection
                    
                    // CTA Button
                    ctaButton
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
            }
            
            // Close Button
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color.secondaryText(for: colorScheme))
                    }
                    .padding()
                }
                Spacer()
            }
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "crown.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Premium'a Geç")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            Text("Tüm özelliklerin kilidini aç")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText(for: colorScheme))
        }
    }
    
    // MARK: - Features
    private var featuresSection: some View {
        VStack(spacing: 16) {
            FeatureRow(icon: "infinity", title: "Sınırsız Mesaj", description: "Günlük limit yok")
            FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Detaylı Raporlar", description: "Haftalık analiz ve öneriler")
            FeatureRow(icon: "mic.fill", title: "Sesli Mesajlar", description: "Konuşarak iletişim kur")
            FeatureRow(icon: "sparkles", title: "Gelişmiş AI", description: "Daha akıllı yanıtlar")
            FeatureRow(icon: "bell.badge.fill", title: "Özel Bildirimler", description: "Kişiselleştirilmiş hatırlatmalar")
        }
    }
    
    // MARK: - Pricing
    private var pricingSection: some View {
        VStack(spacing: 16) {
            PricingCard(
                title: "Aylık",
                price: "₺49,99",
                period: "/ay",
                isPopular: false
            )
            
            PricingCard(
                title: "Yıllık",
                price: "₺399,99",
                period: "/yıl",
                savings: "%33 tasarruf",
                isPopular: true
            )
        }
    }
    
    // MARK: - CTA Button
    private var ctaButton: some View {
        Button {
            // TODO: In-App Purchase
        } label: {
            Text("Şimdi Başla")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.Gradients.primaryGradient)
                .cornerRadius(16)
                .shadow(color: Color.appAccent.opacity(0.4), radius: 15, x: 0, y: 8)
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.appAccent.opacity(0.1))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(.appAccent)
                        .font(.title3)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.title3)
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(16)
    }
}

// MARK: - Pricing Card
struct PricingCard: View {
    let title: String
    let price: String
    let period: String
    var savings: String? = nil
    let isPopular: Bool
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(spacing: 16) {
            if isPopular {
                Text("EN POPÜLER")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange)
                    .cornerRadius(8)
            }
            
            Text(title)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(price)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(period)
                    .font(.subheadline)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            
            if let savings = savings {
                Text(savings)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.green)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            isPopular
                ? Color.appAccent.opacity(0.1)
                : Color.cardBackground(for: colorScheme)
        )
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isPopular ? Color.appAccent : Color.clear, lineWidth: 2)
        )
    }
}

#Preview {
    PremiumView()
}
