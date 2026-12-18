//
//  CommunityControllers.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import UIKit

final class CommunityViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var upcomingButton: UIButton!
    @IBOutlet weak var myEventsButton: UIButton!

    private let store = BiikStore.shared

    private var displayedEvents: [HikingEvent] = []

    private var showMyEvents = false

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self

        tableView.separatorStyle = .none
        tableView.rowHeight = 244
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        reloadEvents()
    }

    private func reloadEvents() {

        if showMyEvents {

            displayedEvents = store.events.filter {
                $0.isJoined || $0.isCreatedByMe
            }

        } else {

            displayedEvents = store.events.filter {
                $0.date > Date()
            }
        }

        displayedEvents.sort {
            $0.date < $1.date
        }

        BiikAppearance.filterButton(
            upcomingButton,
            selected: !showMyEvents
        )

        BiikAppearance.filterButton(
            myEventsButton,
            selected: showMyEvents
        )

        tableView.reloadData()
    }

    @IBAction func upcomingTapped(_ sender: UIButton) {

        showMyEvents = false
        reloadEvents()
    }

    @IBAction func myEventsTapped(_ sender: UIButton) {

        showMyEvents = true
        reloadEvents()
    }

    @IBAction func createTapped(_ sender: UIButton) {

        guard let controller = storyboard?
            .instantiateViewController(
                withIdentifier: "CreateEvent"
            ) as? CreateEventViewController else {
            return
        }

        controller.hidesBottomBarWhenPushed = true

        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }
}

extension CommunityViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        displayedEvents.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "EventCell",
            for: indexPath
        ) as! EventCell

        cell.configure(
            with: displayedEvents[indexPath.row]
        )

        return cell
    }
}

extension CommunityViewController: UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        let event = displayedEvents[indexPath.row]

        guard let controller = storyboard?
            .instantiateViewController(
                withIdentifier: "EventDetails"
            ) as? EventDetailsViewController else {
            return
        }

        controller.eventID = event.id

        controller.hidesBottomBarWhenPushed = true

        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }
}

final class EventDetailsViewController: UIViewController {

    @IBOutlet weak var photoImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!

    @IBOutlet weak var meetingLabel: UILabel!
    @IBOutlet weak var participantsLabel: UILabel!

    @IBOutlet weak var descriptionLabel: UILabel!

    @IBOutlet weak var registrationLabel: UILabel!
    @IBOutlet weak var joinButton: UIButton!

    var eventID: UUID?

    private let store = BiikStore.shared

    override func viewDidLoad() {
        super.viewDidLoad()

        titleLabel.numberOfLines = 0
        meetingLabel.numberOfLines = 0
        descriptionLabel.numberOfLines = 0

        displayEvent()
    }

    private func displayEvent() {

        guard let eventID = eventID,
              let event = store.event(
                withID: eventID
              ) else {
            return
        }

        titleLabel.text = event.name

        dateLabel.text = BiikAppearance.dateText(
            event.date,
            includeTime: true
        )

        meetingLabel.text = event.meetingPoint

        participantsLabel.text =
            "\(event.participants) / \(event.maxParticipants) participants"

        descriptionLabel.text = """
        Mountain peak: \(event.peakName)

        \(event.notes)
        """

        photoImageView.image = UIImage(
            named: event.imageName
        )

        if event.isCreatedByMe {

            registrationLabel.text = "You organized this hike"

            BiikAppearance.setTitle(
                "Your event",
                for: joinButton
            )

            joinButton.isEnabled = false

        } else if event.isJoined {

            registrationLabel.text = "You are registered!"

            BiikAppearance.setTitle(
                "Leave hike",
                for: joinButton
            )

            joinButton.isEnabled = true

        } else if event.isRegistrationOpen {

            registrationLabel.text = "Registration is open"

            BiikAppearance.setTitle(
                "Join hike",
                for: joinButton
            )

            joinButton.isEnabled = true

        } else {

            registrationLabel.text = "Registration is closed"

            BiikAppearance.setTitle(
                "Unavailable",
                for: joinButton
            )

            joinButton.isEnabled = false
        }
    }

    @IBAction func backTapped(_ sender: UIButton) {
        goBack()
    }

    @IBAction func joinTapped(_ sender: UIButton) {

        guard let id = eventID else {
            return
        }

        if store.toggleJoin(eventID: id) {

            displayEvent()

        } else {

            showMessage(
                title: "Registration unavailable",
                message: "You cannot register for this hike."
            )
        }
    }
}

final class CreateEventViewController: BiikFormController {

    @IBOutlet weak var nameField: UITextField!

    @IBOutlet weak var peakField: UITextField!

    @IBOutlet weak var dateField: UITextField!

    @IBOutlet weak var meetingField: UITextField!

    @IBOutlet weak var capacityField: UITextField!

    @IBOutlet weak var notesView: UITextView!

    private let store = BiikStore.shared

    override func viewDidLoad() {
        super.viewDidLoad()

        notesView.text = ""

        capacityField.keyboardType = .numberPad

        configureDateField(
            dateField,
            includeTime: true
        )

        addDoneToolbar(to: capacityField)
        addDoneToolbar(to: nameField)
        addDoneToolbar(to: peakField)
        addDoneToolbar(to: meetingField)
        addDoneToolbar(to: notesView)
    }

    @IBAction func backTapped(_ sender: UIButton) {
        goBack()
    }

    @IBAction func publishTapped(_ sender: UIButton) {

        view.endEditing(true)

        let name = nameField.text?
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            ) ?? ""

        let peak = peakField.text?
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            ) ?? ""

        let meeting = meetingField.text?
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            ) ?? ""

        guard !name.isEmpty,
              !peak.isEmpty,
              !meeting.isEmpty,
              !(dateField.text ?? "").isEmpty else {

            showMessage(
                title: "Missing information",
                message: "Please fill in the event details."
            )

            return
        }

        guard let capacity = Int(capacityField.text ?? ""),
              capacity > 1,
              capacity <= 1000 else {

            showMessage(
                title: "Invalid number",
                message: "Enter a participant limit between 2 and 1000."
            )

            return
        }

        guard datePicker.date > Date() else {

            showMessage(
                title: "Invalid date",
                message: "Please select a future date."
            )

            return
        }

        let event = HikingEvent(
            id: UUID(),
            name: name,
            peakName: peak,
            date: datePicker.date,
            meetingPoint: meeting,
            maxParticipants: capacity,
            participants: 1,
            notes: notesView.text ?? "",
            imageName: "hike",
            isJoined: false,
            isCreatedByMe: true
        )

        store.addEvent(event)

        let alert = UIAlertController(
            title: "Event published!",
            message: "Your hike is now available in Community.",
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "Continue",
                style: .default
            ) { [weak self] _ in
                self?.goBack()
            }
        )

        present(alert, animated: true)
    }
}
