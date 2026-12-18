//
//  ProfileRewardsControllers.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import UIKit

final class ProfileViewController: UIViewController {

    @IBOutlet weak var peaksCountLabel: UILabel!
    @IBOutlet weak var hikesCountLabel: UILabel!
    @IBOutlet weak var eventsCountLabel: UILabel!

    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var medalsHeight: NSLayoutConstraint!

    @IBOutlet weak var upcomingLabel: UILabel!

    private let store = BiikStore.shared

    private var previousWidth: CGFloat = 0

    override func viewDidLoad() {
        super.viewDidLoad()

        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.isScrollEnabled = false

        if let layout = collectionView.collectionViewLayout
            as? UICollectionViewFlowLayout {

            layout.estimatedItemSize = .zero

            layout.minimumLineSpacing = 12
            layout.minimumInteritemSpacing = 8
            layout.sectionInset = .zero
        }

        upcomingLabel.numberOfLines = 0
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        updateProfile()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let width = collectionView.bounds.width

        if width != previousWidth {

            previousWidth = width

            collectionView.collectionViewLayout
                .invalidateLayout()
        }
    }

    private func updateProfile() {

        peaksCountLabel.text = "\(store.medalCount)"

        let joined = store.events.filter {
            $0.isJoined
        }

        let created = store.events.filter {
            $0.isCreatedByMe
        }

        hikesCountLabel.text = "\(joined.count)"
        eventsCountLabel.text = "\(created.count)"

        let upcoming = store.events.filter {
            ($0.isJoined || $0.isCreatedByMe)
            && $0.date > Date()
        }.sorted {
            $0.date < $1.date
        }

        if upcoming.isEmpty {

            upcomingLabel.text = "No upcoming hikes yet"

        } else {

            upcomingLabel.text = upcoming.map { event in

                "\(event.name) · " +
                BiikAppearance.dateText(
                    event.date,
                    includeTime: true
                )

            }.joined(separator: "\n\n")
        }

        let medalItems = max(
            6,
            store.medalCount
        )

        let rows = (medalItems + 2) / 3

        medalsHeight.constant = CGFloat(
            rows * 104 + max(0, rows - 1) * 12
        )

        collectionView.reloadData()
    }
}

extension ProfileViewController:
    UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {

        max(6, store.medalCount)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "MedalCell",
            for: indexPath
        ) as! MedalCell

        let medals = store.medalAchievements

        let achievement: Achievement?

        if indexPath.item < medals.count {
            achievement = medals[indexPath.item]
        } else {
            achievement = nil
        }

        cell.configure(
            achievement: achievement,
            index: indexPath.item
        )

        return cell
    }
}

extension ProfileViewController:
    UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout:
            UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {

        let width = floor(
            (collectionView.bounds.width - 16) / 3
        )

        return CGSize(
            width: max(1, width),
            height: 104
        )
    }

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {

        let medals = store.medalAchievements

        guard indexPath.item < medals.count else {

            showMessage(
                title: "Locked medal",
                message: "Log a new mountain ascent to earn another medal."
            )

            return
        }

        let medal = medals[indexPath.item]

        let date = BiikAppearance.dateText(
            medal.date
        )

        let photoStatus = medal.photoFile == nil
            ? ""
            : "\n\nPhoto attached"

        showMessage(
            title: medal.peakName,
            message: """
            Summit medal earned!

            Date: \(date)

            \(medal.notes)\(photoStatus)
            """
        )
    }
}

final class RewardsViewController: UIViewController {

    @IBOutlet weak var countLabel: UILabel!
    @IBOutlet weak var nextLabel: UILabel!
    @IBOutlet weak var progressView: UIProgressView!

    @IBOutlet weak var toteBagLabel: UILabel!
    @IBOutlet weak var bottleLabel: UILabel!
    @IBOutlet weak var backpackLabel: UILabel!

    private let store = BiikStore.shared

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        updateRewards()
    }

    private func updateRewards() {

        let medals = store.medalCount

        let targets = [5, 10, 20]

        let nextTarget = targets.first {
            medals < $0
        } ?? 20

        countLabel.text = "\(medals) / \(nextTarget) medals"

        let progress = min(
            Float(medals) / Float(nextTarget),
            1
        )

        progressView.setProgress(
            progress,
            animated: true
        )

        if medals >= 20 {

            nextLabel.text = "All rewards unlocked!"

        } else {

            nextLabel.text =
                "\(nextTarget - medals) more peaks to unlock"
        }

        toteBagLabel.text = medals >= 5
            ? "Biik Tote Bag ✓"
            : "Biik Tote Bag"

        bottleLabel.text = medals >= 10
            ? "Adventure Bottle ✓"
            : "Adventure Bottle"

        backpackLabel.text = medals >= 20
            ? "Hiking Backpack ✓"
            : "Hiking Backpack"

        toteBagLabel.textColor = medals >= 5
            ? BiikAppearance.green
            : .label

        bottleLabel.textColor = medals >= 10
            ? BiikAppearance.green
            : .label

        backpackLabel.textColor = medals >= 20
            ? BiikAppearance.green
            : .label
    }
}

final class BiikTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let appearance = UITabBarAppearance()

        appearance.configureWithOpaqueBackground()

        appearance.backgroundColor = .white
        appearance.shadowColor = .clear

        appearance.stackedLayoutAppearance
            .normal.iconColor = .systemGray

        appearance.stackedLayoutAppearance
            .normal.titleTextAttributes = [
                .foregroundColor: UIColor.systemGray
            ]

        appearance.stackedLayoutAppearance
            .selected.iconColor = BiikAppearance.green

        appearance.stackedLayoutAppearance
            .selected.titleTextAttributes = [
                .foregroundColor: BiikAppearance.green
            ]

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance

        tabBar.tintColor = BiikAppearance.green
        tabBar.unselectedItemTintColor = .systemGray
    }
}
