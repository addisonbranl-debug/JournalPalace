import SwiftUI

struct P5Slant: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // This creates that signature Persona 5 "jagged" rectangle
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + 8))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - 15, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + 20, y: rect.maxY - 5))
        path.closeSubpath()
        return path
    }
}
