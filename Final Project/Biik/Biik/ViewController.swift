//
//  ViewController.swift
//  Biik
//
//  Created by Балнур on 18.12.2026.
//

import UIKit

final class ViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchField: UITextField!

    @IBOutlet weak var allButton: UIButton!
    @IBOutlet weak var savedButton: UIButton!
    @IBOutlet weak var climbedButton: UIButton!

    private let service: PeakServiceProtocol = PeakService()
    private let store = BiikStore.shared

    private var allPeaks: [Peak] = []
    private var filteredPeaks: [Peak] = []

    private var featuredRow = 0
    private var isLoading = false

    private enum Filter {
        case all
        case saved
        case climbed
    }

    private var currentFilter: Filter = .all

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self

        tableView.separatorStyle = .none
        tableView.estimatedRowHeight = 100

        tableView.keyboardDismissMode = .onDrag

        searchField.clearButtonMode = .whileEditing
        searchField.delegate = self

        let refresh = UIRefreshControl()

        refresh.tintColor = BiikAppearance.green

        refresh.addTarget(
            self,
            action: #selector(refreshPeaks),
            for: .valueChanged
        )

        tableView.refreshControl = refresh

        loadPeaks()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController?.setNavigationBarHidden(
            true,
            animated: false
        )

        if !allPeaks.isEmpty {
            applyFilter(resetPosition: false)
        }
    }

    private func loadPeaks() {
        do {
            allPeaks = sortPeaks(
                try service.loadLocalPeaks()
            )

            applyFilter()

        } catch {
            print("Local data error: \(error)")
            refreshPeaks()
        }
    }

    private func sortPeaks(
        _ peaks: [Peak]
    ) -> [Peak] {

        peaks.sorted { first, second in

            func priority(_ peak: Peak) -> Int {
                switch peak.id {
                case 3718134916:
                    return 0
                case 6639901689:
                    return 1
                default:
                    return 2
                }
            }

            let p1 = priority(first)
            let p2 = priority(second)

            if p1 != p2 {
                return p1 < p2
            }

            return first.name.localizedStandardCompare(
                second.name
            ) == .orderedAscending
        }
    }

    @objc private func refreshPeaks() {

        guard !isLoading else {
            return
        }

        isLoading = true
        tableView.refreshControl?.beginRefreshing()

        Task {

            defer {
                isLoading = false
                tableView.refreshControl?.endRefreshing()
            }

            do {
                print("Loading peaks from API...")

                let result = try await service.fetchPeaks()

                allPeaks = sortPeaks(result)

                applyFilter()

                print("API SUCCESS: \(result.count) peaks")

            } catch {

                print("API unavailable: \(error)")

                let message = allPeaks.isEmpty
                    ? "Unable to load peaks. Please check your connection."
                    : "The server is temporarily unavailable. Previously loaded peaks are still available."

                showMessage(
                    title: "Connection error",
                    message: message
                )
            }
        }
    }

    private func applyFilter(
        resetPosition: Bool = true
    ) {

        let search = searchField.text?
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            ) ?? ""

        filteredPeaks = allPeaks.filter { peak in

            let matchesFilter: Bool

            switch currentFilter {

            case .all:
                matchesFilter = true

            case .saved:
                matchesFilter = store.isSaved(peak.id)

            case .climbed:
                matchesFilter = store.climbedPeakIDs
                    .contains(peak.id)
            }

            let matchesSearch = search.isEmpty
                || peak.name.localizedCaseInsensitiveContains(search)
                || (peak.tags.name?
                    .localizedCaseInsensitiveContains(search) ?? false)

            return matchesFilter && matchesSearch
        }

        if resetPosition {
            featuredRow = 0
        } else {
            featuredRow = min(
                featuredRow,
                max(0, filteredPeaks.count - 1)
            )
        }

        updateButtons()

        tableView.reloadData()

        if resetPosition {
            tableView.setContentOffset(
                CGPoint(
                    x: 0,
                    y: -tableView.adjustedContentInset.top
                ),
                animated: false
            )
        }
    }

    private func updateButtons() {

        BiikAppearance.filterButton(
            allButton,
            selected: currentFilter == .all
        )

        BiikAppearance.filterButton(
            savedButton,
            selected: currentFilter == .saved
        )

        BiikAppearance.filterButton(
            climbedButton,
            selected: currentFilter == .climbed
        )
    }

    @IBAction func searchChanged(
        _ sender: UITextField
    ) {
        applyFilter()
    }

    @IBAction func allTapped(_ sender: UIButton) {
        currentFilter = .all
        applyFilter()
    }

    @IBAction func savedTapped(_ sender: UIButton) {
        currentFilter = .saved
        applyFilter()
    }

    @IBAction func climbedTapped(_ sender: UIButton) {
        currentFilter = .climbed
        applyFilter()
    }

    @IBAction func viewAllTapped(_ sender: UIButton) {
        searchField.text = ""
        currentFilter = .all

        view.endEditing(true)
        applyFilter()

        if !filteredPeaks.isEmpty {
            tableView.scrollToRow(
                at: IndexPath(row: 0, section: 0),
                at: .top,
                animated: true
            )
        }
    }

    @IBAction func notificationTapped(
        _ sender: UIButton
    ) {
        showMessage(
            title: "Notifications",
            message: "You have no new notifications."
        )
    }
}

