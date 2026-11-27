//
//  DetailViewController.swift
//  Superheroes
//
//  Created by Балнур on 25.11.2026.
//

import UIKit

class DetailViewController: UIViewController {

    @IBOutlet weak var heroImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var segmentedControl: UISegmentedControl!
    @IBOutlet weak var statsStack: UIStackView!
    @IBOutlet weak var aboutStack: UIStackView!

    @IBOutlet weak var publisherLabel: UILabel!
    @IBOutlet weak var identityLabel: UILabel!
    @IBOutlet weak var ratingCard: RatingCardView!

    var hero: Hero?

    private var accentColor: UIColor = .systemBlue

    private var previousWidth: CGFloat = 0

    private let screenColor = UIColor(
        red: 13.0 / 255,
        green: 17.0 / 255,
        blue: 26.0 / 255,
        alpha: 1
    )

    private let cardColor = UIColor(
        red: 20.0 / 255,
        green: 30.0 / 255,
        blue: 44.0 / 255,
        alpha: 1
    )

    private let mutedColor = UIColor(
        red: 146.0 / 255,
        green: 158.0 / 255,
        blue: 175.0 / 255,
        alpha: 1
    )

    private var stats: [(String, Int?)] {
        [
            ("Intelligence", hero?.powerstats?.intelligence),
            ("Strength", hero?.powerstats?.strength),
            ("Speed", hero?.powerstats?.speed),
            ("Durability", hero?.powerstats?.durability),
            ("Power", hero?.powerstats?.power),
            ("Combat", hero?.powerstats?.combat)
        ]
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let hero = hero else { return }

        title = "Hero Dossier"

        navigationItem.largeTitleDisplayMode = .never

        configureDesign()
        configureHero(hero)

        segmentedControl.selectedSegmentIndex = 0
        updateSection()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let width = statsStack.bounds.width

        if width > 0 &&
            abs(previousWidth - width) > 0.5 {

            previousWidth = width

            configureStatLabels()
            configurePublisher()
        }
    }

    // Design

    private func configureDesign() {

        overrideUserInterfaceStyle = .dark

        navigationController?
            .overrideUserInterfaceStyle = .dark

        view.backgroundColor = screenColor

        switch hero?.biography?.alignment?.lowercased() {

        case "good":
            accentColor = UIColor(
                red: 85.0 / 255,
                green: 186.0 / 255,
                blue: 255.0 / 255,
                alpha: 1
            )

        case "bad":
            accentColor = .systemRed

        case "neutral":
            accentColor = .systemPurple

        default:
            accentColor = .systemGray
        }

        heroImageView.contentMode = .scaleAspectFit
        heroImageView.layer.cornerRadius = 20
        heroImageView.clipsToBounds = true
        heroImageView.backgroundColor = cardColor
        heroImageView.tintColor = accentColor

        nameLabel.font = .systemFont(
            ofSize: 32,
            weight: .bold
        )

        nameLabel.textColor = .white
        nameLabel.textAlignment = .left
        nameLabel.numberOfLines = 0

        publisherLabel.numberOfLines = 1
        publisherLabel.textAlignment = .left

        identityLabel.font = .systemFont(
            ofSize: 17
        )

        identityLabel.textColor = mutedColor
        identityLabel.textAlignment = .left
        identityLabel.numberOfLines = 0

        ratingCard.backgroundColor = cardColor
        ratingCard.layer.cornerRadius = 16

        ratingCard.layer.borderWidth = 1

        ratingCard.layer.borderColor =
            accentColor.withAlphaComponent(0.2).cgColor

        ratingCard.clipsToBounds = true
        ratingCard.accentColor = accentColor
        ratingCard.contentMode = .redraw

        segmentedControl.selectedSegmentTintColor =
            accentColor.withAlphaComponent(0.22)

        segmentedControl.backgroundColor = cardColor
        segmentedControl.layer.cornerRadius = 16
        segmentedControl.layer.borderWidth = 1
        segmentedControl.layer.borderColor =
            accentColor.withAlphaComponent(0.18).cgColor

        segmentedControl.setTitleTextAttributes(
            [
                .foregroundColor: UIColor.white,
                .font: UIFont.systemFont(
                    ofSize: 16,
                    weight: .semibold
                )
            ],
            for: .selected
        )

        segmentedControl.setTitleTextAttributes(
            [
                .foregroundColor: mutedColor,
                .font: UIFont.systemFont(ofSize: 16)
            ],
            for: .normal
        )

        statsStack.spacing = 12
        aboutStack.spacing = 22
    }

