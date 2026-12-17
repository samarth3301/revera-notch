import SwiftUI

/// The notch outline: flared at the screen edge, rounded at the bottom.
struct NotchShape: Shape, Equatable {
    var flare: Double
    var cornerRadius: Double

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(flare, cornerRadius) }
        set { (flare, cornerRadius) = (newValue.first, newValue.second) }
    }

    func path(in rect: CGRect) -> Path {
        let left = rect.minX + flare, right = rect.maxX - flare
        let radius = min(cornerRadius, rect.height - flare)
        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: left, y: rect.minY + flare), control: CGPoint(x: left, y: rect.minY))
            path.addLine(to: CGPoint(x: left, y: rect.maxY - radius))
            path.addQuadCurve(to: CGPoint(x: left + radius, y: rect.maxY), control: CGPoint(x: left, y: rect.maxY))
            path.addLine(to: CGPoint(x: right - radius, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: right, y: rect.maxY - radius), control: CGPoint(x: right, y: rect.maxY))
            path.addLine(to: CGPoint(x: right, y: rect.minY + flare))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: right, y: rect.minY))
            path.closeSubpath()
        }
    }
}

/// The bottom edge of `NotchShape`, from corner to corner.
struct NotchEdge: Shape {
    var shape: NotchShape
    var inset: Double

    var animatableData: AnimatablePair<NotchShape.AnimatableData, Double> {
        get { AnimatablePair(shape.animatableData, inset) }
        set { (shape.animatableData, inset) = (newValue.first, newValue.second) }
    }

    func path(in rect: CGRect) -> Path {
        let left = rect.minX + shape.flare, right = rect.maxX - shape.flare
        let top = rect.maxY - min(shape.cornerRadius, rect.height - shape.flare)
        let radius = rect.maxY - top
        let bottom = rect.maxY - inset
        return Path { path in
            path.move(to: CGPoint(x: left + inset, y: top))
            path.addQuadCurve(to: CGPoint(x: left + radius, y: bottom), control: CGPoint(x: left + inset, y: bottom))
            path.addLine(to: CGPoint(x: right - radius, y: bottom))
            path.addQuadCurve(to: CGPoint(x: right - inset, y: top), control: CGPoint(x: right - inset, y: bottom))
        }
    }
}
