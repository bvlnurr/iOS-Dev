//
//  ViewController.swift
//  Superheroes
//
//  Created by Балнур on 25.11.2026.
//

import UIKit

class ViewController: UIViewController,
                      UITableViewDataSource,
                      UITableViewDelegate,
                      UISearchResultsUpdating {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    private let service = HeroService()
    private var heroes: [Hero] = []
    
    private let searchController =
        UISearchController(searchResultsController: nil)

    private var filteredHeroes: [Hero] = []

    private var displayedHeroes: [Hero] {
        let query = searchController.searchBar.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        return query.isEmpty ? heroes : filteredHeroes
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Heroes"

        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 60

        activityIndicator.hidesWhenStopped = true

        setupSearch()
        
        loadHeroes()
        
        navigationController?.overrideUserInterfaceStyle = .dark
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        title = "Heroes"
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(
            red: 13.0 / 255,
            green: 17.0 / 255,
            blue: 26.0 / 255,
            alpha: 1
        )

        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]

        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(
                ofSize: 38,
                weight: .bold
            )
        ]

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        
        view.backgroundColor = UIColor(
            red: 13.0 / 255,
            green: 17.0 / 255,
            blue: 26.0 / 255,
            alpha: 1
        )

        tableView.backgroundColor = view.backgroundColor
        tableView.separatorStyle = .none
        tableView.rowHeight = 84
    }
    
    
    
    private func setupSearch() {

        searchController.searchResultsUpdater = self

        searchController.obscuresBackgroundDuringPresentation = false

        searchController.hidesNavigationBarDuringPresentation = false

        searchController.searchBar.placeholder = "Search heroes..."

        searchController.searchBar.tintColor = .systemBlue

        navigationItem.searchController = searchController

        navigationItem.hidesSearchBarWhenScrolling = false

        navigationItem.preferredSearchBarPlacement = .stacked

        if #available(iOS 26.0, *) {
            navigationItem.searchBarPlacementAllowsToolbarIntegration = false
        }

        definesPresentationContext = true
    }


    func updateSearchResults(
        for searchController: UISearchController
    ) {

        let query = searchController.searchBar.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        filteredHeroes = heroes.filter {
            $0.name.localizedCaseInsensitiveContains(query)
        }

        tableView.reloadData()
    }


    private func loadHeroes() {
        activityIndicator.startAnimating()

        service.fetchHeroes { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }

                self.activityIndicator.stopAnimating()

                switch result {
                case .success(let heroes):
                    self.heroes = heroes
                    self.updateSearchResults(for: self.searchController)

                case .failure(let error):
                    self.showError(error)
                }
            }
        }
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(
            title: "Couldn't load heroes",
            message: error.localizedDescription,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(
            title: "Retry",
            style: .default
        ) { [weak self] _ in
            self?.loadHeroes()
        })

        alert.addAction(UIAlertAction(
            title: "Cancel",
            style: .cancel
        ))

        present(alert, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return displayedHeroes.count
    }

    
    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "HeroCell",
            for: indexPath
        )

        let hero = displayedHeroes[indexPath.row]

        var content = cell.defaultContentConfiguration()

        content.text = hero.name
        content.textProperties.color = .white
        content.textProperties.font = .systemFont(
            ofSize: 18,
            weight: .semibold
        )

        switch hero.appearance?.gender?.lowercased() {

        case "male":
            content.image = UIImage(systemName: "person.fill")
            content.imageProperties.tintColor = .systemBlue

        case "female":
            content.image = UIImage(systemName: "person.fill")
            content.imageProperties.tintColor = .systemPink

        default:
            content.image = UIImage(
                systemName: "questionmark.circle.fill"
            )
            content.imageProperties.tintColor = .systemGray
        }

        content.imageProperties.maximumSize = CGSize(
            width: 26,
            height: 26
        )

        content.imageToTextPadding = 16

        content.directionalLayoutMargins =
            NSDirectionalEdgeInsets(
                top: 12,
                leading: 30,
                bottom: 12,
                trailing: 24
            )

        cell.contentConfiguration = content
        cell.accessoryType = .none

        let arrow = UIImageView(
            image: UIImage(systemName: "chevron.right")
        )

        arrow.tintColor = UIColor.white.withAlphaComponent(0.35)
        arrow.contentMode = .scaleAspectFit

        let accessory = UIView(
            frame: CGRect(x: 0, y: 0, width: 36, height: 24)
        )

        arrow.frame = CGRect(
            x: 0,
            y: 5,
            width: 10,
            height: 14
        )

        accessory.addSubview(arrow)
        cell.accessoryView = accessory

        var background = UIBackgroundConfiguration.clear()

        background.backgroundColor = UIColor(
            red: 20.0 / 255,
            green: 30.0 / 255,
            blue: 44.0 / 255,
            alpha: 1
        )

        background.cornerRadius = 16

        background.backgroundInsets =
            NSDirectionalEdgeInsets(
                top: 5,
                leading: 16,
                bottom: 5,
                trailing: 16
            )

        background.strokeColor =
            UIColor.white.withAlphaComponent(0.06)

        background.strokeWidth = 1

        cell.backgroundColor = .clear
        cell.backgroundConfiguration = background

        cell.transform = .identity

        return cell
    }

    
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)

        let hero = displayedHeroes[indexPath.row]

        guard let detailVC = storyboard?
            .instantiateViewController(
                withIdentifier: "DetailViewController"
            ) as? DetailViewController else {
            return
        }

        detailVC.hero = hero

        navigationController?.pushViewController(
            detailVC,
            animated: true
        )
    }

    
    func tableView(
        _ tableView: UITableView,
        heightForHeaderInSection section: Int
    ) -> CGFloat {
        return 10
    }

    func tableView(
        _ tableView: UITableView,
        viewForHeaderInSection section: Int
    ) -> UIView? {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }
    
    
    private func accentColor(for hero: Hero) -> UIColor {
        switch hero.biography?.alignment?.lowercased() {
        case "good":
            return UIColor(
                red: 85.0 / 255,
                green: 186.0 / 255,
                blue: 255.0 / 255,
                alpha: 1
            )
        case "bad":
            return .systemRed
        case "neutral":
            return .systemPurple
        default:
            return .systemGray
        }
    }

    private func cleanValue(_ value: String?) -> String {
        guard let value = value else { return "Unknown" }

        let text = value.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if text.isEmpty || text == "-" || text.lowercased() == "null" {
            return "Unknown"
        }

        return text
    }

}