    // Hero

    private func configureHero(_ hero: Hero) {

        nameLabel.text = hero.name.uppercased()

        identityLabel.text =
            cleanValue(hero.biography?.fullName)

        configurePublisher()
        configureRating()
        configureStatLabels()
        configureAbout()

        loadImage(
            from: hero.images?.lg ?? hero.images?.md
        )
    }

    // Status

    private func heroStatus() -> String {

        switch hero?.biography?.alignment?.lowercased() {

        case "good":
            return "HERO"

        case "bad":
            return "VILLAIN"

        case "neutral":
            return "NEUTRAL"

        default:
            return "UNKNOWN"
        }
    }

    private func configurePublisher() {

        let publisher =
            cleanValue(hero?.biography?.publisher)
                .uppercased()

        let paragraph = NSMutableParagraphStyle()

        paragraph.tabStops = [
            NSTextTab(
                textAlignment: .right,
                location: max(
                    publisherLabel.bounds.width - 2,
                    1
                ),
                options: [:]
            )
        ]

        let text = NSMutableAttributedString(
            string: "\(publisher)\t",
            attributes: [
                .font: UIFont.systemFont(
                    ofSize: 14,
                    weight: .bold
                ),
                .foregroundColor: accentColor
            ]
        )

        text.append(
            iconAttachment("shield.checkered")
        )

        text.append(NSAttributedString(
            string: " \(heroStatus())",
            attributes: [
                .font: UIFont.systemFont(
                    ofSize: 13,
                    weight: .medium
                ),
                .foregroundColor: accentColor
            ]
        ))

        text.addAttribute(
            .paragraphStyle,
            value: paragraph,
            range: NSRange(
                location: 0,
                length: text.length
            )
        )

        publisherLabel.attributedText = text
    }

    // Rating

    private func configureRating() {

        let values = stats.compactMap { $0.1 }

        if values.count == 6 {

            let average = Double(
                values.reduce(0, +)
            ) / 6

            ratingCard.rating =
                Int(average.rounded())

            ratingCard.strongestStat = stats.max {
                ($0.1 ?? 0) < ($1.1 ?? 0)
            }?.0 ?? "Unknown"

        } else {

            ratingCard.rating = nil
            ratingCard.strongestStat = "Unknown"
        }
    }

    // Stats labels

    private func configureStatLabels() {

        let labels = statsStack.arrangedSubviews
            .compactMap { $0 as? UILabel }

        let icons = [
            "brain",
            "dumbbell.fill",
            "bolt.fill",
            "shield",
            "flame",
            "scope"
        ]

        for (index, stat) in stats.enumerated() {

            guard index < labels.count else {
                continue
            }

            let label = labels[index]

            let paragraph = NSMutableParagraphStyle()

            paragraph.tabStops = [
                NSTextTab(
                    textAlignment: .right,
                    location: max(
                        statsStack.bounds.width - 2,
                        1
                    ),
                    options: [:]
                )
            ]

            let text = NSMutableAttributedString(
                attributedString: iconAttachment(
                    icons[index]
                )
            )

            text.append(NSAttributedString(
                string: "  \(stat.0)\t",
                attributes: [
                    .font: UIFont.systemFont(
                        ofSize: 17
                    ),
                    .foregroundColor: UIColor.white
                ]
            ))

            let percentage = stat.1.map {
                "\($0)%"
            } ?? "Unknown"

            text.append(NSAttributedString(
                string: percentage,
                attributes: [
                    .font: UIFont.monospacedDigitSystemFont(
                        ofSize: 17,
                        weight: .bold
                    ),
                    .foregroundColor: accentColor
                ]
            ))

            text.addAttribute(
                .paragraphStyle,
                value: paragraph,
                range: NSRange(
                    location: 0,
                    length: text.length
                )
            )

            label.numberOfLines = 1
            label.textAlignment = .left
            label.attributedText = text
        }
    }

    // Icons

