//
//  BiikModels.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import Foundation

nonisolated struct PeakResponse: Codable {
    let elements: [Peak]
}

nonisolated struct Peak: Codable {
    let id: Int
    let lat: Double
    let lon: Double
    let tags: PeakTags

    var name: String {
        if id == 3718134916 {
            return "Furmanov Peak"
        }

        if id == 6639901689 {
            return "Bukreev Peak"
        }

        return tags.englishName
            ?? tags.name
            ?? "Unknown peak"
    }

    var elevation: String {
        guard let elevation = tags.ele,
              !elevation.isEmpty else {
            return "Unknown elevation"
        }

        return "\(elevation) m"
    }

    var location: String {
        if id == 3718134916 || id == 6639901689 {
            return "Almaty region, Kazakhstan"
        }

        return "Kazakhstan"
    }

    var imageName: String? {
        switch id {
        case 3718134916:
            return "furmanov"
        case 6639901689:
            return "bukreev"
        default:
            return nil
        }
    }
}

nonisolated struct PeakTags: Codable {
    let name: String?
    let englishName: String?
    let ele: String?

    enum CodingKeys: String, CodingKey {
        case name
        case englishName = "name:en"
        case ele
    }
}

nonisolated struct Achievement: Codable {
    let id: UUID
    let peakID: Int
    let peakName: String
    let date: Date
    let notes: String
    let photoFile: String?
}

nonisolated struct HikingEvent: Codable {
    let id: UUID
    var name: String
    var peakName: String
    var date: Date
    var meetingPoint: String
    var maxParticipants: Int
    var participants: Int
    var notes: String
    var imageName: String
    var isJoined: Bool
    var isCreatedByMe: Bool

    var isRegistrationOpen: Bool {
        date > Date() &&
        participants < maxParticipants
    }
}
