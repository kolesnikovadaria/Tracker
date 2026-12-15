import UIKit

protocol NewHabitViewControllerDelegate: AnyObject {
    
    func didCreateTracker(_ tracker: Tracker)
}

final class NewHabitViewController: UIViewController {
    

    weak var delegate: NewHabitViewControllerDelegate?

    // MARK: - Data

    private var selectedSchedule: [WeekDay] = []

    // MARK: - UI Elements

    private lazy var nameTextField: UITextField = {
        let field = UITextField()
        field.placeholder = "Введите название трекера"
        field.backgroundColor = .secondarySystemBackground
        field.layer.cornerRadius = 16
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        field.leftViewMode = .always
        field.clearButtonMode = .whileEditing
        field.translatesAutoresizingMaskIntoConstraints = false
        field.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        return field
    }()

    private lazy var optionsTableView: UITableView = {
        let table = UITableView()
        table.layer.cornerRadius = 16
        table.isScrollEnabled = false
        table.rowHeight = 75
        table.dataSource = self
        table.delegate = self
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()

    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Отменить", for: .normal)
        button.setTitleColor(.systemRed, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemRed.cgColor
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapCancel), for: .touchUpInside)
        return button
    }()

    private lazy var createButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Создать", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .systemGray3
        button.layer.cornerRadius = 16
        button.isEnabled = false
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapCreate), for: .touchUpInside)
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Новая привычка"
        setupUI()
    }

    // MARK: - Setup UI

    private func setupUI() {
        view.addSubview(nameTextField)
        view.addSubview(optionsTableView)

        let buttonsStack = UIStackView(arrangedSubviews: [cancelButton, createButton])
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 8
        buttonsStack.distribution = .fillEqually
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(buttonsStack)

        NSLayoutConstraint.activate([
            nameTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            nameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 75),

            optionsTableView.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 24),
            optionsTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            optionsTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            optionsTableView.heightAnchor.constraint(equalToConstant: 150),

            buttonsStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonsStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buttonsStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonsStack.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    private func updateCreateButtonState() {
        let hasName = !(nameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isValid = hasName && !selectedSchedule.isEmpty

        createButton.isEnabled = isValid
        createButton.backgroundColor = isValid ? .label : .systemGray3
        createButton.setTitleColor(isValid ? .systemBackground : .white, for: .normal)
    }

    // MARK: - Actions

    @objc private func textFieldChanged() {
        if let text = nameTextField.text, text.count > 38 {
            nameTextField.text = String(text.prefix(38))
        }
        updateCreateButtonState()
    }

    @objc private func didTapCancel() {
        dismiss(animated: true)
    }

    @objc private func didTapCreate() {
        print("1. Нажата кнопка Создать, delegate = \(String(describing: delegate))")
        guard let name = nameTextField.text?.trimmingCharacters(in: .whitespaces),
              !name.isEmpty else { return }

        let newTracker = Tracker(
            id: UUID(),
            name: name,
            color: UIColor(red: 51/255, green: 207/255, blue: 105/255, alpha: 1),
            emoji: "❤️",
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
        optionsTableView.reloadData()
        updateCreateButtonState()
    }
}
