import Foundation
import IOKit.ps
import Observation

@Observable
final class BatteryMonitor {
    var level: Int = 0
    var isCharging: Bool = false
    private(set) var hasBattery = false

    @ObservationIgnored private var runLoopSource: CFRunLoopSource?

    init() {
        update()

        let context = Unmanaged.passUnretained(self).toOpaque()
        if let source = IOPSNotificationCreateRunLoopSource({ context in
            guard let context else { return }
            let monitor = Unmanaged<BatteryMonitor>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { monitor.update() }
        }, context)?.takeRetainedValue() {
            runLoopSource = source
            CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode)
        }
    }

    isolated deinit {
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .defaultMode)
        }
    }

    func update() {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef],
              let source = sources.first,
              let description = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any]
        else {
            return
        }

        hasBattery = true

        if let currentCapacity = description[kIOPSCurrentCapacityKey] as? Int {
            level = currentCapacity
        }

        if let charging = description[kIOPSIsChargingKey] as? Bool {
            isCharging = charging
        }
    }
}
