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

    // Logo-aligned palette (shared)
    private var navyDeep: Color { AppTheme.navyDeep }
    private var navyMid: Color { AppTheme.navyMid }
    private var royalBlue: Color { AppTheme.royalBlue }
    private var silverTick: Color { AppTheme.silverTick }
    private var brassGold: Color { AppTheme.brassGold }
    private var cyanAccent: Color { AppTheme.cyanAccent }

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
                VStack(spacing: 2) {
                    Text(viewModel.resultText)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("\(viewModel.toUnit.symbol.uppercased()) (OUTPUT)")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.brassGold)
                        .tracking(0.6)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(AppTheme.panel.opacity(0.92), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.brassGold.opacity(0.85), lineWidth: 1.2))
                .position(x: cx, y: h * 0.15)

                // 6 o'clock: Input (editable field + FROM symbol)
                VStack(spacing: 2) {
                    TextField("0", text: Binding(
                        get: { viewModel.inputText },
                        set: { viewModel.updateInput($0) }
                    ))
                    .font(.system(.body, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .frame(width: 78)

                    Text("\(viewModel.fromUnit.symbol.uppercased()) (INPUT)")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.cyanAccent)
                        .tracking(0.6)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(AppTheme.panel.opacity(0.92), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.cyanAccent.opacity(0.85), lineWidth: 1.2))
                .position(x: cx, y: h * 0.85)

                // Center divider
                Path { path in
                    path.move(to: CGPoint(x: cx, y: 0))
                    path.addLine(to: CGPoint(x: cx, y: h))
                }
                .stroke(AppTheme.silverTick.opacity(0.22), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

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
                            .fill(AppTheme.panel)
                            .frame(width: 46, height: 46)
                            .overlay(
                                Circle().stroke(AppTheme.brassGold, lineWidth: 2)
                            )
                            .overlay(
                                Circle().stroke(Color.white.opacity(0.18), lineWidth: 0.8)
                                    .padding(4)
                            )

                        VStack(spacing: 1) {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(AppTheme.brassGold)
                            Image(systemName: "arrow.left")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(AppTheme.silverTick)
                        }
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
                .overlay(
                    Circle()
                        .stroke(
                            isFromDisc ? AppTheme.silverTick.opacity(0.40) : AppTheme.brassGold.opacity(0.45),
                            lineWidth: 1.5
                        )
                )
                .frame(width: diameter, height: diameter)

            Circle()
                .stroke(
                    isFromDisc ? AppTheme.silverTick.opacity(0.30) : AppTheme.brassGold.opacity(0.30),
                    style: StrokeStyle(lineWidth: 1, dash: [3, 7])
                )
                .frame(width: (radius - 34) * 2, height: (radius - 34) * 2)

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
                        with: .color(tickColor.opacity(isHour ? 0.9 : 0.5)),
                        lineWidth: isHour ? 2.2 : 1.0
                    )
                }
            }
            .frame(width: diameter, height: diameter)
            .rotationEffect(.degrees(angleDegrees))

            // Active selection marker (fixed at 9 o'clock for FROM / 3 o'clock for TO)
            Text(activeSymbol)
                .font(.system(.callout, design: .rounded).weight(.bold))
                .foregroundStyle(isFromDisc ? .white : AppTheme.brassLight)
                .frame(minWidth: 40)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(AppTheme.panel.opacity(0.95), in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(accentColor, lineWidth: 1.8)
                )
                .offset(x: isFromDisc ? (radius - 28) : -(radius - 28))

            // Faint neighbor hints around the active edge (optional visual context)
            ForEach(Array(Array(neighborSymbols.dropFirst(1).prefix(2)).enumerated()), id: \.offset) { idx, sym in
                let yOffset: CGFloat = [-30, 30][min(idx, 1)]
                Text(sym)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.silverTick.opacity(0.6))
                    .offset(
                        x: isFromDisc ? (radius - 62) : -(radius - 62),
                        y: yOffset
                    )
            }
        }
        .frame(width: diameter, height: diameter)
    }

    private var navyDeep: Color { AppTheme.panel }
}
