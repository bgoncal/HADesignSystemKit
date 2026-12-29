@testable import HADesignSystemKit
import Testing

struct HALocationTests {
    @Test func aPlaceIsMovedToTenCentimetresAndKeepsItsRadius() {
        let home = HALocation(latitude: 52, longitude: 4, radius: 150)
        #expect(
            home.moved(toLatitude: 52.123_456_789, longitude: -4.987_654_321)
                == HALocation(latitude: 52.123_457, longitude: -4.987_654, radius: 150)
        )
    }

    @Test(arguments: [
        HALocation(latitude: nil, longitude: 4), HALocation(latitude: 52, longitude: nil),
        HALocation(latitude: 91, longitude: 4), HALocation(latitude: 52, longitude: -181),
    ])
    func aPlaceThatIsNowhereIsOnNoMap(place: HALocation) {
        #expect(place.coordinate == nil)
    }

    @Test func aPlaceIsOnTheMapWhereItIs() throws {
        let coordinate = try #require(HALocation(latitude: -90, longitude: 180).coordinate)
        #expect(coordinate.latitude == -90)
        #expect(coordinate.longitude == 180)
    }
}
