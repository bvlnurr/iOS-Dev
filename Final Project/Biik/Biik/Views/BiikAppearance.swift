//
//  BiikAppearance.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import UIKit

enum BiikAppearance {

    static let green = UIColor(
        red: 36.0 / 255,
        green: 61.0 / 255,
        blue: 48.0 / 255,
        alpha: 1
    )

    static let beige = UIColor(
        red: 237.0 / 255,
        green: 221.0 / 255,
        blue: 204.0 / 255,
        alpha: 1
    )

    static let sage = UIColor(
        red: 129.0 / 255,
        green: 150.0 / 255,
        blue: 113.0 / 255,
        alpha: 1
    )

    static let gold = UIColor(
        red: 195.0 / 255,
        green: 164.0 / 255,
        blue: 119.0 / 255,
        alpha: 1
    )

    static func peakImage(_ peak: Peak) -> UIImage? {
        if let name = peak.imageName,
           let image = UIImage(named: name) {
            return image
        }

        return UIImage(systemName: "mountain.2")
    }

    static func setTitle(
        _ title: String,
        for button: UIButton
    ) {
        if var configuration = button.configuration {
            configuration.title = title
            button.configuration = configuration
        } else {
            button.setTitle(title, for: .normal)
        }
    }

    static func filterButton(
        _ button: UIButton,
        selected: Bool
    ) {

        let title = button.configuration?.title
            ?? button.title(for: .normal)
            ?? ""

        var configuration = UIButton.Configuration.plain()

        configuration.title = title
        configuration.cornerStyle = .capsule

        configuration.baseForegroundColor = selected
            ? .white
            : green

        configuration.background.backgroundColor = selected
            ? green
            : .clear

        configuration.background.strokeColor = green
        configuration.background.strokeWidth = selected ? 0 : 1

        button.backgroundColor = .clear
        button.configuration = configuration
    }

    static func dateText(
        _ date: Date,
        includeTime: Bool = false
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")

        formatter.dateFormat = includeTime
            ? "MMM d · HH:mm"
            : "MMM d, yyyy"

        return formatter.string(from: date)
    }
}

extension UIViewController {

    func showMessage(
        title: String,
        message: String
    ) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )

        present(alert, animated: true)
    }

    func goBack() {
        navigationController?.popViewController(
            animated: true
        )
    }
}

class BiikFormController: UIViewController {

    @IBOutlet weak var formScroll: UIScrollView!

    let datePicker = UIDatePicker()

    private weak var selectedDateField: UITextField?
    private var includeTime = false

    private lazy var doneToolbar: UIToolbar = {

        let toolbar = UIToolbar()
        toolbar.sizeToFit()

        toolbar.items = [
            UIBarButtonItem(
                barButtonSystemItem: .flexibleSpace,
                target: nil,
                action: nil
            ),
            UIBarButtonItem(
                barButtonSystemItem: .done,
                target: self,
                action: #selector(closeKeyboard)
            )
        ]

        return toolbar
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        formScroll.keyboardDismissMode = .interactive

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardChanged(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    func configureDateField(
        _ field: UITextField,
        includeTime: Bool
    ) {
        selectedDateField = field
        self.includeTime = includeTime

        datePicker.datePickerMode = includeTime
            ? .dateAndTime
            : .date

        datePicker.preferredDatePickerStyle = .wheels
        datePicker.tintColor = BiikAppearance.green

        if includeTime {
            datePicker.minimumDate = Date()

            datePicker.date = Date().addingTimeInterval(
                60 * 60
            )
        } else {
            datePicker.maximumDate = Date()
        }

        datePicker.addTarget(
            self,
            action: #selector(dateChanged),
            for: .valueChanged
        )

        field.inputView = datePicker
        field.inputAccessoryView = doneToolbar

        field.addTarget(
            self,
            action: #selector(dateChanged),
            for: .editingDidBegin
        )
    }

    func addDoneToolbar(to field: UITextField) {
        field.inputAccessoryView = doneToolbar
    }

    func addDoneToolbar(to textView: UITextView) {
        textView.inputAccessoryView = doneToolbar
    }

    @objc private func dateChanged() {
        selectedDateField?.text = BiikAppearance.dateText(
            datePicker.date,
            includeTime: includeTime
        )
    }

    @objc private func closeKeyboard() {
        view.endEditing(true)
    }

    @objc private func keyboardChanged(
        _ notification: Notification
    ) {
        guard let frame = notification.userInfo?[
            UIResponder.keyboardFrameEndUserInfoKey
        ] as? CGRect else {
            return
        }

        guard let window = view.window else {
            return
        }

        let keyboardFrame = window.convert(
            frame,
            from: window.screen.coordinateSpace
        )

        let scrollFrame = formScroll.convert(
            formScroll.bounds,
            to: window
        )

        let overlap = scrollFrame.intersection(
            keyboardFrame
        )

        let height = overlap.isNull ? 0 : overlap.height

        formScroll.contentInset.bottom = height
        formScroll.verticalScrollIndicatorInsets.bottom = height
    }
}
