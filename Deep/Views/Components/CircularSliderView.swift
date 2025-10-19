import SwiftUI

struct CircularSliderView: View {
    @Binding var value: Double
    let inRange: ClosedRange<Double>
    let step: Double
    let sliderColor: Color
    let emoji: String
    let showSlider: Bool
    let isTimerMode: Bool
    let isRunning: Bool
    let sessionName: String
    let timeString: String
    @AppStorage("hapticFeedbackEnabled") private var hapticFeedbackEnabled: Bool = true

    private let impactFeedback = UIImpactFeedbackGenerator(style: .medium)

    private var progressFraction: Double {
        (value - inRange.lowerBound) / (inRange.upperBound - inRange.lowerBound)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base glow effect
                Circle()
                    .stroke(sliderColor.opacity(0.15), lineWidth: 20)
                    .shadow(color: sliderColor.opacity(0.2), radius: 10, x: 0, y: 0)

                // Progress circle
                Circle()
                    .stroke(sliderColor.opacity(0.15), lineWidth: 20)

                // Progress arc with glow
                Circle()
                    .trim(from: 0, to: CGFloat(progressFraction))
                    .stroke(sliderColor.gradient, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: sliderColor.opacity(0.5), radius: 8, x: 0, y: 0)

                // Extra glow layer for running session
                if isRunning {
                    Circle()
                        .trim(from: 0, to: CGFloat(progressFraction))
                        .stroke(sliderColor.opacity(0.3), lineWidth: 20)
                        .rotationEffect(.degrees(-90))
                        .blur(radius: 20)
                }

                // Slider knob - only show in timer mode when not running
                if isTimerMode && !isRunning {
                    sliderKnob(in: geometry)
                }

                // Center content
                VStack(spacing: 16) {
                    Text(timeString)
                        .font(.system(size: 60, weight: .bold, design: .rounded))
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.5, dampingFraction: 0.8, blendDuration: 0.8), value: timeString)
                    
                    if isRunning {
                        HStack(spacing: 8) {
                            Text(emoji)
                                .font(.system(size: 24))
                            Text(sessionName)
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.primary.opacity(0.8))
                        }
                    }
                }
            }
            .scaleEffect(isRunning ? 1.1 : 1.0)
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isRunning)
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { dragValue in
                        if isTimerMode && !isRunning {
                            updateProgress(dragValue: dragValue, in: geometry.size)
                        }
                    }
            )
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func sliderKnob(in geometry: GeometryProxy) -> some View {
        let radius = geometry.size.width / 2
        let angle = 2 * .pi * progressFraction - .pi / 2
        let xOffset = radius * cos(angle)
        let yOffset = radius * sin(angle)

        return Circle()
            .fill(sliderColor.gradient)
            .frame(width: 30, height: 30)
            .shadow(radius: 4)
            .offset(x: xOffset, y: yOffset)
    }

    private func updateProgress(dragValue: DragGesture.Value, in size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let vector = CGVector(dx: dragValue.location.x - center.x, dy: dragValue.location.y - center.y)
        let angle = atan2(vector.dy, vector.dx)

        var newProgress = (angle + .pi / 2) / (2 * .pi)
        if newProgress < 0 {
            newProgress += 1
        }

        let steppedProgress = round((newProgress * (inRange.upperBound - inRange.lowerBound)) / step) * step + inRange.lowerBound
        let oldValue = value
        value = min(max(steppedProgress, inRange.lowerBound), inRange.upperBound)

        if oldValue != value && hapticFeedbackEnabled {
            impactFeedback.impactOccurred()
        }
    }
} 