    private func iconAttachment(
        _ symbol: String
    ) -> NSAttributedString {

        let size = CGSize(
            width: 34,
            height: 34
        )

        let renderer = UIGraphicsImageRenderer(
            size: size
        )

        let image = renderer.image { _ in

            let rect = CGRect(
                origin: .zero,
                size: size
            )

            accentColor.withAlphaComponent(0.12)
                .setFill()

            UIBezierPath(
                roundedRect: rect,
                cornerRadius: 9
            ).fill()

            let configuration =
                UIImage.SymbolConfiguration(
                    pointSize: 16,
                    weight: .medium
                )

            if let icon = UIImage(
                systemName: symbol,
                withConfiguration: configuration
            ) {

                let coloredIcon = icon.withTintColor(
                    accentColor,
                    renderingMode: .alwaysOriginal
                )

                coloredIcon.draw(
                    in: CGRect(
                        x: 9,
                        y: 9,
                        width: 16,
                        height: 16
                    )
                )
            }
        }

        let attachment = NSTextAttachment()
        attachment.image = image

        attachment.bounds = CGRect(
            x: 0,
            y: -9,
            width: 34,
            height: 34
        )

        return NSAttributedString(
            attachment: attachment
        )
    }

    // Segmented bars

    private func configureBars() {

        let bars = statsStack.arrangedSubviews
            .compactMap {
                $0 as? SegmentedProgressView
            }

        for (index, bar) in bars.enumerated() {

            guard index < stats.count else {
                continue
            }

            bar.backgroundColor = .clear
            bar.accentColor = accentColor
            bar.contentMode = .redraw

            let value = stats[index].1 ?? 0

            bar.progress =
                CGFloat(min(max(value, 0), 100)) / 100
        }
    }

    // About

    private func configureAbout() {

        let info: [(String, String?)] = [
            ("Full name", hero?.biography?.fullName),
            ("Publisher", hero?.biography?.publisher),
            ("Alignment", hero?.biography?.alignment?.capitalized),
            ("Gender", hero?.appearance?.gender),
            ("Race", hero?.appearance?.race),
            ("Height", hero?.appearance?.height?.last)
        ]

        let labels = aboutStack.arrangedSubviews
            .compactMap { $0 as? UILabel }

        for (index, label) in labels.enumerated() {

            guard index < info.count else {
                label.isHidden = true
                continue
            }

            let item = info[index]

            let text = NSMutableAttributedString(
                string: "\(item.0)\n",
                attributes: [
                    .font: UIFont.systemFont(
                        ofSize: 14,
                        weight: .medium
                    ),
                    .foregroundColor: mutedColor
                ]
            )

            text.append(NSAttributedString(
                string: cleanValue(item.1),
                attributes: [
                    .font: UIFont.systemFont(
                        ofSize: 20,
                        weight: .semibold
                    ),
                    .foregroundColor: UIColor.white
                ]
            ))

            label.attributedText = text
            label.numberOfLines = 0
            label.textAlignment = .left
        }
    }
    
    
    // Missing data

    private func cleanValue(
        _ value: String?
    ) -> String {

        guard let value = value else {
            return "Unknown"
        }

        let text = value.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if text.isEmpty ||
            ["-", "null", "0 cm", "0 kg"]
                .contains(text.lowercased()) {

            return "Unknown"
        }

        return text
    }

    // Networking

    private func loadImage(
        from urlString: String?
    ) {

        heroImageView.image = UIImage(
            systemName: "person.crop.rectangle"
        )

        guard let urlString = urlString,
              let url = URL(string: urlString) else {
            return
        }

        URLSession.shared.dataTask(with: url) {
            [weak self] data, response, error in

            guard error == nil,
                  let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode),
                  let data = data else {
                return
            }

            DispatchQueue.main.async {

                guard let self = self,
                      let image = UIImage(data: data) else {
                    return
                }

                UIView.transition(
                    with: self.heroImageView,
                    duration: 0.35,
                    options: .transitionCrossDissolve,
                    animations: {
                        self.heroImageView.image = image
                    }
                )
            }

        }.resume()
    }

    // Tabs

    @IBAction func segmentChanged(
        _ sender: UISegmentedControl
    ) {

        UISelectionFeedbackGenerator()
            .selectionChanged()

        UIView.transition(
            with: view,
            duration: 0.2,
            options: .transitionCrossDissolve,
            animations: {
                self.updateSection()
            }
        )
    }

    private func updateSection() {

        let showStats =
            segmentedControl.selectedSegmentIndex == 0

        statsStack.isHidden = !showStats
        aboutStack.isHidden = showStats

        if showStats {
            configureBars()
        }
    }
}
