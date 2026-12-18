//
//  BiikCells.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import UIKit

final class PeakCell: UITableViewCell {

    @IBOutlet weak var peakImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    @IBOutlet weak var bookmarkButton: UIButton?

    var onBookmark: (() -> Void)?

    func configure(
        with peak: Peak,
        saved: Bool
    ) {
        nameLabel.text = peak.name

        subtitleLabel.text =
            "\(peak.location) · \(peak.elevation)"

        peakImageView.image = BiikAppearance.peakImage(peak)

        peakImageView.contentMode = peak.imageName == nil
            ? .scaleAspectFit
            : .scaleAspectFill

        peakImageView.tintColor = BiikAppearance.sage

        selectionStyle = .none

        let image = UIImage(
            systemName: saved
                ? "bookmark.fill"
                : "bookmark"
        )

        if var configuration = bookmarkButton?.configuration {
            configuration.image = image
            bookmarkButton?.configuration = configuration
        } else {
            bookmarkButton?.setImage(
                image,
                for: .normal
            )
        }
    }

    @IBAction func bookmarkTapped(_ sender: UIButton) {
        onBookmark?()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onBookmark = nil
        peakImageView.image = nil
    }
}

final class EventCell: UITableViewCell {

    @IBOutlet weak var eventImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!

    func configure(with event: HikingEvent) {

        nameLabel.text = event.name

        dateLabel.text = BiikAppearance.dateText(
            event.date,
            includeTime: true
        )

        eventImageView.image = UIImage(
            named: event.imageName
        )

        selectionStyle = .none
    }
}

final class MedalCell: UICollectionViewCell {

    @IBOutlet weak var medalImageView: UIImageView!
    @IBOutlet weak var medalNameLabel: UILabel!

    func configure(
        achievement: Achievement?,
        index: Int
    ) {
        if let achievement = achievement {

            medalNameLabel.text = achievement.peakName

            medalImageView.image = UIImage(
                systemName: "medal.fill"
            )

            let colors = [
                BiikAppearance.gold,
                BiikAppearance.sage,
                UIColor.brown
            ]

            medalImageView.tintColor =
                colors[index % colors.count]

        } else {

            medalNameLabel.text = "Locked"

            medalImageView.image = UIImage(
                systemName: "lock.fill"
            )

            medalImageView.tintColor = .systemGray
        }

        medalNameLabel.numberOfLines = 2
        medalNameLabel.textAlignment = .center

        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        contentView.layer.masksToBounds = true
    }
}
