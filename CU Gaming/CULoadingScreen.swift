import SwiftUI

// MARK: - Protocols for extensibility

protocol CUProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol CUBackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Enhanced loading structure

struct CULoadingOverlay<Background: View>: View, CUProgressDisplayable {
    let progress: Double
    let backgroundView: Background
    
    var progressPercentage: Int { Int(progress * 100) }
    
    init(progress: Double, @ViewBuilder background: () -> Background) {
        self.progress = progress
        self.backgroundView = background()
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                backgroundView
                content(in: geo)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
    
    private func content(in geometry: GeometryProxy) -> some View {
        let isLandscape = geometry.size.width > geometry.size.height
        
        return Group {
            if isLandscape {
                horizontalLayout(in: geometry)
            } else {
                verticalLayout(in: geometry)
            }
        }
    }
    
    private func verticalLayout(in geometry: GeometryProxy) -> some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Animated logo/icon
            CULoadingIcon()
                .frame(width: geometry.size.width * 0.3, height: geometry.size.width * 0.3)
            
            // Title
            Text("CU GAMING")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)
            
            // Subtitle
//            Text("Loading Game Experience")
//                .font(.system(size: 18, weight: .medium))
//                .foregroundColor(.white.opacity(0.8))
//                .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
            
            progressSection(width: geometry.size.width * 0.7)
            
            Spacer()
        }
    }
    
    private func horizontalLayout(in geometry: GeometryProxy) -> some View {
        HStack(spacing: 40) {
            Spacer()
            
            VStack(spacing: 20) {
                CULoadingIcon()
                    .frame(width: geometry.size.width * 0.2, height: geometry.size.width * 0.2)
                
                VStack(spacing: 8) {
                    Text("CU GAMING")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)
                    
//                    Text("Loading Game Experience")
//                        .font(.system(size: 14, weight: .medium))
//                        .foregroundColor(.white.opacity(0.8))
//                        .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                }
            }
            
            VStack(spacing: 20) {
                progressSection(width: geometry.size.width * 0.25)
            }
            
            Spacer()
        }
    }
    
    private func progressSection(width: CGFloat) -> some View {
        VStack(spacing: 16) {
            Text("Loading \(progressPercentage)%")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .shadow(radius: 1)
            
            CUProgressBar(value: progress)
                .frame(width: width, height: 12)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Background views

extension CULoadingOverlay where Background == CUBackground {
    init(progress: Double) {
        self.init(progress: progress) { CUBackground() }
    }
}

struct CUBackground: View, CUBackgroundProviding {
    func makeBackground() -> some View {
        ZStack {
            // Gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "#1a1a2e"),
                    Color(hex: "#16213e"),
                    Color(hex: "#0f3460")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated background elements
            CUBackgroundAnimation()
        }
    }
    
    var body: some View {
        makeBackground()
    }
}

// MARK: - Animated background elements

struct CUBackgroundAnimation: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Floating circles
            ForEach(0..<6, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: CGFloat.random(in: 50...150))
                    .offset(
                        x: CGFloat.random(in: -200...200),
                        y: CGFloat.random(in: -400...400) + animationOffset
                    )
                    .animation(
                        Animation.linear(duration: Double.random(in: 8...15))
                            .repeatForever(autoreverses: false),
                        value: animationOffset
                    )
            }
        }
        .onAppear {
            animationOffset = 800
        }
    }
}

// MARK: - Animated loading icon

struct CULoadingIcon: View {
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Outer ring
            Circle()
                .stroke(Color(hex: "#4ECDC4"), lineWidth: 4)
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(rotation))
                .animation(
                    Animation.linear(duration: 2)
                        .repeatForever(autoreverses: false),
                    value: rotation
                )
            
            // Inner ring
            Circle()
                .stroke(Color(hex: "#45B7D1"), lineWidth: 3)
                .frame(width: 60, height: 60)
                .rotationEffect(.degrees(-rotation * 0.7))
                .animation(
                    Animation.linear(duration: 1.5)
                        .repeatForever(autoreverses: false),
                    value: rotation
                )
            
            // Center dot
            Circle()
                .fill(Color(hex: "#96CEB4"))
                .frame(width: 20, height: 20)
                .scaleEffect(scale)
                .animation(
                    Animation.easeInOut(duration: 1)
                        .repeatForever(autoreverses: true),
                    value: scale
                )
        }
        .onAppear {
            rotation = 360
            scale = 1.2
        }
    }
}

// MARK: - Progress bar with animation

struct CUProgressBar: View {
    let value: Double
    
    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
        }
    }
    
    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
        }
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    
    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.white.opacity(0.15))
            .frame(height: height)
    }
    
    private func progressTrack(in geometry: GeometryProxy) -> some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#4ECDC4"),
                        Color(hex: "#45B7D1"),
                        Color(hex: "#96CEB4")
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: CGFloat(value) * geometry.size.width, height: geometry.size.height)
            .animation(.easeInOut(duration: 0.3), value: value)
    }
}

// MARK: - Preview

#Preview("Vertical") {
    CULoadingOverlay(progress: 0.65)
}

#Preview("Horizontal") {
    CULoadingOverlay(progress: 0.65)
        .previewInterfaceOrientation(.landscapeRight)
}

