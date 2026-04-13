//
//  ChipType.swift
//  Scribe
//
//  Created by Tiago Prestes on 10/04/26.
//

import Foundation

enum ChipType: Hashable {
    case keyword(String)
    case people(Int)
    case duration(Double)

    var label: String {
        switch self {
        case .keyword(let keyword):
            return keyword
        case .people(let count):
            if (count > 1) {
                return "\(count) \(String(localized: .sumaryChipCountLabelPlural))"
            }

            return "\(count) \(String(localized: .sumaryChipCountLabelSingular))"
        case .duration(let minutes):
            return formatDuration(minutes: minutes)
        }
    }

    var imageName: String? {
        return switch self {
        case .keyword:
            nil
        case .people:
            "person.2"
        case .duration:
            "clock"
        }
    }

    private func formatDuration(minutes: Double) -> String {
        let hours = Int(minutes / 60)
        let remainingMinutes = minutes.truncatingRemainder(dividingBy: 60)

        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 1
        formatter.minimumFractionDigits = 0

        let minutesString = formatter.string(from: NSNumber(value: remainingMinutes)) ?? "0"

        if hours > 0 {
            return "\(hours)h \(minutesString)min"
        } else {
            return "\(minutesString)min"
        }
    }
}
