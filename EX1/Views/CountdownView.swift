import UIKit

final class CountdownView: UIView {
    var fraction: CGFloat = 1 {
        didSet { setNeedsDisplay() }
    }

    override func draw(_ rect: CGRect) {
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - 3
        let start = -CGFloat.pi / 2
        let end = start + 2 * .pi * fraction

        let track = UIBezierPath(arcCenter: center, radius: radius, startAngle: 0,
                                 endAngle: 2 * .pi, clockwise: true)
        track.lineWidth = 4
        UIColor.white.withAlphaComponent(0.12).setStroke()
        track.stroke()

        let progress = UIBezierPath(arcCenter: center, radius: radius, startAngle: start,
                                    endAngle: end, clockwise: true)
        progress.lineWidth = 4
        progress.lineCapStyle = .round
        tintColor.setStroke()
        progress.stroke()

        let ticks = UIBezierPath()
        for mark in 0..<60 {
            let angle = CGFloat(mark) * .pi / 30
            let length: CGFloat = mark.isMultiple(of: 5) ? 6 : 2
            func point(_ distance: CGFloat) -> CGPoint {
                CGPoint(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance)
            }
            ticks.move(to: point(radius - 7))
            ticks.addLine(to: point(radius - 7 - length))
        }
        tintColor.withAlphaComponent(0.75).setStroke()
        ticks.stroke()
    }
}
