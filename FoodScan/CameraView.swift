//
//  CameraView.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import SwiftUI
import AVFoundation

struct CameraView: UIViewRepresentable {
    // MARK: - Properties
    @ObservedObject var cameraManager: CameraManager
    
    // MARK: - UIViewRepresentable
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black
        
        let previewLayer = cameraManager.previewLayer
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            if let previewLayer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
                previewLayer.frame = uiView.bounds
            }
        }
    }
}

