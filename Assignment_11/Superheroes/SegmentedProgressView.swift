//
//  SegmentedProgressView.swift
//  Superheroes
//
//  Created by Балнур on 27.11.2026.
//

import UIKit

class SegmentedProgressView: UIView {

    var progress: CGFloat = 0 {
        didSet {
            setNeedsDisplay()
        }
    }

    var accentColor: UIColor = .systemBlue {
        didSet {
            setNeedsDisplay()
        }
    }

    private let segmentCount = 20

    override var intrinsicContentSize: CGSize {
        CGSize(
            width: UIView.noIntrinsicMetric,
            height: 7
        )
    }

    override func draw(_ rect: CGRect) {

        super.draw(rect)

        let gap: CGFloat = 4

        let totalGap =
            CGFloat(segmentCount - 1) * gap

        let segmentWidth =
            (rect.width - totalGap) /
            CGFloat(segmentCount)

        guard segmentWidth > 0 else { return }

        let filledSegments = Int(
            (min(max(progress, 0), 1) *
             CGFloat(segmentCount)).rounded()
        )

        for index in 0..<segmentCount {

            let x = CGFloat(index) *
                (segmentWidth + gap)

            let segmentRect = CGRect(
                x: x,
                y: 0,
                width: segmentWidth,
                height: rect.height
            )

            let path = UIBezierPath(
                roundedRect: segmentRect,
                cornerRadius: rect.height / 2
            )

            if index < filledSegments {
                accentColor.setFill()
            } else {
                UIColor(
                    red: 35.0 / 255,
                    green: 49.0 / 255,
                    blue: 65.0 / 255,
                    alpha: 1
                ).setFill()
            }

            path.fill()
        }
    }
}

