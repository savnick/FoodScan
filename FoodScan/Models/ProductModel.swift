//
//  ProductModel.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import Foundation

struct Ingredient: Codable, Identifiable {
    let id: String
    let text: String
}

struct ProductResponse: Codable {
    let status: Int
    let statusVerbose: String
    let product: Product?
    
    enum CodingKeys: String, CodingKey {
        case status
        case statusVerbose = "status_verbose"
        case product
    }
}

struct Product: Codable, Identifiable {
    let id: String
    let productName: String?
    let brands: String?
    let ingredients: [Ingredient]?
    let nutriscoreGrade: String?
    let imageUrl: String?
    let categories: String?
    let nutritionGrades: String?
    
    
    enum CodingKeys: String, CodingKey {
        case id = "code"
        case productName = "product_name"
        case brands
        case ingredients
        case nutriscoreGrade = "nutriscore_grade"
        case imageUrl = "image_url"
        case categories
        case nutritionGrades = "nutrition_grades"
    }
    
    var displayName: String {
        if let name = productName, !name.isEmpty {
            return name
        } else if let brand = brands, !brand.isEmpty {
            return brand
        } else {
            return "Неизвестный продукт"
        }
    }
    
    var brandName: String {
        return brands ?? "Неизвестный бренд"
    }
    
    var ingredientsString: String {
        // Используем структурированные ингредиенты
        if let structuredIngredients = ingredients, !structuredIngredients.isEmpty {
            return structuredIngredients.map { $0.text }.joined(separator: ", ")
        }
        return "Ингредиенты не указаны"
    }
    
    var structuredIngredients: [Ingredient] {
        return ingredients ?? []
    }
    
    var nutritionScore: String {
        guard let grade = nutriscoreGrade, !grade.isEmpty else {
            return "Не указан"
        }
        return grade.uppercased()
    }
    
    var nutritionScoreColor: String {
        switch nutriscoreGrade?.lowercased() {
        case "a": return "green"
        case "b": return "lightgreen"
        case "c": return "yellow"
        case "d": return "orange"
        case "e": return "red"
        default: return "gray"
        }
    }
}

enum BarcodeType {
    case product(String)
    case qrCode(String)
    
    static func from(code: String) -> BarcodeType {
        let cleanCode = code.replacingOccurrences(of: " ", with: "")
        
        // Проверяем штрих-коды продуктов (8-13 цифр)
        if cleanCode.range(of: "^\\d{8,13}$", options: .regularExpression) != nil {
            return .product(cleanCode)
        }
        
        // Все остальное считаем QR-кодом
        return .qrCode(cleanCode)
    }
}
