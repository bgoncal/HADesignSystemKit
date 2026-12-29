import Foundation

/// A place a form asks for: where it is and, for a field that wants one, how far around it counts.
/// A number is missing while its field is empty.
public struct HALocation: Equatable, Sendable {
    public var latitude: Double?
    public var longitude: Double?
    /// In metres.
    public var radius: Double?

    public init(latitude: Double?, longitude: Double?, radius: Double? = nil) {
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
    }

    /// Where it is on a map: nowhere while a number is missing, or is beyond the poles or the date line.
    var coordinate: (latitude: Double, longitude: Double)? {
        guard let latitude, let longitude, abs(latitude) <= 90, abs(longitude) <= 180 else {
            return nil
        }
        return (latitude, longitude)
    }

    /// The same place, as wide, somewhere else: to about ten centimetres, which is more than a
    /// finger can tell.
    func moved(toLatitude latitude: Double, longitude: Double) -> HALocation {
        let rounded = { (degrees: Double) in (degrees * 1_000_000).rounded() / 1_000_000 }
        return HALocation(latitude: rounded(latitude), longitude: rounded(longitude), radius: radius)
    }
}