extension ViewController: UITextFieldDelegate {

    func textFieldShouldReturn(
        _ textField: UITextField
    ) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

extension ViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        filteredPeaks.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let identifier = indexPath.row == featuredRow
            ? "FeaturedPeak"
            : "CompactPeak"

        let cell = tableView.dequeueReusableCell(
            withIdentifier: identifier,
            for: indexPath
        ) as! PeakCell

        let peak = filteredPeaks[indexPath.row]

        cell.configure(
            with: peak,
            saved: store.isSaved(peak.id)
        )

        cell.onBookmark = { [weak self, weak cell] in

            guard let self = self else {
                return
            }

            self.store.toggleSaved(peak.id)

            if self.currentFilter == .saved {
                self.applyFilter()
            } else {
                cell?.configure(
                    with: peak,
                    saved: self.store.isSaved(peak.id)
                )
            }
        }

        return cell
    }
}

extension ViewController: UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        indexPath.row == featuredRow ? 254 : 88
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        let peak = filteredPeaks[indexPath.row]

        guard let controller = storyboard?
            .instantiateViewController(
                withIdentifier: "PeakDetails"
            ) as? PeakDetailsViewController else {
            return
        }

        controller.peak = peak

        controller.hidesBottomBarWhenPushed = true

        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }

    func scrollViewDidEndDecelerating(
        _ scrollView: UIScrollView
    ) {
        expandVisiblePeak()
    }

    func scrollViewDidEndDragging(
        _ scrollView: UIScrollView,
        willDecelerate decelerate: Bool
    ) {
        if !decelerate {
            expandVisiblePeak()
        }
    }

    private func expandVisiblePeak() {

        guard !filteredPeaks.isEmpty else {
            return
        }

        let visibleTop = tableView.contentOffset.y
            + tableView.adjustedContentInset.top

        let headerBottom = tableView.tableHeaderView?
            .frame.maxY ?? 0

        guard visibleTop >= headerBottom else {
            return
        }

        guard let first = tableView.indexPathsForVisibleRows?
            .min(by: { $0.row < $1.row }) else {
            return
        }

        guard first.row != featuredRow,
              featuredRow < filteredPeaks.count else {
            return
        }

        let old = IndexPath(
            row: featuredRow,
            section: 0
        )

        let oldOrigin = tableView.rectForRow(
            at: first
        ).minY

        featuredRow = first.row

        UIView.performWithoutAnimation {

            tableView.reloadRows(
                at: [old, first],
                with: .none
            )

            tableView.layoutIfNeeded()

            let newOrigin = tableView.rectForRow(
                at: first
            ).minY

            var offset = tableView.contentOffset

            offset.y += newOrigin - oldOrigin

            tableView.setContentOffset(
                offset,
                animated: false
            )
        }
    }
}

