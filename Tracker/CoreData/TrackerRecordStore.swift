import CoreData

protocol TrackerRecordStoreDelegate: AnyObject {
    func didUpdateRecords()
}

final class TrackerRecordStore: NSObject {
    weak var delegate: TrackerRecordStoreDelegate?

    private let context: NSManagedObjectContext

    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerRecordCoreData> = {
        let request = NSFetchRequest<TrackerRecordCoreData>(entityName: "TrackerRecordCoreData")
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]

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
            assertionFailure("Ошибка загрузки TrackerRecordCoreData: \(error)")
        }

        return controller
    }()

    init(context: NSManagedObjectContext = CoreDataManager.shared.viewContext) {
        self.context = context
        super.init()
        _ = fetchedResultsController
    }

    var records: [TrackerRecord] {
        guard let objects = fetchedResultsController.fetchedObjects else { return [] }
        return objects.compactMap { recordCoreData in
            guard let trackerId = recordCoreData.trackerID,
                  let date = recordCoreData.date else { return nil }
            return TrackerRecord(trackerId: trackerId, date: date)
        }
    }

    func addRecord(_ record: TrackerRecord) throws {
        let recordCoreData = TrackerRecordCoreData(context: context)
        recordCoreData.trackerID = record.trackerId
        recordCoreData.date = record.date
        try context.save()
    }

    func deleteRecord(_ record: TrackerRecord) throws {
        let objects = fetchedResultsController.fetchedObjects ?? []

        for recordCoreData in objects {
            if recordCoreData.trackerID == record.trackerId,
               let date = recordCoreData.date,
               Calendar.current.isDate(date, inSameDayAs: record.date) {
                context.delete(recordCoreData)
                try context.save()
                return
            }
        }
    }
}

// MARK: - NSFetchedResultsControllerDelegate

extension TrackerRecordStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.didUpdateRecords()
    }
}

