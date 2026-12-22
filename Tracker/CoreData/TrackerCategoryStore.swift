import Foundation
import CoreData

protocol TrackerCategoryStoreDelegate: AnyObject {
    func didUpdateCategories()
}

final class TrackerCategoryStore: NSObject {
    weak var delegate: TrackerCategoryStoreDelegate?

    private let context: NSManagedObjectContext
    private let trackerStore: TrackerStore

    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCategoryCoreData> = {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]

        let controller = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        controller.delegate = self
        try? controller.performFetch()
        return controller
    }()

    init(
        context: NSManagedObjectContext = CoreDataManager.shared.viewContext,
        trackerStore: TrackerStore = TrackerStore()
    ) {
        self.context = context
        self.trackerStore = trackerStore
        super.init()
        _ = fetchedResultsController
    }

    var categories: [TrackerCategory] {
        guard let objects = fetchedResultsController.fetchedObjects else { return [] }

        return objects.compactMap { categoryCoreData in
            guard let title = categoryCoreData.title else { return nil }
            let trackersSet = categoryCoreData.trackers as? Set<TrackerCoreData> ?? []
            let trackers = trackersSet.compactMap { trackerStore.tracker(from: $0) }
            return TrackerCategory(title: title, trackers: trackers)
        }
    }


    func fetchOrCreateCategory(with title: String) throws -> TrackerCategoryCoreData {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "title == %@", title)

        if let existingCategory = try context.fetch(request).first {
            return existingCategory
        }

        let newCategory = TrackerCategoryCoreData(context: context)
        newCategory.title = title
        try context.save()
        return newCategory
    }
}

// MARK: - NSFetchedResultsControllerDelegate

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.didUpdateCategories()
    }
}

