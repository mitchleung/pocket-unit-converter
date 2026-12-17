import SwiftUI
#if os(watchOS)
import WatchKit
#endif

struct WatchConverterView: View {
    @ObservedObject var viewModel: ConversionViewModel
    @Binding var showAbout: Bool

    @State private var fromDragAccumulated: CGFloat = 0
    @State private var toDragAccumulated: CGFloat = 0
    private let stepThreshold: CGFloat = 22

    // Logo-aligned palette
    private let navyDeep = Color(red: 0.04, green: 0.13, blue: 0.30)
    private let navyMid = Color(red: 0.07, green: 0.23, blue: 0.51)
    private let royalBlue = Color(red: 0.12, green: 0.35, blue: 0.88)
    private let silverTick = Color(red: 0.80, green: 0.84, blue: 0.88)
    private let brassGold = Color(red: 0.90, green: 0.70, blue: 0.31)
    private let cyanAccent = Color(red: 0.49, green: 0.98, blue: 1.00)

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cx = w / 2
            let cy = h / 2

            // Oversized clock discs larger than the watch screen
            let discRadius = max(w, h) * 0.78
            // Shift left/right so each disc's active rim sits near 9 o'clock / 3 o'clock
            let horizontalShift = discRadius + (w * 0.14)

            ZStack {
                // Pocket Unit Converter background gradient
                LinearGradient(
                    colors: [navyDeep, navyMid, royalBlue],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // FROM Disc: shifted left, masked to left half, active value at 9 o'clock
                ClockWheelHalf(
                    radius: discRadius,
                    angleDegrees: viewModel.fromClockAngleDegrees,
                    activeSymbol: viewModel.fromUnit.symbol,
                    neighborSymbols: viewModel.fromNeighborSymbols,
                    isFromDisc: true,
                    accentColor: cyanAccent,
                    tickColor: silverTick
                )
                .position(x: cx - horizontalShift, y: cy)
                .mask(
                    HStack(spacing: 0) {
                        Color.black.frame(width: w / 2)
                        Color.clear.frame(width: w / 2)
                    }
                )
                .gesture(
                    DragGesture(minimumDistance: 4)
                        .onChanged { value in
                            let delta = value.translation.height - fromDragAccumulated
                            if abs(delta) >= stepThreshold {
                                let steps = Int(delta / stepThreshold)
                                viewModel.stepFromUnit(by: -steps)
                                fromDragAccumulated += CGFloat(steps) * stepThreshold
                                #if os(watchOS)
                                WKInterfaceDevice.current().play(.click)
                                #endif
                            }
                        }
                        .onEnded { _ in
                            fromDragAccumulated = 0
                        }
                )

                // TO Disc: shifted right, masked to right half, active value at 3 o'clock
                ClockWheelHalf(
                    radius: discRadius,
                    angleDegrees: viewModel.toClockAngleDegrees,
                    activeSymbol: viewModel.toUnit.symbol,
                    neighborSymbols: viewModel.toNeighborSymbols,
                    isFromDisc: false,
                    accentColor: brassGold,
                    tickColor: silverTick.opacity(0.85)
                )
                .position(x: cx + horizontalShift, y: cy)
                .mask(
                    HStack(spacing: 0) {
                        Color.clear.frame(width: w / 2)
                        Color.black.frame(width: w / 2)
                    }
                )
                .gesture(
                    DragGesture(minimumDistance: 4)
                        .onChanged { value in
                            let delta = value.translation.height - toDragAccumulated
                            if abs(delta) >= stepThreshold {
                                let steps = Int(delta / stepThreshold)
                                viewModel.stepToUnit(by: -steps)
                                toDragAccumulated += CGFloat(steps) * stepThreshold
                                #if os(watchOS)
                                WKInterfaceDevice.current().play(.click)
                                #endif
                            }
                        }
                        .onEnded { _ in
                            toDragAccumulated = 0
                        }
                )

                // 12 o'clock: Output (converted result + TO symbol)
                VStack(spacing: 1) {
                    Text(viewModel.resultText)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("\(viewModel.toUnit.symbol) (OUT)")
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .foregroundStyle(brassGold)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(navyDeep.opacity(0.9), in: Capsule())
                .overlay(Capsule().stroke(brassGold.opacity(0.65), lineWidth: 1))
                .position(x: cx, y: h * 0.15)

                // 6 o'clock: Input (editable field + FROM symbol)
                VStack(spacing: 1) {
                    TextField("0", text: Binding(
                        get: { viewModel.inputText },
                        set: { viewModel.updateInput($0) }
                    ))
                    .font(.system(.body, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .frame(width: 78)

                    Text("\(viewModel.fromUnit.symbol) (IN)")
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .foregroundStyle(cyanAccent)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(navyDeep.opacity(0.9), in: Capsule())
                .overlay(Capsule().stroke(cyanAccent.opacity(0.5), lineWidth: 1))
                .position(x: cx, y: h * 0.85)

                // Center Swap Button (vertically aligned with both disc centers)
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        viewModel.swapUnits()
                    }
                    #if os(watchOS)
                    WKInterfaceDevice.current().play(.directionUp)
                    #endif
                } label: {
                    ZStack {
                        Circle()
                            .fill(navyDeep)
                            .frame(width: 42, height: 42)
                            .overlay(
                                Circle().stroke(brassGold, lineWidth: 2)
                            )

                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(brassGold)
                    }
                }
                .buttonStyle(.plain)
                .position(x: cx, y: cy)

                // Small info button (top-right)
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            showAbout = true
                        } label: {
                            Image(systemName: "info")
                                .font(.system(size: 10, weight: .semibold))
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(Color.black.opacity(0.25)))
                                .foregroundStyle(.white.opacity(0.9))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("About")
                    }
                    Spacer()
                }
                .padding(.top, 2)
                .padding(.trailing, 2)
            }
        }
    }
}

