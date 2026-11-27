//
//  RatingCardView.swift
//  Superheroes
//
//  Created by Балнур on 27.11.2026.
//

import UIKit

class RatingCardView: UIView {

    var rating: Int? {
        didSet {
            setNeedsDisplay()
        }
    }

    var strongestStat: String = "Unknown" {
        didSet {
            setNeedsDisplay()
        }
    }

    var accentColor: UIColor = .systemBlue {
        didSet {
            setNeedsDisplay()
        }
    }

    override var intrinsicContentSize: CGSize {
        CGSize(
            width: UIView.noIntrinsicMetric,
            height: 128
        )
    }

    private var rank: String {

        guard let rating = rating else {
            return "Unknown"
        }

        switch rating {
        case 0..<30:
            return "Rookie"
        case 30..<50:
            return "Enhanced"
        case 50..<70:
            return "Superhuman"
        case 70..<90:
            return "Elite"
        default:
            return "Legendary"
        }
    }

    override func draw(_ rect: CGRect) {

        super.draw(rect)

        let radius: CGFloat = 40

        let center = CGPoint(
            x: 56,
            y: rect.midY
        )

        // Empty circle

        let track = UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: -.pi / 2,
            endAngle: .pi * 1.5,
            clockwise: true
        )

        UIColor(
            red: 41.0 / 255,
            green: 61.0 / 255,
            blue: 80.0 / 255,
            alpha: 1
        ).setStroke()

        track.lineWidth = 6
        track.stroke()

        // Colored circle

        if let rating = rating {

            let progress = CGFloat(rating) / 100

            let circle = UIBezierPath(
                arcCenter: center,
                radius: radius,
                startAngle: -.pi / 2,
                endAngle: -.pi / 2 +
                    2 * .pi * progress,
                clockwise: true
            )

            accentColor.setStroke()

            circle.lineWidth = 6
            circle.lineCapStyle = .round
            circle.stroke()
        }

        // Center number

        let scoreText = rating.map {
            String($0)
        } ?? "—"

        drawText(
            scoreText,
            in: CGRect(
                x: 16,
                y: rect.midY - 24,
                width: 80,
                height: 40
            ),
            font: .systemFont(
                ofSize: 29,
                weight: .bold
            ),
            color: .white,
            alignment: .center
        )

        drawText(
            "/ 100",
            in: CGRect(
                x: 16,
                y: rect.midY + 13,
                width: 80,
                height: 20
            ),
            font: .systemFont(ofSize: 11),
            color: .lightGray,
            alignment: .center
        )

        let textX: CGFloat = 115

        let textWidth = max(
            rect.width - textX - 12,
            0
        )

        // Rating title

        drawText(
            "OVERALL RATING",
            in: CGRect(
                x: textX,
                y: 23,
                width: textWidth,
                height: 20
            ),
            font: .systemFont(
                ofSize: 12,
                weight: .medium
            ),
            color: .lightGray
        )

        // Rank

        drawText(
            rank,
            in: CGRect(
                x: textX,
                y: 48,
                width: textWidth,
                height: 28
            ),
            font: .systemFont(
                ofSize: 21,
                weight: .bold
            ),
            color: .white
        )

        // Highest ability

        drawText(
            "Highest stat: \(strongestStat)",
            in: CGRect(
                x: textX,
                y: 83,
                width: textWidth,
                height: 32
            ),
            font: .systemFont(ofSize: 12),
            color: accentColor
        )
    }

    private func drawText(
        _ text: String,
        in rect: CGRect,
        font: UIFont,
        color: UIColor,
        alignment: NSTextAlignment = .left
    ) {

        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byTruncatingTail

        let attributes: [
            NSAttributedString.Key: Any
        ] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ]

        (text as NSString).draw(
            in: rect,
            withAttributes: attributes
        )
    }
}

