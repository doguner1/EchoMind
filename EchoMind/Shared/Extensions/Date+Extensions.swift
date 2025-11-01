//
//  Date+Extensions.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation

extension Date {
    
    // MARK: - Formatted Strings
    func formatted(as format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: self)
    }
    
    var timeAgo: String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month, .weekOfYear, .day, .hour, .minute], from: self, to: now)
        
        if let year = components.year, year > 0 {
            return "\(year) yıl önce"
        }
        if let month = components.month, month > 0 {
            return "\(month) ay önce"
        }
        if let week = components.weekOfYear, week > 0 {
            return "\(week) hafta önce"
        }
        if let day = components.day, day > 0 {
            return day == 1 ? "Dün" : "\(day) gün önce"
        }
        if let hour = components.hour, hour > 0 {
            return "\(hour) saat önce"
        }
        if let minute = components.minute, minute > 0 {
            return "\(minute) dakika önce"
        }
        return "Az önce"
    }
    
    var shortTime: String {
        formatted(as: "HH:mm")
    }
    
    var shortDate: String {
        formatted(as: "dd MMM")
    }
    
    var fullDate: String {
        formatted(as: "dd MMMM yyyy")
    }
    
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }
    
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    func adding(hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self
    }
}
