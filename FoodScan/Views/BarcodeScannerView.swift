//
//  BarcodeScannerView.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import SwiftUI
import AVFoundation

struct BarcodeScannerView: View {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var productService = ProductService()
    @State private var alertType: AlertType? = nil
    @State private var showScanningLine = true
    @State private var frameColor: Color = .white
    @State private var scannedProduct: Product? = nil
    @State private var scannedQRCode: String? = nil
    @State private var showNamePrompt = false
    @State private var tempCustomName = ""
    @State private var lastScannedCode = ""
    @State private var showScanningResults = false
    @State private var currentBarcodeType: BarcodeType? = nil
    @State private var isEditingName = false
    @State private var editingName = ""
    @Environment(\.dismiss) private var dismiss
    
    enum AlertType: Identifiable {
        case error(String)
        case permissionDenied
        case productNotFound(String)
        case apiError(String)
        
        var id: String {
            switch self {
            case .error(let message):
                return "ошибка_\(message)"
            case .permissionDenied:
                return "доступ_запрещен"
            case .productNotFound(let barcode):
                return "продукт_не_найден_\(barcode)"
            case .apiError(let message):
                return "ошибка_api_\(message)"
            }
        }
    }
    
    // MARK: - Body
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if showScanningResults {
                    scanningResultsView
                } else {
                    cameraView
                    scanningOverlay(geometry: geometry.size)
                    topControls
                    bottomInstructions
                }
            }
            .animation(.easeInOut(duration: 0.25), value: showNamePrompt)
            .onAppear {
                checkCameraPermission()
                setupScanningArea(width: geometry.size.width, height: geometry.size.height)
            }
            .onChange(of: geometry.size) { newSize in
                cameraManager.updateOrientation()
                setupScanningArea(width: newSize.width, height: newSize.height)
            }
            .onChange(of: cameraManager.scannedCode) { newValue in
                handleCodeScanned(newValue)
            }
            .onChange(of: productService.errorMessage) { newValue in
                handleErrorMessage(newValue)
            }
            .alert(item: $alertType) { alertType in
                createAlert(for: alertType)
            }
        }
    }
    
    // MARK: - Subviews
    private var cameraView: some View {
        CameraView(cameraManager: cameraManager)
            .edgesIgnoringSafeArea(.all)
    }
    
    private func scanningOverlay(geometry: CGSize) -> some View {
        ScanningArea(
            geometry: geometry,
            frameColor: frameColor,
            showScanningLine: showScanningLine
        )
    }
    
    private var topControls: some View {
        VStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding(12)
                        .background(
                            Circle()
                                .fill(Color.black.opacity(0.7))
                        )
                }
                
                Spacer()
                
                Button(action: toggleFlashlight) {
                    Image(systemName: cameraManager.isFlashlightOn ? "flashlight.on.fill" : "flashlight.off.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding(12)
                        .background(
                            Circle()
                                .fill(cameraManager.isFlashlightOn ? Color.yellow.opacity(0.8) : Color.black.opacity(0.7))
                        )
                }
                .disabled(false)
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
            
            Spacer()
        }
    }
    
    private var bottomInstructions: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 16) {
                Text("Наведите камеру на штрих-код или QR-код")
                    .font(.headline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Text("Код будет отсканирован автоматически")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.bottom, 50)
        }
    }
    
    private var scanningResultsView: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [.green.opacity(0.2), .green.opacity(0.1)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                            .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Код отсканирован")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        if let barcodeType = currentBarcodeType {
                            switch barcodeType {
                            case .product:
                                Text("Штрих-код продукта")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Color.blue.opacity(0.1))
                                    )
                            case .qrCode:
                                Text("QR-код")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Color.purple.opacity(0.1))
                                    )
                            }
                        }
                    }
                }
                .padding(.top, 20)
                
                VStack(spacing: 16) {
                    if let barcodeType = currentBarcodeType {
                        switch barcodeType {
                        case .product(let barcode):
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "barcode")
                                        .foregroundColor(.blue)
                                    Text("Штрих-код")
                                        .font(.system(size: 17, weight: .semibold))
                                    Spacer()
                                }
                                
                                Text(barcode)
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(.blue)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.blue.opacity(0.1))
                                    )
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                            )
                            
                            if let product = scannedProduct {
                                VStack(spacing: 12) {
                                    HStack {
                                        Image(systemName: "info.circle")
                                            .foregroundColor(.green)
                                        Text("Информация о продукте")
                                            .font(.system(size: 17, weight: .semibold))
                                        Spacer()
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 8) {
                                        if let productName = product.productName, !productName.isEmpty {
                                            InfoRow(icon: "tag", title: "Название", value: productName)
                                        }
                                        if let brands = product.brands, !brands.isEmpty {
                                            InfoRow(icon: "building.2", title: "Бренд", value: brands)
                                        }
                                        if let nutriscoreGrade = product.nutriscoreGrade, !nutriscoreGrade.isEmpty {
                                            InfoRow(
                                                icon: "leaf",
                                                title: "Пищевая ценность",
                                                value: nutriscoreGrade.uppercased(),
                                                valueColor: nutriscoreColor(nutriscoreGrade)
                                            )
                                        }
                                    }
                                }
                                .padding(20)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(.systemBackground))
                                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                                )
                            } else {
                                VStack(spacing: 8) {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Загрузка информации о продукте...")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                .padding(40)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(.systemGray6))
                                )
                            }
                            
                        case .qrCode(let qrCode):
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "qrcode")
                                        .foregroundColor(.purple)
                                    Text("QR-код")
                                        .font(.system(size: 17, weight: .semibold))
                                    Spacer()
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Содержимое:")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .textCase(.uppercase)
                                        .font(.system(size: 10, weight: .medium))
                                    
                                    Text(qrCode)
                                        .font(.body)
                                        .foregroundColor(.primary)
                                        .multilineTextAlignment(.leading)
                                        .padding(16)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(Color(.systemGray6))
                                        )
                                }
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "pencil")
                            .foregroundColor(.orange)
                        Text("Название")
                            .font(.system(size: 17, weight: .semibold))
                        Spacer()
                    }
                    
                    HStack(spacing: 12) {
                        if isEditingName {
                            TextField("Название", text: $editingName)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit {
                                    saveEditingName()
                                }
                        } else {
                            Text(tempCustomName.isEmpty ? "Без названия" : tempCustomName)
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(tempCustomName.isEmpty ? .secondary : .primary)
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
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                .padding(.horizontal, 20)
                
                VStack(spacing: 16) {
                    Button("Сканировать еще") {
                        resetScanning()
                    }
                    .buttonStyle(CustomButtonStyle(backgroundColor: .blue, textColor: .white))
                    
                    Button("Готово") {
                        saveToCoreDataAndDismiss()
                    }
                    .buttonStyle(CustomButtonStyle(backgroundColor: .green, textColor: .white))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(.systemGray6).opacity(0.3), Color(.systemBackground)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .onAppear {
            editingName = tempCustomName
        }
    }
    
    
    // MARK: - Actions
    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupAndStartCamera()
            
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        setupAndStartCamera()
                    } else {
                        alertType = .permissionDenied
                    }
                }
            }
            
        case .denied, .restricted:
            alertType = .permissionDenied
            
        @unknown default:
            break
        }
    }
    
    private func setupAndStartCamera() {
        cameraManager.setupCamera()
        cameraManager.setupSession()
    }
    
    private func setupScanningArea(width: CGFloat, height: CGFloat) {
        let scanRect = calculateScanningRect(in: CGSize(width: width, height: height))
        cameraManager.setScanningRect(scanRect)
    }
    
    private func calculateScanningRect(in size: CGSize) -> CGRect {
        let scanSize: CGFloat = min(size.width * 0.8, size.height * 0.5)
        return CGRect(
            x: (size.width - scanSize) / 2,
            y: (size.height - scanSize) / 2,
            width: scanSize,
            height: scanSize
        )
    }
    
    private func updateScanningArea(newSize: CGSize) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            cameraManager.setupSession()
            setupScanningArea(width: newSize.width, height: newSize.height)
        }
    }
    
    private func handleCodeScanned(_ code: String?) {
        guard let code = code else { return }
        handleScannedCode(code)
    }
    
    private func handleErrorMessage(_ error: String?) {
        guard let error = error else { return }
        alertType = .apiError(error)
    }
    
    private func toggleFlashlight() {
        cameraManager.toggleFlashlight()
    }
    
    private func handleScannedCode(_ code: String) {
        showScanningLine = false
        frameColor = .green
        cameraManager.stopScanning()
        lastScannedCode = code
        
        let barcodeType = BarcodeType.from(code: code)
        currentBarcodeType = barcodeType
        
        switch barcodeType {
        case .product(let barcode):
            Task {
                do {
                    if let product = try await productService.fetchProductWithCache(barcode: barcode) {
                        await MainActor.run {
                            scannedProduct = product
                            tempCustomName = product.displayName
                            showScanningResults = true
                        }
                    } else {
                        await MainActor.run {
                            alertType = .productNotFound(barcode)
                        }
                    }
                } catch {
                    await MainActor.run {
                        alertType = .apiError(error.localizedDescription)
                    }
                }
            }
            
        case .qrCode(let qrCode):
            
            if let cachedProduct = productService.getCachedProduct(barcode: code) {
                tempCustomName = cachedProduct.productName?.isEmpty == false ? cachedProduct.productName! : "QR-код"
            } else {
                productService.saveQRCode(barcode: code, content: qrCode, customName: "QR-код")
                tempCustomName = "QR-код"
            }
            
            scannedQRCode = qrCode
            showScanningResults = true
        }
    }
    
    private func saveCustomName() {
        if !tempCustomName.isEmpty {
            productService.updateCustomName(barcode: lastScannedCode, customName: tempCustomName)
        }
        dismiss()
    }
    
    private func startEditingName() {
        editingName = tempCustomName
        isEditingName = true
    }
    
    private func saveEditingName() {
        tempCustomName = editingName
        isEditingName = false
    }
    
    private func saveToCoreDataAndDismiss() {
        if !tempCustomName.isEmpty {
            
            productService.updateCustomName(barcode: lastScannedCode, customName: tempCustomName)
        }
        dismiss()
    }
    
    private func resetScanning() {
        showScanningLine = true
        frameColor = .white
        scannedProduct = nil
        scannedQRCode = nil
        showNamePrompt = false
        showScanningResults = false
        currentBarcodeType = nil
        isEditingName = false
        editingName = ""
        tempCustomName = ""
        lastScannedCode = ""
        cameraManager.reset()
        cameraManager.startScanning()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.cameraManager.refreshPreview()
        }
        
        alertType = nil
    }
    
    private func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
    
    private func nutriscoreColor(_ grade: String) -> Color {
        switch grade.lowercased() {
        case "a": return .green
        case "b": return .green.opacity(0.8)
        case "c": return .yellow
        case "d": return .orange
        case "e": return .red
        default: return .primary
        }
    }
    
    private func createAlert(for alertType: AlertType) -> Alert {
        switch alertType {
        case .error(let message):
            return Alert(
                title: Text("Ошибка"),
                message: Text(message),
                dismissButton: .default(Text("OK"))
            )
        case .permissionDenied:
            return Alert(
                title: Text("Доступ к камере запрещен"),
                message: Text("Пожалуйста, разрешите доступ к камере в настройках приложения"),
                primaryButton: .default(Text("Настройки")) {
                    openSettings()
                },
                secondaryButton: .cancel(Text("Отмена"))
            )
        case .productNotFound(let barcode):
            return Alert(
                title: Text("Продукт не найден"),
                message: Text("Продукт с кодом \(barcode) не найден в базе данных"),
                dismissButton: .default(Text("OK")) {
                    resetScanning()
                }
            )
        case .apiError(let message):
            return Alert(
                title: Text("Ошибка API"),
                message: Text(message),
                dismissButton: .default(Text("OK")) {
                    resetScanning()
                }
            )
            
        }
    }
}


// MARK: - Preview
#Preview {
    BarcodeScannerView()
}
