import UIKit

final class TrackersViewController: UIViewController {

    // MARK: - View & Stores

    let trackersView = TrackersView()
    let trackerStore = TrackerStore()
    let trackerCategoryStore = TrackerCategoryStore()
    let trackerRecordStore = TrackerRecordStore()

    // MARK: - State

    var categories: [TrackerCategory] = []
    var completedTrackers: [TrackerRecord] = []
    var visibleCategories: [TrackerCategory] = []
    var currentDate: Date = Date()
    var searchText: String = ""

    // MARK: - Lifecycle

    override func loadView() {
        view = trackersView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupConnections()
        loadInitialData()
    }

    // MARK: - Setup

    private func setupNavigationBar() {
        title = "Трекеры"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        let addButton = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(didTapAddButton)
        )
        addButton.tintColor = .label
        navigationItem.leftBarButtonItem = addButton
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: trackersView.dateContainer)

        navigationItem.searchController = trackersView.searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setupConnections() {
        trackerStore.delegate = self
        trackerCategoryStore.delegate = self
        trackerRecordStore.delegate = self

        trackersView.collectionView.dataSource = self
        trackersView.collectionView.delegate = self
        trackersView.searchController.searchResultsUpdater = self
        trackersView.datePicker.addTarget(
            self,
            action: #selector(datePickerValueChanged(_:)),
            for: .valueChanged
        )
    }

    // MARK: - Data Management

    private func loadInitialData() {
        categories = trackerCategoryStore.categories
        completedTrackers = trackerRecordStore.records
        reloadVisibleCategories()
    }

    func reloadVisibleCategories() {
        let filterWeekday = Calendar.current.component(.weekday, from: currentDate)
        let filterText = searchText.lowercased()

        visibleCategories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                let matchesText = filterText.isEmpty || tracker.name.lowercased().contains(filterText)
                let matchesDate = tracker.schedule.contains { $0.rawValue == filterWeekday }
                return matchesText && matchesDate
            }
            return trackers.isEmpty ? nil : TrackerCategory(title: category.title, trackers: trackers)
        }

        let isEmpty = visibleCategories.isEmpty
        trackersView.placeholderImageView.isHidden = !isEmpty
        trackersView.placeholderLabel.isHidden = !isEmpty
        trackersView.collectionView.isHidden = isEmpty
        trackersView.collectionView.reloadData()
    }

    // MARK: - Actions

    @objc private func didTapAddButton() {
        let newHabitVC = NewHabitViewController()
        newHabitVC.delegate = self
        present(UINavigationController(rootViewController: newHabitVC), animated: true)
    }

    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        currentDate = sender.date
        trackersView.dateLabel.text = trackersView.dateFormatter.string(from: sender.date)
        reloadVisibleCategories()
    }
}
