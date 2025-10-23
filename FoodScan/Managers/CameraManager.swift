//
//  CameraManager.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import AVFoundation
import UIKit
import Combine

class CameraManager: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published var scannedCode: String?
    @Published var errorMessage: String?
    @Published var isFlashlightOn: Bool = false
    
    private let session = AVCaptureSession()
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    private var captureDevice: AVCaptureDevice?
    private var videoDataOutput: AVCaptureVideoDataOutput?
    private var metadataOutput: AVCaptureMetadataOutput?
    private var scanningRect: CGRect = CGRect(x: 0.1, y: 0.1, width: 0.8, height: 0.8)
    private var pendingScanningRect: CGRect?
    
    var previewLayer: AVCaptureVideoPreviewLayer {
        if videoPreviewLayer == nil {
            videoPreviewLayer = AVCaptureVideoPreviewLayer(session: session)
            videoPreviewLayer?.videoGravity = .resizeAspectFill
        }
        return videoPreviewLayer!
    }
    override init() {
        super.init()
        setupSessionObserver()
    }
    private func setupSessionObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(sessionDidStartRunning),
            name: .AVCaptureSessionDidStartRunning,
            object: session
        )
    }
    
    @objc private func sessionDidStartRunning() {
        if let pendingRect = pendingScanningRect {
            setScanningRectImmediately(pendingRect)
            pendingScanningRect = nil
        }
    }
    
    func setupCamera() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.configureCamera()
                    } else {
                        self?.errorMessage = "Доступ к камере запрещен"
                    }
                }
            }
        case .denied, .restricted:
            errorMessage = "Доступ к камере запрещен. Разрешите доступ в настройках."
        @unknown default:
            errorMessage = "Неизвестная ошибка доступа к камере"
        }
    }
    
    private func configureCamera() {
        guard let captureDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            errorMessage = "Не удалось получить доступ к камере"
            return
        }
        
        self.captureDevice = captureDevice
        
        do {
            let input = try AVCaptureDeviceInput(device: captureDevice)
            
            let videoOutput = AVCaptureVideoDataOutput()
            videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
            videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            
            let metadataOutput = AVCaptureMetadataOutput()
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            session.beginConfiguration()
            session.sessionPreset = .high
            
            if session.canAddInput(input) {
                session.addInput(input)
            } else {
                errorMessage = "Не удалось добавить входной поток"
                session.commitConfiguration()
                return
            }
            
            if session.canAddOutput(videoOutput) {
                session.addOutput(videoOutput)
                self.videoDataOutput = videoOutput
            } else {
                errorMessage = "Не удалось добавить видео выходной поток"
                session.commitConfiguration()
                return
            }
            
            if session.canAddOutput(metadataOutput) {
                session.addOutput(metadataOutput)
                self.metadataOutput = metadataOutput
                
                metadataOutput.metadataObjectTypes = [
                    .qr,
                    .ean8,
                    .ean13,
                    .code39,
                    .code93,
                    .code128,
                    .upce,
                    .pdf417,
                    .aztec,
                    .dataMatrix
                ]
            } else {
                errorMessage = "Не удалось добавить метаданные выходной поток"
                session.commitConfiguration()
                return
            }
            
            session.commitConfiguration()
            
            setupFocusAndExposure()
            
        } catch {
            errorMessage = "Ошибка при настройке камеры: \(error.localizedDescription)"
        }
    }
    
    private func setupFocusAndExposure() {
        guard let device = captureDevice else { return }
        
        do {
            try device.lockForConfiguration()
            
            if device.isFocusModeSupported(.continuousAutoFocus) {
                device.focusMode = .continuousAutoFocus
            }
            
            if device.isExposureModeSupported(.continuousAutoExposure) {
                device.exposureMode = .continuousAutoExposure
            }
            
            device.unlockForConfiguration()
        } catch {
        }
    }
    
    func startScanning() {
        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            guard let self = self else { return }
            if !self.session.isRunning {
                self.session.startRunning()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.objectWillChange.send()
                }
            } else {
                DispatchQueue.main.async {
                    self.objectWillChange.send()
                }
            }
        }
    }
    
    func setupSession() {
        if !session.isRunning {
            DispatchQueue.global(qos: .userInteractive).async { [weak self] in
                self?.session.startRunning()
            }
        }
    }
    
    func updateOrientation() {
        guard let connection = session.connections.last, connection.isVideoOrientationSupported else { return }
        
        let orientation: AVCaptureVideoOrientation
        switch UIDevice.current.orientation {
        case .portrait:
            orientation = .portrait
        case .landscapeLeft:
            orientation = .landscapeRight
        case .landscapeRight:
            orientation = .landscapeLeft
        case .portraitUpsideDown:
            orientation = .portraitUpsideDown
        default:
            orientation = .portrait
        }
        
        connection.videoOrientation = orientation
    }
    
    func setScanningRect(_ rect: CGRect) {
        self.scanningRect = rect

        if !session.isRunning {
            pendingScanningRect = rect
            return
        }

        if let metadataOutput = self.metadataOutput, !previewLayer.bounds.isEmpty {
            setScanningRectImmediately(rect)
        } else {
            waitForPreviewLayerAndSetRect(rect)
        }
    }

    private func waitForPreviewLayerAndSetRect(_ rect: CGRect) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self = self else { return }

            if !self.previewLayer.bounds.isEmpty, self.metadataOutput != nil {
                self.setScanningRectImmediately(rect)
            } else {
                self.waitForPreviewLayerAndSetRect(rect)
            }
        }
    }
    
    private func setScanningRectImmediately(_ rect: CGRect) {
        guard let metadataOutput = self.metadataOutput else { 
            return 
        }
        
        guard !previewLayer.bounds.isEmpty else {
            return
        }
        
        let metadataRect = previewLayer.metadataOutputRectConverted(fromLayerRect: rect)
        
        metadataOutput.rectOfInterest = metadataRect
    }
    
    func getCurrentScanningRect() -> CGRect {
        guard let metadataOutput = self.metadataOutput else {
            return CGRect(x: 0, y: 0, width: 1, height: 1)
        }
        return metadataOutput.rectOfInterest
    }
    
    func stopScanning() {
        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            guard let self = self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }
    
    func toggleFlashlight() {
        guard let device = captureDevice else { return }
        
        if device.hasTorch {
            do {
                try device.lockForConfiguration()
                
                if isFlashlightOn {
                    device.torchMode = .off
                    isFlashlightOn = false
                } else {
                    try device.setTorchModeOn(level: 1.0)
                    isFlashlightOn = true
                }
                
                device.unlockForConfiguration()
            } catch {
                errorMessage = "Не удалось переключить фонарик: \(error.localizedDescription)"
            }
        }
    }
    
    func resetScannedCode() {
        scannedCode = nil
    }
    
    func reset() {
        scannedCode = nil
        errorMessage = nil
    }
    
    func refreshPreview() {
        DispatchQueue.main.async { [weak self] in
            self?.objectWillChange.send()
        }
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate
extension CameraManager: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard let metadataObject = metadataObjects.first,
              let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject,
              let stringValue = readableObject.stringValue else {
            return
        }
        
        if scannedCode != stringValue {
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            scannedCode = stringValue
        }
    }
}

