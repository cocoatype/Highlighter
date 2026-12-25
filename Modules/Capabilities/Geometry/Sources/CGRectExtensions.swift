//  Created by Geoff Pado on 5/20/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import CoreGraphics

public extension CGRect {
    static func * (rect: CGRect, multiplier: CGFloat) -> CGRect {
        return CGRect(x: rect.origin.x * multiplier, y: rect.origin.y * multiplier, width: rect.size.width * multiplier, height: rect.size.height * multiplier)
    }

    init(_ pointA: CGPoint, _ pointB: CGPoint) {
        let width = pointB.x - pointA.x
        let height = pointB.y - pointA.y
        let nonstandardRect = CGRect(origin: pointA, size: CGSize(width: width, height: height))
        let standardRect = nonstandardRect.standardized
        self.init(origin: standardRect.origin, size: standardRect.size)
    }

    var center: CGPoint {
        return CGPoint(x: midX, y: midY)
    }

    func fitting(rect fittingRect: CGRect) -> CGRect {
        let aspectRatio = width / height
        let fittingAspectRatio = fittingRect.width / fittingRect.height

        if fittingAspectRatio > aspectRatio { // wider fitting rect
            let newRectWidth = aspectRatio * fittingRect.height
            let newRectHeight = fittingRect.height
            let newRectX = (fittingRect.width - newRectWidth) / 2
            let newRectY = CGFloat(0)

            return CGRect(x: newRectX, y: newRectY, width: newRectWidth, height: newRectHeight)
        } else if fittingAspectRatio < aspectRatio { // taller fitting rect
            let newRectWidth = fittingRect.width
            let newRectHeight = 1 / (aspectRatio / fittingRect.width)
            let newRectX = CGFloat(0)
            let newRectY = (fittingRect.height - newRectHeight) / 2

            return CGRect(x: newRectX, y: newRectY, width: newRectWidth, height: newRectHeight)

        } else { // same aspect ratio
            return fittingRect
        }
    }

    /// The corners of the area that this rectangle covers as it moves in a straight line between two offsets. They're
    /// always in the same direction, so that overlapping areas can be filled together.
    func sweptOutline(from start: CGPoint, to end: CGPoint) -> [CGPoint] {
        let first = offsetBy(dx: start.x, dy: start.y)
        let last = offsetBy(dx: end.x, dy: end.y)
        let isMovingRight = end.x >= start.x
        let isMovingUp = end.y >= start.y

        // the outer corners, plus the corners of each end that are to the sides of the direction of movement
        let (left, right) = isMovingRight ? (first, last) : (last, first)
        let (bottom, top) = isMovingUp ? (first, last) : (last, first)
        return [
            CGPoint(x: left.minX, y: left.minY),
            CGPoint(x: bottom.minX, y: bottom.minY),
            CGPoint(x: bottom.maxX, y: bottom.minY),
            CGPoint(x: right.maxX, y: right.minY),
            CGPoint(x: right.maxX, y: right.maxY),
            CGPoint(x: top.maxX, y: top.maxY),
            CGPoint(x: top.minX, y: top.maxY),
            CGPoint(x: left.minX, y: left.maxY),
        ]
    }

    static func flippedRect(from rect: CGRect, scaledTo size: CGSize) -> CGRect {
        var scaledRect = rect

        #if canImport(UIKit)
        scaledRect.origin.y = (1.0 - scaledRect.origin.y)
        #endif

        scaledRect.origin.x *= size.width
        scaledRect.origin.y *= size.height
        scaledRect.size.width *= size.width
        scaledRect.size.height *= size.height

        #if canImport(UIKit)
        scaledRect.origin.y -= scaledRect.size.height
        #endif

        return scaledRect.integral
    }
}
