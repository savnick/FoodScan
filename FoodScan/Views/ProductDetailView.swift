//
//  ProductDetailView.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import SwiftUI

struct ProductDetailView: View {
    let product: ProductCache
    @Environment(\.dismiss) private var dismiss
    @State private var customName: String = ""
    @State private var isEditingName = false
    @State private var editingName: String = ""
    @State private var showingShareSheet = false
    private let coreDataManager = CoreDataManager.shared
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Заголовок с inline редактированием
                    VStack(alignment: .leading, spacing: 16) {
                        // Тип продукта с цветовой схемой
                        HStack {
                            if product.isQRCode {
                                Image(systemName: "qrcode")
                                    .foregroundColor(.purple)
                                Text("QR-код")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Color.purple.opacity(0.1))
                                    )
                            } else {
                                Image(systemName: "barcode")
                                    .foregroundColor(.blue)
                                Text("Штрих-код")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Color.blue.opacity(0.1))
                                    )
                            }
                            Spacer()
                        }
                        
                        // Редактирование имени
                        HStack(spacing: 12) {
                            if isEditingName {
                                TextField("Название", text: $editingName)
                                    .textFieldStyle(.roundedBorder)
                                    .onSubmit {
                                        saveEditingName()
                                    }
                            } else {
                                Text(customName.isEmpty ? product.displayName : customName)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(.systemGray6))
                                    )
                            }
                            
                            Button(action: {
                                if isEditingName {
                                    saveEditingName()
                                } else {
                                    startEditingName()
                                }
                            }) {
                                Image(systemName: isEditingName ? "checkmark.circle.fill" : "pencil.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(isEditingName ? .green : .blue)
                            }
                            .scaleEffect(isEditingName ? 1.1 : 1.0)
                            .animation(.easeInOut(duration: 0.2), value: isEditingName)
                        }
                        
                        Text(product.brandName)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
                    
                    if product.isQRCode {
                        // QR-код контент
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "qrcode")
                                    .foregroundColor(.purple)
                                Text("Содержимое QR-кода")
                                    .font(.headline)
                            }
                            
                            Text(product.qrContent ?? "Нет содержимого")
                                .font(.body)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.purple.opacity(0.1))
                                )
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        )
                    } else {
                        // Информация о продукте
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "leaf")
                                    .foregroundColor(.blue)
                                Text("Пищевая ценность")
                                    .font(.headline)
                                
                                Spacer()
                            }
                            
                            HStack(spacing: 16) {
                                // Nutri-Score иконка с улучшенным дизайном
                                ZStack {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(nutriscoreColor)
                                        .frame(width: 70, height: 70)
                                        .shadow(color: nutriscoreColor.opacity(0.3), radius: 8, x: 0, y: 4)
                                    
                                    Text(nutriscoreGrade)
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                }
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(nutriscoreDescription)
                                        .font(.body)
                                        .fontWeight(.medium)
                                        .foregroundColor(.primary)
                                    
                                    Text(nutriscoreSubtitle)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.leading)
                                    
                                    if let score = nutriScoreValue {
                                        HStack(spacing: 4) {
                                            Image(systemName: "star.fill")
                                                .font(.caption2)
                                                .foregroundColor(.orange)
                                            Text("Оценка: \(score)/100")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                Spacer()
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        )
                        
                        // Ингредиенты
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "list.bullet")
                                    .foregroundColor(.green)
                                Text("Ингредиенты")
                                    .font(.headline)
                                
                                Spacer()
                            }
                            
                            let parsedIngredients = getIngredientsList()
                            
                            if parsedIngredients.isEmpty {
                                Text("Ингредиенты не указаны")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .italic()
                            } else {
                                ScrollView {
                                    LazyVStack(alignment: .leading, spacing: 6) {
                                        ForEach(Array(parsedIngredients.enumerated()), id: \.offset) { index, ingredient in
                                            HStack(alignment: .top, spacing: 10) {
                                                Text("\(index + 1).")
                                                    .font(.caption)
                                                    .foregroundColor(.green)
                                                    .fontWeight(.medium)
                                                    .frame(width: 20, alignment: .leading)
                                                
                                                Text(ingredient)
                                                    .font(.body)
                                                    .foregroundColor(.primary)
                                                    .multilineTextAlignment(.leading)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                            }
                                            .padding(.vertical, 2)
                                        }
                                    }
                                }
                                .frame(maxHeight: 250)
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        )
                        
                    }
                    
                    // Информация о сканировании
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(.gray)
                            Text("Информация о сканировании")
                                .font(.headline)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Код:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(product.barcode ?? "")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                            
                            HStack {
                                Text("Дата:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(formatDate(product.scanDate ?? Date()))
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
                }
                .padding()
            }
            .navigationTitle("Детали")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Закрыть") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingShareSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.blue)
                    }
                }
            }
            .onAppear {
                customName = product.productName ?? ""
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(activityItems: [shareText])
            }
        }
    }
    
    private var shareText: String {
        var text = ""
        
        if product.isQRCode {
            text = "QR-код: \(customName)\n"
            text += "Содержимое: \(product.qrContent ?? "Нет содержимого")\n"
            text += "Дата сканирования: \(formatDate(product.scanDate ?? Date()))"
        } else {
            text = "Продукт: \(customName)\n"
            
            if let brand = product.brands, !brand.isEmpty {
                text += "Бренд: \(brand)\n"
            }
            
            let ingredients = getIngredientsList()
            if !ingredients.isEmpty {
                text += "Ингредиенты:\n"
                for (index, ingredient) in ingredients.enumerated() {
                    text += "\(index + 1). \(ingredient)\n"
                }
            }
            
            if let nutriscore = product.nutriscoreGrade, !nutriscore.isEmpty {
                text += "Пищевая ценность: \(nutriscore.uppercased())\n"
            }
            
            text += "Дата сканирования: \(formatDate(product.scanDate ?? Date()))"
        }
        
        return text
    }
    
    private var nutriscoreGrade: String {
        NutriScoreHelper.displayGrade(for: product.nutriscoreGrade)
    }
    
    private var nutriscoreColor: Color {
        NutriScoreHelper.color(for: product.nutriscoreGrade)
    }
    
    private var nutriscoreDescription: String {
        NutriScoreHelper.description(for: product.nutriscoreGrade)
    }
    
    private var nutriscoreSubtitle: String {
        NutriScoreHelper.subtitle(for: product.nutriscoreGrade)
    }
    
    private var nutriScoreValue: Int? {
        // Пытаемся извлечь числовое значение из nutritionGrades
        if let nutritionGrades = product.nutritionGrades,
           let score = Int(nutritionGrades) {
            return score
        }
        return nil
    }
    
    private func startEditingName() {
        editingName = customName
        isEditingName = true
    }
    
    private func saveEditingName() {
        customName = editingName
        isEditingName = false
        coreDataManager.updateCustomName(barcode: product.barcode ?? "", customName: customName)
    }
    
    
    private func formatDate(_ date: Date) -> String {
        date.formattedShort()
    }
    
    private func getIngredientsList() -> [String] {
        return product.structuredIngredients?.map { $0.text } ?? []
    }
    
}


#Preview {
    ProductDetailView(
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
        )
    )
}
