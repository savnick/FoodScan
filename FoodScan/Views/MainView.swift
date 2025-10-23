//
//  MainView.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import SwiftUI

struct MainView: View {
    //MARK: - PROPERTIES
    @State private var showScanner = false
    @StateObject private var coreDataManager = CoreDataManager.shared
    @State private var showingClearAlert = false
    @State private var selectedProduct: ProductCache?
    
    //MARK: - BODY
    var body: some View {
        NavigationView {
            Group {
                if coreDataManager.cachedProducts.isEmpty {
                    mainScreen
                } else {
                    historyView
                }
            }
            .navigationTitle(coreDataManager.cachedProducts.isEmpty ? "" : "История")
            .navigationBarTitleDisplayMode(coreDataManager.cachedProducts.isEmpty ? .inline : .large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        if !coreDataManager.cachedProducts.isEmpty {
                            Button(action: {
                                showingClearAlert = true
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                        if !coreDataManager.cachedProducts.isEmpty {
                            Button(action: {
                                showScanner = true
                            }) {
                                Image(systemName: "camera.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .alert("Очистить историю", isPresented: $showingClearAlert) {
                Button("Отмена", role: .cancel) { }
                Button("Очистить", role: .destructive) {
                    coreDataManager.clearAllCache()
                    coreDataManager.loadCachedProducts()
                }
            } message: {
                Text("Это действие удалит всю историю сканирований. Отменить его будет невозможно.")
            }
            .sheet(item: $selectedProduct) { product in
                ProductDetailView(product: product)
                    .onDisappear {
                        coreDataManager.loadCachedProducts()
                    }
            }
            .sheet(isPresented: $showScanner) {
                BarcodeScannerView()
                    .onDisappear {
                        coreDataManager.loadCachedProducts()
                    }
            }
        }
        .onAppear {
            coreDataManager.loadCachedProducts()
        }
    }
    
    //MARK: - MAIN SCREEN
    private var mainScreen: some View {
        VStack(spacing: 20) {
            Image(systemName: "barcode.viewfinder")
                .font(.system(size: 100))
                .foregroundStyle(.blue)
            
            Text("FoodScan")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Сканируйте штрих-коды и QR-коды")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                showScanner = true
            }) {
                HStack {
                    Image(systemName: "camera.fill")
                    Text("Начать сканирование")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .cornerRadius(15)
            }
            .padding(.horizontal, 40)
            .padding(.top, 20)
        }
        .padding()
    }
    
    //MARK: - HISTORY VIEW
    private var historyView: some View {
        List {
            ForEach(coreDataManager.cachedProducts) { product in
                ProductRowView(product: product) {
                    selectedProduct = product
                }
            }
            .onDelete(perform: deleteProducts)
        }
    }
    
    //MARK: - FUNCTIONS
    private func deleteProducts(offsets: IndexSet) {
        for index in offsets {
            let product = coreDataManager.cachedProducts[index]
            coreDataManager.deleteCachedProduct(barcode: product.barcode ?? "")
        }
        coreDataManager.loadCachedProducts()
    }
}


//MARK: - PREVIEW
#Preview {
    MainView()
}
