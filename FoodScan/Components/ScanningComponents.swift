//
//  ScanningComponents.swift
//  FoodScan
//
//  Created by Nick on 22.10.2025.
//

import SwiftUI

// MARK: - ScanningArea
struct ScanningArea: View {
    let geometry: CGSize
    let frameColor: Color
    let showScanningLine: Bool
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color.black.opacity(0.5))
                .blendMode(.multiply)
            
            Rectangle()
                .frame(width: rect.width, height: rect.height)
                .blendMode(.destinationOut)
                .position(x: rect.midX, y: rect.midY)
            
            if showScanningLine {
                ScannerLine()
                    .frame(width: rect.width, height: 2)
                    .position(x: rect.midX, y: rect.midY)
            }
            
            ScannerCorner(color: frameColor, animationDuration: 0.0)
                .position(x: rect.minX, y: rect.minY)
            
            ScannerCorner(color: frameColor, animationDuration: 0.0)
                .rotationEffect(.degrees(90))
                .position(x: rect.maxX, y: rect.minY)
            
            ScannerCorner(color: frameColor, animationDuration: 0.0)
                .rotationEffect(.degrees(180))
                .position(x: rect.maxX, y: rect.maxY)
            
            ScannerCorner(color: frameColor, animationDuration: 0.0)
                .rotationEffect(.degrees(270))
                .position(x: rect.minX, y: rect.maxY)
        }
        .compositingGroup()
    }
    
    private var rect: CGRect {
        let width = min(geometry.width * 0.8, 300)
        let height = width
        let x = (geometry.width - width) / 2
        let y = (geometry.height - height) / 2
        return CGRect(x: x, y: y, width: width, height: height)
    }
}

// MARK: - ScannerCorner
struct ScannerCorner: View {
    let color: Color
    let animationDuration: Double
    
    init(color: Color = .white, animationDuration: Double = 0.0) {
        self.color = color
        self.animationDuration = animationDuration
    }
    
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 40, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 40))
        }
        .stroke(color, lineWidth: 5)
        .frame(width: 40, height: 40)
        .animation(
            animationDuration > 0 ?
            Animation.easeInOut(duration: animationDuration) : nil,
            value: color
        )
    }
}

// MARK: - ScannerLine
struct ScannerLine: View {
    @State private var isAnimating = false
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [.clear, .green, .green, .clear]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .offset(y: isAnimating ? 150 : -150)
            .animation(
                Animation.linear(duration: 2.0)
                    .repeatForever(autoreverses: true),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
}

// MARK: - InfoRow
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    var valueColor: Color = .primary
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(valueColor)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - CustomButtonStyle
struct CustomButtonStyle: ButtonStyle {
    let backgroundColor: Color
    let textColor: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
                    .shadow(color: backgroundColor.opacity(0.3), radius: 5, x: 0, y: 3)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
