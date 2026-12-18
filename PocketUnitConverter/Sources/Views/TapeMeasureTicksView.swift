import SwiftUI

struct TapeMeasureTicksView: View {
    let majorStepPoints: CGFloat
    let minorDivisions: Int

    init(majorStepPoints: CGFloat = 40, minorDivisions: Int = 5) {
        self.majorStepPoints = majorStepPoints
        self.minorDivisions = minorDivisions
    }

    var body: some View {
        Canvas { context, size in
            let subStep = majorStepPoints / CGFloat(minorDivisions)
            guard subStep > 0 else { return }
            let count = Int(size.width / subStep)

            for index in 0...count {
                let x = CGFloat(index) * subStep
                let isMajor = index % minorDivisions == 0
                let tickHeight: CGFloat = isMajor ? 18 : 9
                let lineWidth: CGFloat = isMajor ? 1.5 : 1.0

                var path = Path()
                path.move(to: CGPoint(x: x, y: size.height - tickHeight))
                path.addLine(to: CGPoint(x: x, y: size.height))

                context.stroke(
                    path,
                    with: .color(AppTheme.silverTick.opacity(isMajor ? 0.55 : 0.22)),
                    lineWidth: lineWidth
                )
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
