//
//  Utils.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import Foundation
import SwiftUI

// MARK: - Date Formatter
extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter
    }()
}

// MARK: - Date Extension
extension Date {
    func formattedShort() -> String {
        return DateFormatter.shortDate.string(from: self)
    }
}

// MARK: - Color Extensions
extension Color {
    static let nutriscoreA = Color(red: 0.2, green: 0.7, blue: 0.3)
    static let nutriscoreB = Color(red: 0.4, green: 0.8, blue: 0.4)
    static let nutriscoreC = Color(red: 1.0, green: 0.8, blue: 0.0)
    static let nutriscoreD = Color(red: 1.0, green: 0.6, blue: 0.0)
    static let nutriscoreE = Color(red: 0.9, green: 0.2, blue: 0.2)
    static let nutriscoreUnknown = Color(red: 0.6, green: 0.6, blue: 0.6)
}

// MARK: - NutriScore Helper
struct NutriScoreHelper {
    static func color(for grade: String?) -> Color {
        switch grade?.lowercased() {
        case "a": return .nutriscoreA
        case "b": return .nutriscoreB
        case "c": return .nutriscoreC
        case "d": return .nutriscoreD
        case "e": return .nutriscoreE
        default: return .nutriscoreUnknown
        }
    }
    
    static func description(for grade: String?) -> String {
        switch grade?.lowercased() {
        case "a": return "Отличное качество"
        case "b": return "Хорошее качество"
        case "c": return "Среднее качество"
        case "d": return "Плохое качество"
        case "e": return "Очень плохое качество"
        default: return "Не указан"
        }
    }
    
    static func subtitle(for grade: String?) -> String {
        switch grade?.lowercased() {
        case "a": return "Рекомендуется к употреблению"
        case "b": return "Хороший выбор для здоровья"
        case "c": return "Умеренное потребление"
        case "d": return "Ограниченное потребление"
        case "e": return "Избегайте частого употребления"
        default: return "Пищевая ценность не оценена"
        }
    }
    
    static func displayGrade(for grade: String?) -> String {
        guard let grade = grade, !grade.isEmpty, grade.lowercased() != "unknown" else {
            return "?"
        }
        return grade.uppercased()
    }
}
