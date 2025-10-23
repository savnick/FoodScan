//
//  CoreDataManager.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import Foundation
import CoreData
import Combine

class CoreDataManager: ObservableObject {
    static let shared = CoreDataManager()
    
    @Published var cachedProducts: [ProductCache] = []
    
    private init() {
        loadCachedProducts()
    }
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "ProductCacheModel")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
                loadCachedProducts()
            } catch {
            }
        }
    }
    
    func loadCachedProducts() {
        let request: NSFetchRequest<ProductCache> = ProductCache.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ProductCache.scanDate, ascending: true)]
        
        do {
            cachedProducts = try context.fetch(request)
        } catch {
            cachedProducts = []
        }
    }
    
    func isProductCached(barcode: String) -> Bool {
        let request: NSFetchRequest<ProductCache> = ProductCache.fetchRequest()
        request.predicate = NSPredicate(format: "barcode == %@", barcode)
        request.fetchLimit = 1
        
        do {
            let count = try context.count(for: request)
            return count > 0
        } catch {
            return false
        }
    }
    
    func getCachedProduct(barcode: String) -> ProductCache? {
        let request: NSFetchRequest<ProductCache> = ProductCache.fetchRequest()
        request.predicate = NSPredicate(format: "barcode == %@", barcode)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            return nil
        }
    }
    
    func saveProduct(barcode: String, product: Product? = nil, qrContent: String? = nil, qrCustomName: String? = nil) {
        if let existingProduct = getCachedProduct(barcode: barcode) {
            if let product = product {
                existingProduct.productName = product.productName
                existingProduct.brands = product.brands
                existingProduct.ingredientsJson = ProductCache.encodeIngredients(product.ingredients)
                existingProduct.nutriscoreGrade = product.nutriscoreGrade
                existingProduct.imageUrl = product.imageUrl
                existingProduct.categories = product.categories
                existingProduct.nutritionGrades = product.nutritionGrades
                existingProduct.isQRCode = false
            } else if let qrContent = qrContent {
                existingProduct.qrContent = qrContent
                existingProduct.productName = qrCustomName ?? "QR-код"
                existingProduct.isQRCode = true
            }
            saveContext()
        } else {
            _ = ProductCache(context: context, barcode: barcode, product: product, qrContent: qrContent, qrCustomName: qrCustomName)
            saveContext()
        }
    }
    
    func updateCustomName(barcode: String, customName: String) {
        if let cachedProduct = getCachedProduct(barcode: barcode) {
            cachedProduct.productName = customName
            saveContext()
        } else {
        }
    }
    
    func deleteCachedProduct(barcode: String) {
        if let cachedProduct = getCachedProduct(barcode: barcode) {
            context.delete(cachedProduct)
            saveContext()
        }
    }
    
    func clearAllCache() {
        let request: NSFetchRequest<NSFetchRequestResult> = ProductCache.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        
        do {
            try context.execute(deleteRequest)
            saveContext()
        } catch {
        }
    }
    
}

// MARK: - ProductCache Extension
extension ProductCache {
    
    convenience init(context: NSManagedObjectContext, barcode: String, product: Product? = nil, qrContent: String? = nil, qrCustomName: String? = nil) {
        self.init(context: context)
        self.barcode = barcode
        self.scanDate = Date()
        
        if let product = product {
            self.isQRCode = false
            self.productName = product.productName
            self.brands = product.brands
            self.ingredientsJson = Self.encodeIngredients(product.ingredients)
            self.nutriscoreGrade = product.nutriscoreGrade
            self.imageUrl = product.imageUrl
            self.categories = product.categories
            self.nutritionGrades = product.nutritionGrades
        } else if let qrContent = qrContent {
            self.isQRCode = true
            self.productName = qrCustomName ?? "QR-код"
            self.qrContent = qrContent
        }
    }
    
    var displayName: String {
        if let name = productName, !name.isEmpty {
            return name
        } else {
            return "Неизвестный продукт"
        }
    }
    
    var structuredIngredients: [Ingredient]? {
        return decodeIngredients(ingredientsJson)
    }
    
    static func encodeIngredients(_ ingredients: [Ingredient]?) -> String? {
        guard let ingredients = ingredients else { return nil }
        
        do {
            let data = try JSONEncoder().encode(ingredients)
            return String(data: data, encoding: .utf8)
        } catch {
            return nil
        }
    }
    
    private func decodeIngredients(_ jsonString: String?) -> [Ingredient]? {
        guard let jsonString = jsonString,
              let data = jsonString.data(using: .utf8) else { return nil }
        
        do {
            return try JSONDecoder().decode([Ingredient].self, from: data)
        } catch {
            return nil
        }
    }
    
    var brandName: String {
        return brands ?? "Неизвестный бренд"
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

