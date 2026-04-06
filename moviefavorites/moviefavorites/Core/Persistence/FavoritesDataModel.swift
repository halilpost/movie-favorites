import Foundation
import CoreData

@objc(FavoriteList)
final class FavoriteList: NSManagedObject {
}

@objc(FavoriteMovie)
final class FavoriteMovie: NSManagedObject {
}

@objc(FavoriteListItem)
final class FavoriteListItem: NSManagedObject {
}

extension FavoriteList {
    @nonobjc static func fetchRequest() -> NSFetchRequest<FavoriteList> {
        NSFetchRequest<FavoriteList>(entityName: "FavoriteList")
    }

    @NSManaged var id: UUID
    @NSManaged var name: String
    @NSManaged var createdAt: Date
    @NSManaged var updatedAt: Date
    @NSManaged var items: Set<FavoriteListItem>
}

extension FavoriteMovie {
    @nonobjc static func fetchRequest() -> NSFetchRequest<FavoriteMovie> {
        NSFetchRequest<FavoriteMovie>(entityName: "FavoriteMovie")
    }

    @NSManaged var id: Int64
    @NSManaged var title: String
    @NSManaged var posterPath: String?
    @NSManaged var releaseDate: String?
    @NSManaged var rating: Double
    @NSManaged var overview: String?
    @NSManaged var createdAt: Date
    @NSManaged var listItems: Set<FavoriteListItem>
}

extension FavoriteListItem {
    @nonobjc static func fetchRequest() -> NSFetchRequest<FavoriteListItem> {
        NSFetchRequest<FavoriteListItem>(entityName: "FavoriteListItem")
    }

    @NSManaged var id: UUID
    @NSManaged var addedAt: Date
    @NSManaged var listID: UUID
    @NSManaged var movieID: Int64
    @NSManaged var list: FavoriteList
    @NSManaged var movie: FavoriteMovie
}

struct FavoritesDataModel {
    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let favoriteList = NSEntityDescription()
        favoriteList.name = "FavoriteList"
        favoriteList.managedObjectClassName = NSStringFromClass(FavoriteList.self)

        let favoriteMovie = NSEntityDescription()
        favoriteMovie.name = "FavoriteMovie"
        favoriteMovie.managedObjectClassName = NSStringFromClass(FavoriteMovie.self)

        let favoriteListItem = NSEntityDescription()
        favoriteListItem.name = "FavoriteListItem"
        favoriteListItem.managedObjectClassName = NSStringFromClass(FavoriteListItem.self)

        favoriteList.properties = [
            attribute(name: "id", type: .UUIDAttributeType, isOptional: false),
            attribute(name: "name", type: .stringAttributeType, isOptional: false),
            attribute(name: "createdAt", type: .dateAttributeType, isOptional: false),
            attribute(name: "updatedAt", type: .dateAttributeType, isOptional: false)
        ]

        favoriteMovie.properties = [
            attribute(name: "id", type: .integer64AttributeType, isOptional: false),
            attribute(name: "title", type: .stringAttributeType, isOptional: false),
            attribute(name: "posterPath", type: .stringAttributeType, isOptional: true),
            attribute(name: "releaseDate", type: .stringAttributeType, isOptional: true),
            attribute(name: "rating", type: .doubleAttributeType, isOptional: false),
            attribute(name: "overview", type: .stringAttributeType, isOptional: true),
            attribute(name: "createdAt", type: .dateAttributeType, isOptional: false)
        ]

        favoriteListItem.properties = [
            attribute(name: "id", type: .UUIDAttributeType, isOptional: false),
            attribute(name: "addedAt", type: .dateAttributeType, isOptional: false),
            attribute(name: "listID", type: .UUIDAttributeType, isOptional: false),
            attribute(name: "movieID", type: .integer64AttributeType, isOptional: false)
        ]

        let listToItems = NSRelationshipDescription()
        listToItems.name = "items"
        listToItems.destinationEntity = favoriteListItem
        listToItems.minCount = 0
        listToItems.maxCount = 0
        listToItems.deleteRule = .cascadeDeleteRule
        listToItems.isOptional = true
        listToItems.isOrdered = false

        let itemToList = NSRelationshipDescription()
        itemToList.name = "list"
        itemToList.destinationEntity = favoriteList
        itemToList.minCount = 1
        itemToList.maxCount = 1
        itemToList.deleteRule = .nullifyDeleteRule
        itemToList.isOptional = false

        listToItems.inverseRelationship = itemToList
        itemToList.inverseRelationship = listToItems

        let movieToItems = NSRelationshipDescription()
        movieToItems.name = "listItems"
        movieToItems.destinationEntity = favoriteListItem
        movieToItems.minCount = 0
        movieToItems.maxCount = 0
        movieToItems.deleteRule = .cascadeDeleteRule
        movieToItems.isOptional = true
        movieToItems.isOrdered = false

        let itemToMovie = NSRelationshipDescription()
        itemToMovie.name = "movie"
        itemToMovie.destinationEntity = favoriteMovie
        itemToMovie.minCount = 1
        itemToMovie.maxCount = 1
        itemToMovie.deleteRule = .nullifyDeleteRule
        itemToMovie.isOptional = false

        movieToItems.inverseRelationship = itemToMovie
        itemToMovie.inverseRelationship = movieToItems

        favoriteList.properties.append(listToItems)
        favoriteListItem.properties.append(itemToList)

        favoriteMovie.properties.append(movieToItems)
        favoriteListItem.properties.append(itemToMovie)

        favoriteList.uniquenessConstraints = [["id"]]
        favoriteMovie.uniquenessConstraints = [["id"]]
        favoriteListItem.uniquenessConstraints = [["listID", "movieID"]]

        model.entities = [favoriteList, favoriteMovie, favoriteListItem]
        return model
    }

    private static func attribute(name: String, type: NSAttributeType, isOptional: Bool) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = isOptional
        return attribute
    }
}
