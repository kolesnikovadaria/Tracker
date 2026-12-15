import UIKit

final class TrackersViewController: UIViewController {

    // MARK: - Properties

    var categories: [TrackerCategory] = []
    var completedTrackers: [TrackerRecord] = []

    private var visibleCategories: [TrackerCategory] = []
    private var currentDate: Date = Date()
    private var searchText: String = ""
    


    // MARK: - UI Elements
    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yy"
        return formatter
    }()
    
    private lazy var dateLabel: UILabel = {
        let label = UILabel()
        label.backgroundColor = .secondarySystemBackground
        label.textColor = .label
        label.font = .systemFont(ofSize: 17)
        label.textAlignment = .center
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.text = dateFormatter.string(from: currentDate)
        label.isUserInteractionEnabled = false
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
        private lazy var datePicker: UIDatePicker = {
            let picker = UIDatePicker()
            picker.datePickerMode = .date
            picker.preferredDatePickerStyle = .compact
            picker.locale = Locale(identifier: "ru_RU")
            //picker.alpha = 0.011 // Делаем невидимым, но оставляем кликабельным
            picker.translatesAutoresizingMaskIntoConstraints = false
            picker.addTarget(self, action: #selector(datePickerValueChanged(_:)), for: .valueChanged)
            return picker
        }()

    private lazy var searchController: UISearchController = {
        let search = UISearchController(searchResultsController: nil)
        search.obscuresBackgroundDuringPresentation = false
        search.searchBar.placeholder = "Поиск"
        search.searchBar.setValue("Отменить", forKey: "cancelButtonText")
        search.searchResultsUpdater = self
        return search
    }()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 16, right: 16)
        layout.minimumInteritemSpacing = 9
        layout.minimumLineSpacing = 0
        layout.headerReferenceSize = CGSize(width: view.bounds.width, height: 46)

        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.backgroundColor = .clear
        collection.alwaysBounceVertical = true
        collection.translatesAutoresizingMaskIntoConstraints = false
        collection.dataSource = self
        collection.delegate = self
        collection.register(
            TrackerCollectionViewCell.self,
            forCellWithReuseIdentifier: TrackerCollectionViewCell.identifier
        )
        collection.register(
            TrackerCategoryHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerCategoryHeaderView.identifier
        )
        return collection
    }()

    private let placeholderImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "trackerStar") ?? UIImage(systemName: "star.slash")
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
        setupUI()
        reloadVisibleCategories()
    }

    // MARK: - Setup UI

    private func setupNavigationBar() {
        title = "Трекеры"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        let addButton = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(didTapAddButton))
        addButton.tintColor = .label
        navigationItem.leftBarButtonItem = addButton
        
        let dateContainer = UIView()
               dateContainer.addSubview(datePicker)
               dateContainer.addSubview(dateLabel)
               NSLayoutConstraint.activate([
                   dateContainer.widthAnchor.constraint(equalToConstant: 77),
                   dateContainer.heightAnchor.constraint(equalToConstant: 34),
                   datePicker.topAnchor.constraint(equalTo: dateContainer.topAnchor),
                   datePicker.bottomAnchor.constraint(equalTo: dateContainer.bottomAnchor),
                   datePicker.leadingAnchor.constraint(equalTo: dateContainer.leadingAnchor),
                   datePicker.trailingAnchor.constraint(equalTo: dateContainer.trailingAnchor),
                   dateLabel.topAnchor.constraint(equalTo: dateContainer.topAnchor),
                   dateLabel.bottomAnchor.constraint(equalTo: dateContainer.bottomAnchor),
                   dateLabel.leadingAnchor.constraint(equalTo: dateContainer.leadingAnchor),
                   dateLabel.trailingAnchor.constraint(equalTo: dateContainer.trailingAnchor)
               ])
               navigationItem.rightBarButtonItem = UIBarButtonItem(customView: dateContainer)

               navigationItem.searchController = searchController
               navigationItem.hidesSearchBarWhenScrolling = false
           }

    private func setupUI() {
        view.addSubview(collectionView)
        view.addSubview(placeholderImageView)
        view.addSubview(placeholderLabel)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            placeholderImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            placeholderImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            placeholderImageView.widthAnchor.constraint(equalToConstant: 80),
            placeholderImageView.heightAnchor.constraint(equalToConstant: 80),

            placeholderLabel.topAnchor.constraint(equalTo: placeholderImageView.bottomAnchor, constant: 8),
            placeholderLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            placeholderLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    // MARK: - Data Management

    private func reloadVisibleCategories() {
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
        placeholderImageView.isHidden = !isEmpty
        placeholderLabel.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
        collectionView.reloadData()
    }

    // MARK: - Actions

    @objc private func didTapAddButton() {
        let newHabitVC = NewHabitViewController()
        newHabitVC.delegate = self
        present(UINavigationController(rootViewController: newHabitVC), animated: true)
    }

    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        currentDate = sender.date
        dateLabel.text = dateFormatter.string(from: sender.date)
        reloadVisibleCategories()
    }
}

// MARK: - UICollectionViewDataSource

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCollectionViewCell.identifier,
            for: indexPath
        ) as? TrackerCollectionViewCell else {
            return UICollectionViewCell()
        }

        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        let isCompletedToday = completedTrackers.contains {
            $0.trackerId == tracker.id && Calendar.current.isDate($0.date, inSameDayAs: currentDate)
        }
        let completedDays = completedTrackers.filter { $0.trackerId == tracker.id }.count
        let isFutureDate = Calendar.current.compare(currentDate, to: Date(), toGranularity: .day) == .orderedDescending

        cell.delegate = self
        cell.configure(
            with: tracker,
            isCompletedToday: isCompletedToday,
            completedDays: completedDays,
            isFutureDate: isFutureDate
        )
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                  ofKind: kind,
                  withReuseIdentifier: TrackerCategoryHeaderView.identifier,
                  for: indexPath
              ) as? TrackerCategoryHeaderView else {
            return UICollectionReusableView()
        }

        header.configure(with: visibleCategories[indexPath.section].title)
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let availableWidth = collectionView.frame.width - 16 - 16 - 9
        return CGSize(width: availableWidth / 2, height: 148)
    }
}

// MARK: - TrackerCollectionViewCellDelegate

extension TrackersViewController: TrackerCollectionViewCellDelegate {
    func didTapCompleteButton(in cell: TrackerCollectionViewCell, with trackerId: UUID) {
        if let index = completedTrackers.firstIndex(where: {
            $0.trackerId == trackerId && Calendar.current.isDate($0.date, inSameDayAs: currentDate)
        }) {
            completedTrackers.remove(at: index)
        } else {
            completedTrackers.append(TrackerRecord(trackerId: trackerId, date: currentDate))
        }
        collectionView.reloadData()
    }
}

// MARK: - NewHabitViewControllerDelegate

extension TrackersViewController: NewHabitViewControllerDelegate {
    func didCreateTracker(_ tracker: Tracker) {
        if let firstCategory = categories.first {
            let updated = TrackerCategory(title: firstCategory.title, trackers: firstCategory.trackers + [tracker])
            categories = [updated] + categories.dropFirst()
            } else {
            categories = [TrackerCategory(title: "", trackers: [tracker])]
            }
            reloadVisibleCategories()
            }
            }
            // MARK: - UISearchResultsUpdating
            extension TrackersViewController: UISearchResultsUpdating {
            func updateSearchResults(for searchController: UISearchController) {
            searchText = searchController.searchBar.text ?? ""
            reloadVisibleCategories()
            }
            }
