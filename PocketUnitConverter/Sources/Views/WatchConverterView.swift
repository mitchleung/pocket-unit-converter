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
                    tickColor: silverTick,
                    screenWidth: w
                )
                .position(x: cx - horizontalShift, y: cy)
                .mask(
                    HStack(spacing: 0) {
                        Color.black.frame(width: w / 2)
                        Color.clear.frame(width: w / 2)
                    }
                )
                .allowsHitTesting(false)

                // TO Disc: shifted right, masked to right half, active value at 3 o'clock
                ClockWheelHalf(
                    radius: discRadius,
                    angleDegrees: viewModel.toClockAngleDegrees,
                    activeSymbol: viewModel.toUnit.symbol,
                    neighborSymbols: viewModel.toNeighborSymbols,
                    isFromDisc: false,
                    accentColor: brassGold,
                    tickColor: silverTick.opacity(0.85),
                    screenWidth: w
                )
                .position(x: cx + horizontalShift, y: cy)
                .mask(
                    HStack(spacing: 0) {
                        Color.clear.frame(width: w / 2)
                        Color.black.frame(width: w / 2)
                    }
                )
                .allowsHitTesting(false)

                // Gesture areas (limited to each half so they don't block the info button)
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        // Reserve top-left corner for the About button.
                        Color.clear
                            .frame(width: w / 2, height: 44)
                            .allowsHitTesting(false)

                        Color.clear
                            .frame(width: w / 2, height: max(0, h - 44))
                            .contentShape(Rectangle())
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
                    }
                    .frame(width: w / 2, height: h)

                    Color.clear
                        .frame(width: w / 2, height: h)
                        .contentShape(Rectangle())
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
                }

                // 12 o'clock: Output (converted result + TO symbol)
                VStack(spacing: 1) {
                    Text(viewModel.resultText)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("\(viewModel.toUnit.symbol.uppercased()) (OUTPUT)")
                        .font(.system(size: 8, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.brassGold)
                        .tracking(0.5)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(AppTheme.panel.opacity(0.92), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.brassGold.opacity(0.85), lineWidth: 1))
                .position(x: cx, y: h * 0.22)

                // 6 o'clock: Input (editable field + FROM symbol)
                VStack(spacing: 2) {
                    TextField("0", text: Binding(
                        get: { viewModel.inputText },
                        set: { viewModel.updateInput($0) }
                    ))
                    .textFieldStyle(.plain)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .frame(width: 72, height: 20)
                    .clipped()

                    Text("\(viewModel.fromUnit.symbol.uppercased()) (INPUT)")
                        .font(.system(size: 8, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.cyanAccent)
                        .tracking(0.5)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(AppTheme.panel.opacity(0.92), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.cyanAccent.opacity(0.85), lineWidth: 1))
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

                        VStack(spacing: 2) {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(AppTheme.brassGold)
                            Image(systemName: "arrow.left")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(AppTheme.silverTick)
                        }
                    }
                }
                .buttonStyle(.plain)
                .position(x: cx, y: cy)

                // Small info button (top-left)
                VStack {
                    HStack {
                        Button {
                            showAbout = true
                        } label: {
                            Image(systemName: "info")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(Color.black.opacity(0.28)))
                        }
                        .buttonStyle(.plain)
                        .contentShape(Rectangle())
                        .accessibilityLabel("About")
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.top, 10)
                .padding(.leading, 10)
                .allowsHitTesting(true)
                .zIndex(10)
            }
            .ignoresSafeArea()
        }
        .ignoresSafeArea()
    }
}

private struct ClockWheelHalf: View {
    let radius: CGFloat
    let angleDegrees: Double
    let activeSymbol: String
    let neighborSymbols: [(offset: Int, symbol: String)]
    let isFromDisc: Bool
    let accentColor: Color
    let tickColor: Color
    let screenWidth: CGFloat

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
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minWidth: 40)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(AppTheme.panel.opacity(0.95), in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(accentColor, lineWidth: 1.8)
                )
                .offset(x: isFromDisc ? (radius - (screenWidth * 0.36 - 36)) : -(radius - (screenWidth * 0.36 - 36)))

            // Faint neighbor hints around the active edge (optional visual context)
            ForEach(neighborSymbols, id: \.offset) { item in
                let distance = abs(item.offset)
                let angle = Double(item.offset) * 9.0
                let radians = angle * .pi / 180
                let labelRadius = radius - (screenWidth * 0.36 - 56)
                let x = (isFromDisc ? 1.0 : -1.0) * labelRadius * cos(radians)
                let y = labelRadius * sin(radians)
                let opacity = max(0.18, 0.62 - (Double(distance - 1) * 0.16))
                let size: CGFloat = distance == 1 ? 11 : (distance == 2 ? 9.5 : 8)
                Text(item.symbol)
                    .font(.system(size: size, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.silverTick.opacity(opacity))
                    .rotationEffect(.degrees(isFromDisc ? angle : -angle))
                    .offset(x: x, y: y)
            }
        }
        .frame(width: diameter, height: diameter)
    }

    private var navyDeep: Color { AppTheme.panel }
}
