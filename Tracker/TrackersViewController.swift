//import UIKit
//
//final class TrackersViewController: UIViewController {
//
//    // MARK: - UI Elements
//
//    private lazy var datePicker: UIDatePicker = {
//        let picker = UIDatePicker()
//        picker.datePickerMode = .date
//        picker.preferredDatePickerStyle = .compact
//        picker.locale = Locale(identifier: "ru_RU")
//        picker.addTarget(self, action: #selector(datePickerValueChanged(_:)), for: .valueChanged)
//        return picker
//    }()
//    
//    
//
//    private lazy var searchController: UISearchController = {
//        let search = UISearchController(searchResultsController: nil)
//        search.obscuresBackgroundDuringPresentation = false
//        search.searchBar.placeholder = "Поиск"
//        search.searchBar.setValue("Отменить", forKey: "cancelButtonText")
//        search.searchResultsUpdater = self
//        return search
//    }()
//
//    private let placeholderImageView: UIImageView = {
//        let imageView = UIImageView()
//        imageView.image = UIImage(named: "trackerStar")
//        imageView.contentMode = .scaleAspectFit
//        imageView.translatesAutoresizingMaskIntoConstraints = false
//        return imageView
//    }()
//
//    private let placeholderLabel: UILabel = {
//        let label = UILabel()
//        label.text = "Что будем отслеживать?"
//        label.font = .systemFont(ofSize: 12, weight: .medium)
//        label.textColor = .label
//        label.textAlignment = .center
//        label.translatesAutoresizingMaskIntoConstraints = false
//        return label
//    }()
//
//    // MARK: - Lifecycle
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .systemBackground
//        setupNavigationBar()
//        setupPlaceholder()
//    }
//
//    // MARK: - Setup UI
//
//    private func setupNavigationBar() {
//        title = "Трекеры"
//        navigationController?.navigationBar.prefersLargeTitles = true
//        navigationItem.largeTitleDisplayMode = .always
//
//        // Кнопка "+" слева
//        let addButton = UIBarButtonItem(
//            barButtonSystemItem: .add,
//            target: self,
//            action: #selector(didTapAddButton)
//        )
//        addButton.tintColor = .label
//        navigationItem.leftBarButtonItem = addButton
//
//        // Выбор даты справа
//        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
//
//        // Строка поиска
//        navigationItem.searchController = searchController
//        navigationItem.hidesSearchBarWhenScrolling = false
//    }
//
//    private func setupPlaceholder() {
//        view.addSubview(placeholderImageView)
//        view.addSubview(placeholderLabel)
//
//        NSLayoutConstraint.activate([
//            placeholderImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            placeholderImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
//            placeholderImageView.widthAnchor.constraint(equalToConstant: 80),
//            placeholderImageView.heightAnchor.constraint(equalToConstant: 80),
//
//            placeholderLabel.topAnchor.constraint(equalTo: placeholderImageView.bottomAnchor, constant: 8),
//            placeholderLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
//            placeholderLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
//        ])
//    }
//
//    // MARK: - Actions
//
//    @objc private func didTapAddButton() {
//        print("Нажата кнопка +")
//    }
//
//    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
//        let selectedDate = sender.date
//        print("Выбрана дата: \(selectedDate)")
//    }
//}
//
//// MARK: - UISearchResultsUpdating
//
//extension TrackersViewController: UISearchResultsUpdating {
//    func updateSearchResults(for searchController: UISearchController) {
//        guard let text = searchController.searchBar.text else { return }
//        print("Текст поиска: \(text)")
//    }
//}
//
import UIKit

final class TrackersViewController: UIViewController {

    // MARK: - Properties

    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yy"
        return formatter
    }()

    // MARK: - UI Elements

    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.locale = Locale(identifier: "ru_RU")
        picker.alpha = 0.011 // Делаем невидимым, но оставляем кликабельным
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.addTarget(self, action: #selector(datePickerValueChanged(_:)), for: .valueChanged)
        return picker
    }()

    private lazy var dateLabel: UILabel = {
        let label = UILabel()
        label.backgroundColor = UIColor(red: 240/255, green: 240/255, blue: 240/255, alpha: 1) // #F0F0F0
        label.textColor = .black
        label.font = .systemFont(ofSize: 17, weight: .regular)
        label.textAlignment = .center
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.text = dateFormatter.string(from: Date())
        label.isUserInteractionEnabled = false // Пропускаем клики сквозь лейбл в datePicker
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var searchController: UISearchController = {
        let search = UISearchController(searchResultsController: nil)
        search.obscuresBackgroundDuringPresentation = false
        search.searchBar.placeholder = "Поиск"
        search.searchBar.setValue("Отменить", forKey: "cancelButtonText")
        search.searchResultsUpdater = self
        return search
    }()

    private let placeholderImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "trackerStar")
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let placeholderLabel: UILabel = {
        let label = UILabel()
        label.text = "Что будем отслеживать?"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupNavigationBar()
        setupPlaceholder()
    }

    // MARK: - Setup UI

    private func setupNavigationBar() {
        title = "Трекеры"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        // Кнопка "+" слева
        let addButton = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(didTapAddButton)
        )
        addButton.tintColor = .label
        navigationItem.leftBarButtonItem = addButton

        // Выбор даты справа
        setupDatePicker()

        // Строка поиска
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setupDatePicker() {
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false

        containerView.addSubview(datePicker)
        containerView.addSubview(dateLabel)

        NSLayoutConstraint.activate([
            containerView.widthAnchor.constraint(equalToConstant: 77),
            containerView.heightAnchor.constraint(equalToConstant: 34),

            datePicker.topAnchor.constraint(equalTo: containerView.topAnchor),
            datePicker.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            datePicker.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            datePicker.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),

            dateLabel.topAnchor.constraint(equalTo: containerView.topAnchor),
            dateLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            dateLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            dateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])

        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: containerView)
    }

    private func setupPlaceholder() {
        view.addSubview(placeholderImageView)
        view.addSubview(placeholderLabel)

        NSLayoutConstraint.activate([
            placeholderImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            placeholderImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            placeholderImageView.widthAnchor.constraint(equalToConstant: 80),
            placeholderImageView.heightAnchor.constraint(equalToConstant: 80),

            placeholderLabel.topAnchor.constraint(equalTo: placeholderImageView.bottomAnchor, constant: 8),
            placeholderLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            placeholderLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    // MARK: - Actions

    @objc private func didTapAddButton() {
        print("Нажата кнопка +")
    }

    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        dateLabel.text = dateFormatter.string(from: sender.date)
        print("Выбрана дата: \(sender.date)")
    }
}

// MARK: - UISearchResultsUpdating

extension TrackersViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let text = searchController.searchBar.text else { return }
        print("Текст поиска: \(text)")
    }
}
