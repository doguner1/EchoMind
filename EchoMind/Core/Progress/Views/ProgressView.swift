//
//  ProgressView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI
import Charts
import Supabase

struct ProgressScreenView: View {
    @StateObject private var viewModel = ProgressViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.colorScheme) var colorScheme
    @State private var showAchievements = false
    @State private var selectedPeriod = "Haftalık"
    @State private var chartType: ChartType = .line
    
    enum ChartType {
        case line, bar
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(for: colorScheme)
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Time period selector
                        timePeriodSelector
                        
                        // Overview Stats Cards
                        overviewStatsSection
                        
                        // Stats Cards
                        statsSection
                        
                        // Weekly Chart
                        weeklyChartSection
                        
                        // Emotion Distribution
                        emotionDistributionSection
                        
                        // Weekly Comparison
                        weeklyComparisonSection
                        
                        // AI Insights
                        aiInsightsSection
                        
                        // Top Topics
                        topTopicsSection
                        
                        // Dominant Emotion
                        dominantEmotionCard
                        
                        // Recent Activity
                        recentActivitySection
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("İlerleme")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAchievements = true
                    } label: {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.appAccent)
                    }
                }
            }
            .task {
                viewModel.userId = authViewModel.currentUser?.id
                await viewModel.loadData()
            }
            .refreshable {
                await viewModel.loadData()
            }
            .sheet(isPresented: $showAchievements) {
                AchievementsView()
            }
        }
    }
    
    // MARK: - Time Period Selector
    private var timePeriodSelector: some View {
        HStack(spacing: 12) {
            ForEach(["Haftalık", "Aylık", "Yıllık"], id: \.self) { period in
                Button(action: {
                    withAnimation(.spring()) {
                        selectedPeriod = period
                    }
                    HapticManager.shared.lightImpact()
                }) {
                    Text(period)
                        .font(.subheadline)
                        .fontWeight(selectedPeriod == period ? .semibold : .regular)
                        .foregroundColor(selectedPeriod == period ? .white : Color.secondaryText(for: colorScheme))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if selectedPeriod == period {
                                    Capsule()
                                        .fill(Color.Gradients.primaryGradient)
                                } else {
                                    Capsule()
                                        .fill(Color.clear)
                                }
                            }
                        )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Overview Stats Section
    private var overviewStatsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                // Total conversations
                CompactStatCard(
                    icon: "message.fill",
                    value: "27",
                    label: "Toplam Sohbet",
                    color: .blue,
                    comparison: "+12 geçen haftadan",
                    colorScheme: colorScheme
                )
                
                // Total time
                CompactStatCard(
                    icon: "clock.fill",
                    value: "8sa 42dk",
                    label: "Toplam Süre",
                    color: .green,
                    comparison: "+2sa 15dk",
                    colorScheme: colorScheme
                )
                
                // Avg mood score
                CompactStatCard(
                    icon: "heart.fill",
                    value: "8.2",
                    label: "Ortalama Duygu",
                    color: .pink,
                    comparison: "+0.8 puan",
                    colorScheme: colorScheme
                )
                
                // Longest streak
                CompactStatCard(
                    icon: "flame.fill",
                    value: "12 gün",
                    label: "En Uzun Seri",
                    color: .orange,
                    comparison: "Kişisel rekor!",
                    colorScheme: colorScheme
                )
            }
        }
    }
    
    // MARK: - Emotion Distribution Section
    private var emotionDistributionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Duygu Dağılımı")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            VStack(spacing: 12) {
                EmotionBar(emoji: "😊", label: "Mutlu", percentage: 0.45, color: .green, colorScheme: colorScheme)
                EmotionBar(emoji: "😐", label: "Normal", percentage: 0.30, color: .yellow, colorScheme: colorScheme)
                EmotionBar(emoji: "😔", label: "Üzgün", percentage: 0.15, color: .blue, colorScheme: colorScheme)
                EmotionBar(emoji: "😰", label: "Kaygılı", percentage: 0.08, color: .orange, colorScheme: colorScheme)
                EmotionBar(emoji: "😡", label: "Kızgın", percentage: 0.02, color: .red, colorScheme: colorScheme)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
    
    // MARK: - Weekly Comparison Section
    private var weeklyComparisonSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Haftalık Karşılaştırma")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            HStack(spacing: 16) {
                // This week
                VStack(spacing: 12) {
                    Text("Bu Hafta")
                        .font(.caption)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                    
                    ZStack {
                        Circle()
                            .stroke(Color.secondaryText(for: colorScheme).opacity(0.2), lineWidth: 12)
                            .frame(width: 100, height: 100)
                        
                        Circle()
                            .trim(from: 0, to: 0.82)
                            .stroke(Color.Gradients.primaryGradient, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .frame(width: 100, height: 100)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 2) {
                            Text("8.2")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.primaryText(for: colorScheme))
                            Text("skor")
                                .font(.caption2)
                                .foregroundColor(Color.secondaryText(for: colorScheme))
                        }
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.caption2)
                        Text("+0.8")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.green)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.green.opacity(0.1))
                )
                
                // Last week
                VStack(spacing: 12) {
                    Text("Geçen Hafta")
                        .font(.caption)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                    
                    ZStack {
                        Circle()
                            .stroke(Color.secondaryText(for: colorScheme).opacity(0.2), lineWidth: 12)
                            .frame(width: 100, height: 100)
                        
                        Circle()
                            .trim(from: 0, to: 0.74)
                            .stroke(Color.secondaryText(for: colorScheme).opacity(0.5), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .frame(width: 100, height: 100)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 2) {
                            Text("7.4")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.secondaryText(for: colorScheme))
                            Text("skor")
                                .font(.caption2)
                                .foregroundColor(Color.secondaryText(for: colorScheme))
                        }
                    }
                    
                    Text("Referans")
                        .font(.caption)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.secondaryText(for: colorScheme).opacity(0.05))
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
    
    // MARK: - AI Insights Section
    private var aiInsightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.yellow)
                Text("AI İçgörüleri")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
            }
            
            VStack(spacing: 12) {
                // Positive insight
                InsightCard(
                    type: .positive,
                    title: "Harika İlerleme! 🎉",
                    message: "Bu hafta geçen haftaya göre %23 daha mutlu görünüyorsun. Özellikle hafta sonları daha pozitifsin.",
                    icon: "arrow.up.right.circle.fill",
                    colorScheme: colorScheme
                )
                
                // Suggestion insight
                InsightCard(
                    type: .suggestion,
                    title: "Öneri",
                    message: "Akşam saatlerinde daha kaygılı hissediyorsun. Uyku öncesi meditasyon denemek ister misin?",
                    icon: "lightbulb.fill",
                    actionButton: "Meditasyon Başlat",
                    colorScheme: colorScheme
                )
                
                // Pattern insight
                InsightCard(
                    type: .neutral,
                    title: "Fark Ettik",
                    message: "İş stresi en çok konuştuğun tema. Bunun hakkında daha fazla konuşmak istersen buradayım.",
                    icon: "chart.line.uptrend.xyaxis",
                    colorScheme: colorScheme
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
    
    // MARK: - Top Topics Section
    private var topTopicsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("En Çok Konuşulan Temalar")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Spacer()
                
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Text("Detaylar")
                            .font(.caption)
                        Image(systemName: "arrow.right")
                            .font(.caption2)
                    }
                    .foregroundColor(.purple)
                }
            }
            
            // Tag cloud style
            FlowLayout(spacing: 8) {
                TopicTag(title: "İş Stresi", count: 12, color: .orange, colorScheme: colorScheme)
                TopicTag(title: "Aile", count: 8, color: .blue, colorScheme: colorScheme)
                TopicTag(title: "İlişkiler", count: 7, color: .pink, colorScheme: colorScheme)
                TopicTag(title: "Gelecek Kaygısı", count: 5, color: .red, colorScheme: colorScheme)
                TopicTag(title: "Başarı", count: 4, color: .green, colorScheme: colorScheme)
                TopicTag(title: "Sağlık", count: 3, color: .purple, colorScheme: colorScheme)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: 16) {
            StatCard(
                icon: "flame.fill",
                value: "\(viewModel.currentStreak)",
                label: "Gün Serisi",
                color: .orange,
                colorScheme: colorScheme
            )
            
            StatCard(
                icon: "message.fill",
                value: "\(viewModel.totalConversations)",
                label: "Konuşma",
                color: .blue,
                colorScheme: colorScheme
            )
        }
    }
    
    // MARK: - Weekly Chart Section
    private var weeklyChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Haftalık Duygu Durumu")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            if viewModel.weeklyEmotions.isEmpty {
                emptyChartPlaceholder
            } else {
                Chart(viewModel.weeklyEmotions) { data in
                    BarMark(
                        x: .value("Gün", data.dayName),
                        y: .value("Yoğunluk", data.intensity)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.appAccent, Color.appAccent.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .cornerRadius(8)
                }
                .frame(height: 200)
                .chartYScale(domain: 0...10)
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.secondaryText(for: colorScheme))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.secondaryText(for: colorScheme))
                    }
                }
            }
        }
        .padding(20)
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(20)
        .shadow(color: Color.Shadow.light, radius: 8, x: 0, y: 4)
    }
    
    private var emptyChartPlaceholder: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 40))
                .foregroundColor(Color.secondaryText(for: colorScheme).opacity(0.5))
            
            Text("Henüz veri yok")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText(for: colorScheme))
            
            Text("Konuşmalar yaptıkça burada grafikler göreceksin")
                .font(.caption)
                .foregroundColor(Color.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Dominant Emotion Card
    private var dominantEmotionCard: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.appAccent.opacity(0.1))
                .frame(width: 60, height: 60)
                .overlay(
                    Text(viewModel.dominantEmotion.prefix(2))
                        .font(.system(size: 30))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Baskın Duygu")
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
                
                Text(viewModel.dominantEmotion)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
            }
            
            Spacer()
        }
        .padding(20)
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(20)
        .shadow(color: Color.Shadow.light, radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Recent Activity Section
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Son Aktiviteler")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            if viewModel.conversations.isEmpty {
                emptyActivityPlaceholder
            } else {
                ForEach(viewModel.conversations.prefix(5)) { conversation in
                    ActivityRow(conversation: conversation, colorScheme: colorScheme)
                }
            }
        }
        .padding(20)
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(20)
        .shadow(color: Color.Shadow.light, radius: 8, x: 0, y: 4)
    }
    
    private var emptyActivityPlaceholder: some View {
        HStack {
            Image(systemName: "clock.fill")
                .foregroundColor(Color.secondaryText(for: colorScheme).opacity(0.5))
            
            Text("Henüz aktivite yok")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText(for: colorScheme))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
}

