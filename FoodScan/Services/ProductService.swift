//
//  ProductService.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import Foundation
import Combine

class ProductService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let session = URLSession.shared
    private let coreDataManager = CoreDataManager.shared
    
    func fetchProductAsync(barcode: String) async throws -> Product? {
        isLoading = true
        errorMessage = nil
        
        defer {
            DispatchQueue.main.async {
                self.isLoading = false
            }
        }
        
        let url = URL(string: "https://world.openfoodfacts.org/api/v0/product/\(barcode).json")!
        
        do {
            let (data, _) = try await session.data(from: url)
            
            let response = try JSONDecoder().decode(ProductResponse.self, from: data)
            
            if response.status == 1 {
                return response.product
            } else {
                return nil
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Ошибка загрузки: \(error.localizedDescription)"
            }
            throw error
        }
    }
    
    func fetchProductWithCache(barcode: String) async throws -> Product? {
        if let cachedProduct = coreDataManager.getCachedProduct(barcode: barcode) {
            if !cachedProduct.isQRCode {
                return Product(
                    id: cachedProduct.barcode ?? "",
                    productName: cachedProduct.productName,
                    brands: cachedProduct.brands,
                    ingredients: cachedProduct.structuredIngredients,
                    nutriscoreGrade: cachedProduct.nutriscoreGrade,
                    imageUrl: cachedProduct.imageUrl,
                    categories: cachedProduct.categories,
                    nutritionGrades: cachedProduct.nutritionGrades
                )
            }
        }
        
        do {
            if let product = try await fetchProductAsync(barcode: barcode) {
                coreDataManager.saveProduct(barcode: barcode, product: product)
                return product
            } else {
                return nil
            }
        } catch {
            throw error
        }
    }
    
    func saveQRCode(barcode: String, content: String, customName: String? = nil) {
        coreDataManager.saveProduct(barcode: barcode, qrContent: content, qrCustomName: customName)
    }
    
    func updateCustomName(barcode: String, customName: String) {
        coreDataManager.updateCustomName(barcode: barcode, customName: customName)
    }
    
    func isProductCached(barcode: String) -> Bool {
        return coreDataManager.isProductCached(barcode: barcode)
    }
    
    func getCachedProduct(barcode: String) -> ProductCache? {
        return coreDataManager.getCachedProduct(barcode: barcode)
    }
}
