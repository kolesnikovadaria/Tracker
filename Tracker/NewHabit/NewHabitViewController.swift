import UIKit

protocol NewHabitViewControllerDelegate: AnyObject {
    func didCreateTracker(_ tracker: Tracker)
}

final class NewHabitViewController: UIViewController {
    weak var delegate: NewHabitViewControllerDelegate?
    
    // MARK: - Data
    
    private let habitView = NewHabitView()
    private var selectedSchedule: [WeekDay] = []
    private var selectedEmoji: String?
    private var selectedColor: UIColor?
    
    // MARK: - Lifecycle
    override func loadView() {
        view = habitView
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Новая привычка"
        setupActionsAndDelegates()
    }
    
    // MARK: - Setup
    
    private func setupActionsAndDelegates() {
           habitView.nameTextField.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
           habitView.cancelButton.addTarget(self, action: #selector(didTapCancel), for: .touchUpInside)
           habitView.createButton.addTarget(self, action: #selector(didTapCreate), for: .touchUpInside)

           habitView.optionsTableView.dataSource = self
           habitView.optionsTableView.delegate = self

           habitView.collectionView.dataSource = self
           habitView.collectionView.delegate = self
       }

       private func updateCreateButtonState() {
           let hasName = !(habitView.nameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
           let isValid = hasName && !selectedSchedule.isEmpty && selectedEmoji != nil && selectedColor != nil

           habitView.createButton.isEnabled = isValid
           habitView.createButton.backgroundColor = isValid ? .label : .systemGray3
           habitView.createButton.setTitleColor(isValid ? .systemBackground : .white, for: .normal)
       }
    // MARK: - Actions
    
    @objc private func textFieldChanged() {
        if let text = habitView.nameTextField.text, text.count > 38 {
            habitView.nameTextField.text = String(text.prefix(38))
        }
        updateCreateButtonState()
    }
    
    @objc private func didTapCancel() {
        dismiss(animated: true)
    }
    
    @objc private func didTapCreate() {
        guard let name = habitView.nameTextField.text?.trimmingCharacters(in: .whitespaces),
              !name.isEmpty,
              let emoji = selectedEmoji,
              let color = selectedColor else { return }

        let newTracker = Tracker(
            id: UUID(),
            name: name,
            color: color,
            emoji: emoji,
            schedule: selectedSchedule
        )
        
        delegate?.didCreateTracker(newTracker)
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource & Delegate

extension NewHabitViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.backgroundColor = .secondarySystemBackground
        cell.accessoryType = .disclosureIndicator
        
        if indexPath.row == 0 {
            cell.textLabel?.text = "Категория"
        } else {
            cell.textLabel?.text = "Расписание"
            if selectedSchedule.count == WeekDay.allCases.count {
                cell.detailTextLabel?.text = "Каждый день"
            } else if !selectedSchedule.isEmpty {
                cell.detailTextLabel?.text = selectedSchedule.map { $0.shortName }.joined(separator: ", ")
            }
            cell.detailTextLabel?.textColor = .secondaryLabel
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 1 {
            let scheduleVC = ScheduleViewController(selectedDays: selectedSchedule)
            scheduleVC.delegate = self
            let navVC = UINavigationController(rootViewController: scheduleVC)
            present(navVC, animated: true)
        }
    }
}

// MARK: - ScheduleViewControllerDelegate

extension NewHabitViewController: ScheduleViewControllerDelegate {
    func didSelectSchedule(_ schedule: [WeekDay]) {
        selectedSchedule = schedule
        habitView.optionsTableView.reloadData()
        updateCreateButtonState()
    }
}
// MARK: - UICollectionViewDataSource & Delegate
extension NewHabitViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        2
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        section == 0 ? TrackerAppearance.emojis.count : TrackerAppearance.colors.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "OptionCell", for: indexPath)
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        cell.layer.cornerRadius = 16
        cell.layer.borderWidth = 0
        cell.backgroundColor = .clear
        if indexPath.section == 0 {
            let emoji = TrackerAppearance.emojis[indexPath.row]
            let label = UILabel(frame: cell.contentView.bounds)
            label.text = emoji
            label.font = .systemFont(ofSize: 32)
            label.textAlignment = .center
            cell.contentView.addSubview(label)
            if emoji == selectedEmoji {
                cell.backgroundColor = .systemGray5
            }
        } else {
            let color = TrackerAppearance.colors[indexPath.row]
            let colorView = UIView(frame: cell.contentView.bounds.insetBy(dx: 6, dy: 6))
            colorView.backgroundColor = color
            colorView.layer.cornerRadius = 8
            cell.contentView.addSubview(colorView)
            if color == selectedColor {
                cell.layer.borderWidth = 3
                cell.layer.borderColor = color.withAlphaComponent(0.3).cgColor
            }
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            selectedEmoji = TrackerAppearance.emojis[indexPath.row]
        } else {
            selectedColor = TrackerAppearance.colors[indexPath.row]
        }
        collectionView.reloadData()
        updateCreateButtonState()
    }
    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: TrackerCategoryHeaderView.identifier,
            for: indexPath
        ) as? TrackerCategoryHeaderView else {
            return UICollectionReusableView()
        }
        header.configure(with: indexPath.section == 0 ? "Emoji" : "Цвет")
        return header
    }
}