// MARK: - Activity Row
struct ActivityRow: View {
    let conversation: Conversation
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.appAccent.opacity(0.1))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "message.fill")
                        .font(.caption)
                        .foregroundColor(.appAccent)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(conversation.title ?? "Konuşma")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(formatDate(conversation.lastMessageAt))
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Compact Stat Card Component
struct CompactStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    let comparison: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            
            HStack(spacing: 4) {
                Image(systemName: "arrow.up.right")
                    .font(.caption2)
                Text(comparison)
                    .font(.caption2)
            }
            .foregroundColor(.green)
        }
        .padding()
        .frame(width: 160)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Emotion Bar Component
struct EmotionBar: View {
    let emoji: String
    let label: String
    let percentage: Double
    let color: Color
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(emoji)
                    .font(.title3)
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                Spacer()
                Text("\(Int(percentage * 100))%")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.secondaryText(for: colorScheme).opacity(0.2))
                    
                    // Progress
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color.opacity(0.8))
                        .frame(width: geometry.size.width * percentage)
                        .animation(.spring(), value: percentage)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Insight Card Component
struct InsightCard: View {
    enum InsightType {
        case positive, suggestion, neutral, warning
        
        var color: Color {
            switch self {
            case .positive: return .green
            case .suggestion: return .blue
            case .neutral: return .purple
            case .warning: return .orange
            }
        }
    }
    
    let type: InsightType
    let title: String
    let message: String
    let icon: String
    var actionButton: String? = nil
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(type.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .foregroundColor(type.color)
                    .font(.body)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(message)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                
                if let actionButton = actionButton {
                    Button(action: {}) {
                        Text(actionButton)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(type.color)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(type.color.opacity(0.15))
                            )
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.secondaryText(for: colorScheme).opacity(0.05))
        )
    }
}

// MARK: - Topic Tag Component
struct TopicTag: View {
    let title: String
    let count: Int
    let color: Color
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            Text("\(count)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    Capsule()
                        .fill(color)
                )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(color.opacity(0.15))
        )
    }
}

// MARK: - Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                currentX += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

#Preview {
    ProgressScreenView()
        .environmentObject(AuthViewModel())
}
