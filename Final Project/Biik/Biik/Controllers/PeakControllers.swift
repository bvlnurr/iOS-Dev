//
//  PeakControllers.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import UIKit

protocol AchievementDelegate: AnyObject {
    func didSubmitAchievement(
        _ achievement: Achievement
    )
}

final class PeakDetailsViewController: UIViewController {

    @IBOutlet weak var photoImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var elevationLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var medalLabel: UILabel!
    @IBOutlet weak var logButton: UIButton!

    var peak: Peak?

    private let store = BiikStore.shared

    override func viewDidLoad() {
        super.viewDidLoad()

        nameLabel.numberOfLines = 0
        descriptionLabel.numberOfLines = 0

        displayPeak()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        updateMedal()
    }

    private func displayPeak() {

        guard let peak = peak else {
            return
        }

        nameLabel.text = peak.name
        locationLabel.text = peak.location
        elevationLabel.text = peak.elevation

        photoImageView.image = BiikAppearance.peakImage(peak)

        photoImageView.tintColor = BiikAppearance.sage

        photoImageView.contentMode = peak.imageName == nil
            ? .scaleAspectFit
            : .scaleAspectFill

        descriptionLabel.text = """
        Discover the beauty of Kazakhstan's mountains and add a new summit to your collection.

        Coordinates: \(String(format: "%.4f", peak.lat)), \(String(format: "%.4f", peak.lon))

        © OpenStreetMap contributors
        openstreetmap.org/copyright
        """

        updateMedal()
    }

    private func updateMedal() {
        guard let peak = peak else {
            return
        }

        let climbed = store.climbedPeakIDs.contains(
            peak.id
        )

        medalLabel.text = climbed
            ? "Summit medal earned!"
            : "Summit medal"
    }

    @IBAction func backTapped(_ sender: UIButton) {
        goBack()
    }

    @IBAction func logTapped(_ sender: UIButton) {

        guard let peak = peak else {
            return
        }

        guard let controller = storyboard?
            .instantiateViewController(
                withIdentifier: "LogAscent"
            ) as? LogAscentViewController else {
            return
        }

        controller.peak = peak
        controller.delegate = self

        controller.hidesBottomBarWhenPushed = true

        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }
}

extension PeakDetailsViewController: AchievementDelegate {

    func didSubmitAchievement(
        _ achievement: Achievement
    ) {
        store.addAchievement(achievement)

        updateMedal()
    }
}

final class LogAscentViewController: BiikFormController {

    @IBOutlet weak var peakField: UITextField!
    @IBOutlet weak var dateField: UITextField!
    @IBOutlet weak var notesView: UITextView!

    @IBOutlet weak var photoButton: UIButton!

    var peak: Peak?

    weak var delegate: AchievementDelegate?

    private var selectedPhoto: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()

        peakField.text = peak?.name
        peakField.isUserInteractionEnabled = false

        notesView.text = ""

        configureDateField(
            dateField,
            includeTime: false
        )

        addDoneToolbar(to: notesView)
    }

    @IBAction func cancelTapped(_ sender: UIButton) {
        goBack()
    }

    @IBAction func addPhotoTapped(_ sender: UIButton) {

        guard UIImagePickerController
            .isSourceTypeAvailable(.photoLibrary) else {

            showMessage(
                title: "Photo unavailable",
                message: "Photo library is not available."
            )

            return
        }

        let picker = UIImagePickerController()

        picker.sourceType = .photoLibrary
        picker.delegate = self
        picker.allowsEditing = false

        present(picker, animated: true)
    }

    @IBAction func submitTapped(_ sender: UIButton) {

        view.endEditing(true)

        guard let peak = peak else {
            return
        }

        guard !(dateField.text ?? "").isEmpty else {

            showMessage(
                title: "Missing date",
                message: "Please select your ascent date."
            )

            return
        }

        guard datePicker.date <= Date() else {
            showMessage(
                title: "Invalid date",
                message: "Please choose a date that is not in the future."
            )
            return
        }

        let photoFile: String?

        do {
            photoFile = try savePhoto()
        } catch {
            showMessage(
                title: "Photo error",
                message: "Unable to save the selected photo."
            )
            return
        }

        let achievement = Achievement(
            id: UUID(),
            peakID: peak.id,
            peakName: peak.name,
            date: datePicker.date,
            notes: notesView.text ?? "",
            photoFile: photoFile
        )

        guard let delegate = delegate else {
            showMessage(
                title: "Error",
                message: "Unable to submit achievement."
            )
            return
        }

        delegate.didSubmitAchievement(achievement)

        let alert = UIAlertController(
            title: "Congratulations!",
            message: "Your ascent has been saved.",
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

    private func savePhoto() throws -> String? {

        guard let selectedPhoto = selectedPhoto else {
            return nil
        }

        guard let data = selectedPhoto.jpegData(
            compressionQuality: 0.7
        ) else {
            return nil
        }

        let directory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        let fileName = UUID().uuidString + ".jpg"

        let url = directory.appendingPathComponent(
            fileName
        )

        try data.write(to: url)

        return fileName
    }
}

extension LogAscentViewController:
    UIImagePickerControllerDelegate,
    UINavigationControllerDelegate {

    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info:
        [UIImagePickerController.InfoKey: Any]
    ) {

        selectedPhoto = info[.originalImage] as? UIImage

        if let selectedPhoto = selectedPhoto {

            let thumbnail = selectedPhoto.preparingThumbnail(
                of: CGSize(width: 155, height: 95)
            )

            if var configuration = photoButton.configuration {

                configuration.image = thumbnail
                    ?? UIImage(systemName: "checkmark.circle")

                configuration.title = "Photo added"
                configuration.imagePlacement = .top

                photoButton.configuration = configuration

            } else {
                photoButton.setImage(
                    thumbnail,
                    for: .normal
                )

                photoButton.setTitle(
                    "Photo added",
                    for: .normal
                )
            }
        }

        picker.dismiss(animated: true)
    }

    func imagePickerControllerDidCancel(
        _ picker: UIImagePickerController
    ) {
        picker.dismiss(animated: true)
    }
}
