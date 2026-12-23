import UIKit
import CoreData

protocol TrackerStoreDelegate: AnyObject {
    func didUpdateTrackers()
}

final class TrackerStore: NSObject {
    weak var delegate: TrackerStoreDelegate?

    private let context: NSManagedObjectContext

    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCoreData> = {
        let request = NSFetchRequest<TrackerCoreData>(entityName: "TrackerCoreData")
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]

        let controller = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        controller.delegate = self

        do {
            try controller.performFetch()
        } catch {
            assertionFailure("Ошибка загрузки TrackerCoreData: \(error)")
        }

        return controller
    }()

    init(context: NSManagedObjectContext = CoreDataManager.shared.viewContext) {
        self.context = context
        super.init()
        _ = fetchedResultsController
    }

    var trackers: [Tracker] {
        guard let objects = fetchedResultsController.fetchedObjects else { return [] }
        return objects.compactMap { tracker(from: $0) }
    }

    func addNewTracker(_ tracker: Tracker, to category: TrackerCategoryCoreData) throws {
        let trackerCoreData = TrackerCoreData(context: context)
        trackerCoreData.trackerID = tracker.id
        trackerCoreData.name = tracker.name
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.colorHex = tracker.color.hexString
        trackerCoreData.schedule = tracker.schedule.map { String($0.rawValue) }.joined(separator: ",")
        trackerCoreData.category = category
        category.addToTrackers(trackerCoreData)

        try context.save()
    }

    func tracker(from coreData: TrackerCoreData) -> Tracker? {
        guard
            let id = coreData.trackerID,
            let name = coreData.name,
            let emoji = coreData.emoji,
            let colorHex = coreData.colorHex,
            let color = UIColor(hex: colorHex),
            let scheduleString = coreData.schedule
        else {
            return nil
        }

        let schedule = scheduleString
            .split(separator: ",")
            .compactMap { Int($0) }
            .compactMap { WeekDay(rawValue: $0) }

        return Tracker(
            id: id,
            name: name,
            color: color,
            emoji: emoji,
            schedule: schedule
        )
    }
}

// MARK: - NSFetchedResultsControllerDelegate

extension TrackerStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.didUpdateTrackers()
    }
}

