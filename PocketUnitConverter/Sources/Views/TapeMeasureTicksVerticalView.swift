import SwiftUI

struct TapeMeasureTicksVerticalView: View {
    let majorStepPoints: CGFloat
    let minorDivisions: Int

    init(majorStepPoints: CGFloat = 44, minorDivisions: Int = 4) {
        self.majorStepPoints = majorStepPoints
        self.minorDivisions = minorDivisions
    }

    var body: some View {
        Canvas { context, size in
            let subStep = majorStepPoints / CGFloat(minorDivisions)
            guard subStep > 0 else { return }
            let count = Int(size.height / subStep)

            for index in 0...count {
                let y = CGFloat(index) * subStep
                let isMajor = index % minorDivisions == 0
                let tickWidth: CGFloat = isMajor ? 14 : 7
                let lineWidth: CGFloat = isMajor ? 1.5 : 1.0

                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: tickWidth, y: y))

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
