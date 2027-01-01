#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A place of a form: on a map, where a tap moves it, over its latitude, longitude and, when the
/// field asks for one, radius. The SwiftUI counterpart of the frontend's `ha-selector-location`,
/// an `ha-locations-editor` over an `ha-form` of the numbers.
///
/// The map needs iOS 17; before it the numbers stand alone.
public struct HALocationInput: View {
    @Environment(\.haRadii) private var radii
    @Binding private var value: HALocation
    private let label: String
    private let helper: String?
    private let icon: MaterialDesignIcons
    private let showsRadius: Bool
    private let isRadiusReadOnly: Bool
    private let showsMap: Bool
    private let isDisabled: Bool
    private let labels: Labels

    private static var mapHeight: CGFloat { 240 }
    /// The narrowest a number is beside the other, as the frontend's grid has it.
    private static var minimumNumberWidth: CGFloat { 200 }

    /// What the numbers under the map are called.
    public struct Labels {
        public let latitude: String
        public let longitude: String
        public let radius: String
        /// The unit written after the radius.
        public let meters: String

        public init(
            latitude: String = "Latitude",
            longitude: String = "Longitude",
            radius: String = "Radius",
            meters: String = "meters"
        ) {
            self.latitude = latitude
            self.longitude = longitude
            self.radius = radius
            self.meters = meters
        }
    }

    /// - Parameters:
    ///   - icon: What the place's marker shows; a map marker unless the field has one of its own.
    ///   - showsRadius: Whether the field asks how far around the place counts.
    ///   - isRadiusReadOnly: Whether the radius is shown and cannot be changed.
    ///   - showsMap: Without it the numbers stand alone, for a picture that cannot wait for a map.
    public init(
        label: String,
        value: Binding<HALocation>,
        helper: String? = nil,
        icon: MaterialDesignIcons? = nil,
        showsRadius: Bool = false,
        isRadiusReadOnly: Bool = false,
        showsMap: Bool = true,
        isDisabled: Bool = false,
        labels: Labels = Labels()
    ) {
        _value = value
        self.label = label
        self.helper = helper
        self.icon = icon ?? (showsRadius ? .mapMarkerRadiusIcon : .mapMarkerIcon)
        self.showsRadius = showsRadius
        self.isRadiusReadOnly = isRadiusReadOnly
        self.showsMap = showsMap
        self.isDisabled = isDisabled
        self.labels = labels
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if !label.isEmpty {
                Text(label)
                    .haFont(.body)
                    .haTextStyle(.primary)
            }
            #if canImport(UIKit)
            if #available(iOS 17.0, macOS 14.0, *), showsMap {
                map
            }
            #endif
            if let helper {
                HAInputHelperText(helper)
            }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
                    latitude.frame(minWidth: Self.minimumNumberWidth)
                    longitude.frame(minWidth: Self.minimumNumberWidth)
                }
                VStack(spacing: DesignSystem.Spaces.one) {
                    latitude
                    longitude
                }
            }
            if showsRadius {
                HANumberInput(
                    label: labels.radius,
                    value: $value.radius,
                    mode: .box,
                    minimum: 0,
                    step: 1,
                    unit: labels.meters,
                    isRequired: true,
                    isDisabled: isDisabled || isRadiusReadOnly
                )
            }
        }
    }

    #if canImport(UIKit)
    @available(iOS 17.0, macOS 14.0, *)
    private var map: some View {
        HAMap(
            places: value.coordinate.map { coordinate in
                [HAMapPlace(
                    id: "location",
                    name: label,
                    label: String(label.prefix(1)),
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    radius: showsRadius ? value.radius : nil,
                    isZone: true,
                    icon: icon
                )]
            } ?? [],
            onPick: { latitude, longitude in
                value = value.moved(toLatitude: latitude, longitude: longitude)
            }
        )
        .frame(height: Self.mapHeight)
        .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.two)))
        .disabled(isDisabled)
        // The numbers under it say the same, and can be changed without seeing the map.
        .accessibilityHidden(true)
    }
    #endif

    private var latitude: some View {
        degrees(labels.latitude, $value.latitude)
    }

    private var longitude: some View {
        degrees(labels.longitude, $value.longitude)
    }

    private func degrees(_ label: String, _ number: Binding<Double?>) -> some View {
        HANumberInput(
            label: label,
            value: number,
            mode: .box,
            step: nil,
            unit: "°",
            isRequired: true,
            isDisabled: isDisabled
        )
    }
}

#Preview {
    HALocationInput(
        label: "Location",
        value: .constant(HALocation(latitude: 52.3731, longitude: 4.8922, radius: 150)),
        helper: "Where the weather is read for",
        showsRadius: true
    )
    .padding()
}

extension HALocationInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-selector-location" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
