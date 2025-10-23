//
//  ProductRowView.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import SwiftUI

struct ProductRowView: View {
    let product: ProductCache
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    if !product.isQRCode, let brand = product.brands, !brand.isEmpty {
                        Text(brand)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(formatDate(product.scanDate ?? Date()))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if product.isQRCode {
                    Image(systemName: "qrcode")
                        .foregroundColor(.purple)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(Color.purple.opacity(0.1))
                        )
                } else {
                    Image(systemName: "barcode")
                        .foregroundColor(.blue)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                        )
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }
}

#Preview {
    ProductRowView(
        product: ProductCache(
            context: CoreDataManager.shared.context,
            barcode: "1234567890123",
            product: Product(
                id: "1234567890123",
                productName: "Тестовый Продукт",
                brands: "Тестовый Бренд",
                ingredients: nil,
                nutriscoreGrade: "a",
                imageUrl: "https://example.com/image.jpg",
                categories: "Напитки, Соки",
                nutritionGrades: "A"
            )
        ),
        onTap: {}
    )
}
