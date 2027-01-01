#if !os(watchOS) && !os(tvOS)
import HAIconicKit
import MapKit
import SwiftUI

/// MapKit's map under ``HAMap``, with its markers as annotation views MapKit moves itself: see
/// ``HAMapCoordinator``.
@MainActor
struct HAMapView {
    let places: [HAMapPlace]
    let selectedID: String?
    /// What covers the map's edges (the bars, a sheet), which fits leave free.
    let insets: UIEdgeInsets
    /// Moves on each Reset focus.
    let resetRequests: Int
    let onSelect: (HAMapPlace) -> Void
    let onDeselect: () -> Void
    var onPick: ((_ latitude: Double, _ longitude: Double) -> Void)?

    func makeCoordinator() -> HAMapCoordinator {
        HAMapCoordinator()
    }

    private func makeMapView(coordinator: HAMapCoordinator) -> MKMapView {
        let mapView = LayoutReportingMapView()
        mapView.pointOfInterestFilter = .excludingAll
        mapView.isRotateEnabled = false
        mapView.isPitchEnabled = false
        mapView.showsCompass = false
        mapView.showsScale = true
        mapView.onLayout = { [weak coordinator] in
            coordinator?.didLayout()
        }
        coordinator.attach(to: mapView)
        return mapView
    }

    private func update(_ coordinator: HAMapCoordinator, colorScheme: ColorScheme) {
        coordinator.onSelect = onSelect
        coordinator.onDeselect = onDeselect
        coordinator.onPick = onPick
        coordinator.update(
            places: places,
            selectedID: selectedID,
            insets: insets,
            colorScheme: colorScheme,
            resetRequests: resetRequests
        )
    }

    /// A map that says when it has been laid out, for the first fit to have a size to fit into.
    private final class LayoutReportingMapView: MKMapView {
        var onLayout: () -> Void = {}

        #if os(macOS)
        override func layout() {
            super.layout()
            onLayout()
        }
        #else
        override func layoutSubviews() {
            super.layoutSubviews()
            onLayout()
        }
        #endif
    }
}

#if os(macOS)
extension HAMapView: NSViewRepresentable {
    func makeNSView(context: Context) -> MKMapView {
        let mapView = makeMapView(coordinator: context.coordinator)
        // A map on a Mac is zoomed with a mouse as well, which cannot pinch.
        mapView.showsZoomControls = true
        return mapView
    }

    func updateNSView(_: MKMapView, context: Context) {
        update(context.coordinator, colorScheme: context.environment.colorScheme)
    }
}
#else
extension HAMapView: UIViewRepresentable {
    func makeUIView(context: Context) -> MKMapView {
        makeMapView(coordinator: context.coordinator)
    }

    func updateUIView(_: MKMapView, context: Context) {
        update(context.coordinator, colorScheme: context.environment.colorScheme)
    }
}
#endif
#endif