private struct ClockWheelHalf: View {
    let radius: CGFloat
    let angleDegrees: Double
    let activeSymbol: String
    let neighborSymbols: [String]
    let isFromDisc: Bool
    let accentColor: Color
    let tickColor: Color

    var body: some View {
        let diameter = radius * 2
        ZStack {
            // Disc body
            Circle()
                .fill(Color.black.opacity(0.18))
                .frame(width: diameter, height: diameter)

            // Analog-clock ticks (rotated with the wheel)
            Canvas { context, size in
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                let r = min(size.width, size.height) / 2 - 6
                let totalTicks = 60

                for i in 0..<totalTicks {
                    let isHour = i % 5 == 0
                    let deg = Double(i) * (360.0 / Double(totalTicks)) - 90.0
                    let rad = deg * .pi / 180.0
                    let len: CGFloat = isHour ? 13 : 6

                    let p1 = CGPoint(x: c.x + (r - len) * cos(rad), y: c.y + (r - len) * sin(rad))
                    let p2 = CGPoint(x: c.x + r * cos(rad), y: c.y + r * sin(rad))

                    var p = Path()
                    p.move(to: p1)
                    p.addLine(to: p2)

                    context.stroke(
                        p,
                        with: .color(tickColor.opacity(isHour ? 0.9 : 0.35)),
                        lineWidth: isHour ? 2.2 : 1.0
                    )
                }
            }
            .frame(width: diameter, height: diameter)
            .rotationEffect(.degrees(angleDegrees))

            // Active selection marker (fixed at 9 o'clock for FROM / 3 o'clock for TO)
            Text(activeSymbol)
                .font(.system(.callout, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(navyDeep.opacity(0.95), in: RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(accentColor, lineWidth: 1.5)
                )
                .offset(x: isFromDisc ? (radius - 28) : -(radius - 28))

            // Faint neighbor hints around the active edge (optional visual context)
            ForEach(Array(neighborSymbols.enumerated()), id: \.offset) { idx, sym in
                let yOffset: CGFloat = [ -18, -9, 9, 18 ][min(idx, 3)]
                Text(sym)
                    .font(.system(size: 8, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.22))
                    .offset(
                        x: isFromDisc ? (radius - 52) : -(radius - 52),
                        y: yOffset
                    )
            }
        }
        .frame(width: diameter, height: diameter)
    }

    private let navyDeep = Color(red: 0.05, green: 0.14, blue: 0.32)
}
