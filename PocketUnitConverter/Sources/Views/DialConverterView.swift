import SwiftUI

struct DialConverterView: View {
    @ObservedObject var viewModel: ConversionViewModel
    @Binding var showAbout: Bool
    @FocusState private var inputFocused: Bool

    @State private var fromDragAccumulated: CGFloat = 0
    @State private var toDragAccumulated: CGFloat = 0
    @State private var keyboardHeight: CGFloat = 0
    private let stepThreshold: CGFloat = 22

    private func keyboardLift(inputY: CGFloat, viewHeight: CGFloat) -> CGFloat {
        guard inputFocused, keyboardHeight > 0 else { return 0 }
        let inputBottomApprox = inputY + 44
        let keyboardTop = viewHeight - keyboardHeight
        return max(0, inputBottomApprox - keyboardTop + 12)
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cx = w / 2
            let cy = h / 2
            let isCompactHeight = h < 420

            // Oversized clock discs larger than the screen
            let discRadius = max(w, h) * (isCompactHeight ? 0.72 : 0.62)
            // Shift left/right so each disc's active rim sits near the center divider
            let horizontalShift = discRadius + (w * 0.10)

            ZStack {
                AppTheme.background
                    .ignoresSafeArea()

                // FROM Disc: shifted left, masked to left half
                DialDiscHalf(
                    radius: discRadius,
                    angleDegrees: viewModel.fromClockAngleDegrees,
                    activeSymbol: viewModel.fromUnit.symbol,
                    neighborSymbols: viewModel.fromNeighborSymbols,
                    isFromDisc: true,
                    accentColor: AppTheme.cyanAccent,
                    tickColor: AppTheme.silverTick
                )
                .position(x: cx - horizontalShift, y: cy)
                .mask(
                    HStack(spacing: 0) {
                        Color.black.frame(width: w / 2)
                        Color.clear.frame(width: w / 2)
                    }
                )
                .allowsHitTesting(false)

                // TO Disc: shifted right, masked to right half
                DialDiscHalf(
                    radius: discRadius,
                    angleDegrees: viewModel.toClockAngleDegrees,
                    activeSymbol: viewModel.toUnit.symbol,
                    neighborSymbols: viewModel.toNeighborSymbols,
                    isFromDisc: false,
                    accentColor: AppTheme.brassGold,
                    tickColor: AppTheme.silverTick.opacity(0.85)
                )
                .position(x: cx + horizontalShift, y: cy)
                .mask(
                    HStack(spacing: 0) {
                        Color.clear.frame(width: w / 2)
                        Color.black.frame(width: w / 2)
                    }
                )
                .allowsHitTesting(false)

                // Gesture areas (limited to each half)
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        // Reserve top-left corner for the About button.
                        Color.clear
                            .frame(width: w / 2, height: 112)
                            .allowsHitTesting(false)

                        Color.clear
                            .frame(width: w / 2, height: max(0, h - 112))
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 4)
                                    .onChanged { value in
                                        let delta = value.translation.height - fromDragAccumulated
                                        if abs(delta) >= stepThreshold {
                                            let steps = Int(delta / stepThreshold)
                                            viewModel.stepFromUnit(by: -steps)
                                            fromDragAccumulated += CGFloat(steps) * stepThreshold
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
                                    }
                                }
                                .onEnded { _ in
                                    toDragAccumulated = 0
                                }
                        )
                }

                // Center divider
                Path { path in
                    path.move(to: CGPoint(x: cx, y: 0))
                    path.addLine(to: CGPoint(x: cx, y: h))
                }
                .stroke(AppTheme.silverTick.opacity(0.20), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

                // Output (top)
                VStack(spacing: 4) {
                    Text(viewModel.resultText)
                        .font(.system(size: isCompactHeight ? 24 : 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .contentTransition(.numericText())
                    Text("\(viewModel.toUnit.symbol.uppercased())  (\(viewModel.toUnit.name))")
                        .font(.system(size: isCompactHeight ? 11 : 13, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.brassGold)
                        .tracking(0.6)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, isCompactHeight ? 16 : 24)
                .padding(.vertical, isCompactHeight ? 10 : 14)
                .background(AppTheme.panel.opacity(0.92), in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.brassGold.opacity(0.75), lineWidth: 1.2))
                .frame(maxWidth: max(0, min(w - 48, 520)))
                .position(x: cx, y: h * (isCompactHeight ? 0.16 : 0.18))

                // Input (bottom)
                VStack(spacing: 2) {
                    TextField("0", text: Binding(
                        get: { viewModel.inputText },
                        set: { viewModel.updateInput($0) }
                    ))
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                    .textFieldStyle(.plain)
                    .font(.system(size: isCompactHeight ? 26 : 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .focused($inputFocused)
                    .submitLabel(.done)
                    .frame(height: isCompactHeight ? 30 : 38)

                    Text("\(viewModel.fromUnit.symbol.uppercased())  (\(viewModel.fromUnit.name))")
                        .font(.system(size: isCompactHeight ? 10 : 11, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.cyanAccent)
                        .tracking(0.6)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, isCompactHeight ? 12 : 18)
                .padding(.vertical, isCompactHeight ? 3 : 4)
                .background(AppTheme.panel.opacity(0.92), in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.cyanAccent.opacity(0.65), lineWidth: 1.2))
                .frame(maxWidth: max(0, min(w - 48, 420)))
                .position(x: cx, y: h * (isCompactHeight ? 0.84 : 0.82))

                // Center swap button
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        viewModel.swapUnits()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(AppTheme.panel)
                            .frame(width: isCompactHeight ? 46 : 56, height: isCompactHeight ? 46 : 56)
                            .overlay(Circle().stroke(AppTheme.brassGold, lineWidth: 2))
                            .overlay(Circle().stroke(Color.white.opacity(0.18), lineWidth: 0.8).padding(5))

                        VStack(spacing: 3) {
                            Image(systemName: "arrow.right")
                                .font(.system(size: isCompactHeight ? 13 : 16, weight: .bold))
                                .foregroundStyle(AppTheme.brassGold)
                            Image(systemName: "arrow.left")
                                .font(.system(size: isCompactHeight ? 13 : 16, weight: .bold))
                                .foregroundStyle(AppTheme.silverTick)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Swap units")
                .help("Swap units")
                .position(x: cx, y: cy)

                // About button
                VStack {
                    HStack {
                        Button {
                            showAbout = true
                        } label: {
                            Image(systemName: "info")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(AppTheme.brassGold)
                                .frame(width: 34, height: 34)
                                .background(AppTheme.panel.opacity(0.75), in: Circle())
                                .overlay(Circle().stroke(AppTheme.brassGold.opacity(0.45), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("About")
                        .help("About")
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.top, 72)
                .padding(.leading, 16)
                .zIndex(10)
            }
            .ignoresSafeArea()
            .offset(y: -keyboardLift(inputY: h * (isCompactHeight ? 0.84 : 0.82), viewHeight: h))
            .animation(.easeInOut(duration: 0.2), value: keyboardLift(inputY: h * (isCompactHeight ? 0.84 : 0.82), viewHeight: h))
            #if os(iOS)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        inputFocused = false
                    }
                    .tint(AppTheme.brassGold)
                }
            }
            .task {
                for await note in NotificationCenter.default.notifications(named: UIResponder.keyboardWillChangeFrameNotification) {
                    guard let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { continue }
                    let screen = UIScreen.main.bounds
                    let isDocked = frame.maxY >= screen.maxY - 1 && frame.width >= screen.width - 1
                    keyboardHeight = isDocked ? max(0, screen.height - frame.minY) : 0
                }
            }
            .task {
                for await _ in NotificationCenter.default.notifications(named: UIResponder.keyboardWillHideNotification) {
                    keyboardHeight = 0
                }
            }
            #endif
        }
    }
}

private struct DialDiscHalf: View {
    let radius: CGFloat
    let angleDegrees: Double
    let activeSymbol: String
    let neighborSymbols: [(offset: Int, symbol: String)]
    let isFromDisc: Bool
    let accentColor: Color
    let tickColor: Color

    var body: some View {
        let diameter = radius * 2
        ZStack {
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
                    style: StrokeStyle(lineWidth: 1, dash: [4, 8])
                )
                .frame(width: max(0, (radius - 34) * 2), height: max(0, (radius - 34) * 2))

            Canvas { context, size in
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                let r = min(size.width, size.height) / 2 - 8
                let totalTicks = 72

                for i in 0..<totalTicks {
                    let isMajor = i % 6 == 0
                    let deg = Double(i) * (360.0 / Double(totalTicks)) - 90.0
                    let rad = deg * .pi / 180.0
                    let len: CGFloat = isMajor ? 16 : 7

                    let p1 = CGPoint(x: c.x + (r - len) * cos(rad), y: c.y + (r - len) * sin(rad))
                    let p2 = CGPoint(x: c.x + r * cos(rad), y: c.y + r * sin(rad))

                    var p = Path()
                    p.move(to: p1)
                    p.addLine(to: p2)

                    context.stroke(
                        p,
                        with: .color(tickColor.opacity(isMajor ? 0.9 : 0.45)),
                        lineWidth: isMajor ? 2.2 : 1.0
                    )
                }
            }
            .frame(width: diameter, height: diameter)
            .rotationEffect(.degrees(angleDegrees))

            Text(activeSymbol)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(isFromDisc ? .white : AppTheme.brassLight)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minWidth: 52)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(AppTheme.panel.opacity(0.95), in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(accentColor, lineWidth: 2)
                )
                .offset(x: isFromDisc ? (radius - 96) : -(radius - 96))

            ForEach(neighborSymbols, id: \.offset) { item in
                let distance = abs(item.offset)
                let angle = Double(item.offset) * 10.0
                let radians = angle * .pi / 180
                let labelRadius = radius - 126
                let x = (isFromDisc ? 1.0 : -1.0) * labelRadius * cos(radians)
                let y = labelRadius * sin(radians)
                let opacity = max(0.20, 0.72 - (Double(distance - 1) * 0.18))
                let size: CGFloat = distance == 1 ? 15 : (distance == 2 ? 13 : 11)
                Text(item.symbol)
                    .font(.system(size: size, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.silverTick.opacity(opacity))
                    .rotationEffect(.degrees(isFromDisc ? angle : -angle))
                    .offset(x: x, y: y)
            }
        }
        .frame(width: diameter, height: diameter)
    }
}
