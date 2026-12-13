import UIKit

final class TabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
        setupAppearance()
    }

    private func setupTabs() {
        // 1. Вкладка «Трекеры» (оборачиваем в UINavigationController)
        let trackersViewController = TrackersViewController()
        let trackersNavigationController = UINavigationController(rootViewController: trackersViewController)
        trackersNavigationController.tabBarItem = UITabBarItem(
            title: "Трекеры",
            image: UIImage(named: "tabBarTracker"), // Замени на свою иконку из Assets, если добавила их
            selectedImage: nil
        )

        // 2. Вкладка «Статистика»
        let statisticsViewController = StatisticsViewController()
        statisticsViewController.tabBarItem = UITabBarItem(
            title: "Статистика",
            image: UIImage(named: "tabBarRabbit"), // Замени на свою иконку из Assets, если добавила их
            selectedImage: nil
        )

        viewControllers = [trackersNavigationController, statisticsViewController]
    }

    private func setupAppearance() {
        // Настройка верхней границы (разделителя) над TabBar по макету
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemBackground
        appearance.shadowColor = .opaqueSeparator // Тонкая серая линия сверху

        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }
}

