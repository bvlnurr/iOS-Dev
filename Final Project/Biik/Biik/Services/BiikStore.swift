//
//  BiikStore.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import Foundation
import OrderedCollections

final class BiikStore {

    static let shared = BiikStore()

    private let defaults = UserDefaults.standard

    private(set) var savedPeakIDs: Set<Int> = []
    private(set) var achievements: [Achievement] = []
    private(set) var events: [HikingEvent] = []

    private init() {

        let saved = defaults.array(
            forKey: "savedPeakIDs"
        ) as? [Int] ?? []

        savedPeakIDs = Set(saved)

        if let data = defaults.data(
            forKey: "achievements"
        ),
           let result = try? JSONDecoder().decode(
            [Achievement].self,
            from: data
           ) {
            achievements = result
        }

        if let data = defaults.data(
            forKey: "events"
        ),
           let result = try? JSONDecoder().decode(
            [HikingEvent].self,
            from: data
           ) {
            events = result
        } else {
            createDemoEvents()
            persistEvents()
        }
    }

    var climbedPeakIDs: Set<Int> {
        Set(achievements.map { $0.peakID })
    }

    var medalAchievements: [Achievement] {

        let uniquePeakIDs = OrderedSet(
            achievements.map { $0.peakID }
        )

        return uniquePeakIDs.compactMap { id in

            achievements.first {
                $0.peakID == id
            }
        }
    }

    var medalCount: Int {
        climbedPeakIDs.count
    }

    func isSaved(_ peakID: Int) -> Bool {
        savedPeakIDs.contains(peakID)
    }

    func toggleSaved(_ peakID: Int) {
        if savedPeakIDs.contains(peakID) {
            savedPeakIDs.remove(peakID)
        } else {
            savedPeakIDs.insert(peakID)
        }

        defaults.set(
            Array(savedPeakIDs),
            forKey: "savedPeakIDs"
        )
    }

    func addAchievement(_ achievement: Achievement) {
        achievements.insert(achievement, at: 0)

        if let data = try? JSONEncoder().encode(
            achievements
        ) {
            defaults.set(data, forKey: "achievements")
        }
    }

    func addEvent(_ event: HikingEvent) {
        events.insert(event, at: 0)
        persistEvents()
    }

    func event(withID id: UUID) -> HikingEvent? {
        events.first { $0.id == id }
    }

    @discardableResult
    func toggleJoin(eventID: UUID) -> Bool {
        guard let index = events.firstIndex(
            where: { $0.id == eventID }
        ) else {
            return false
        }

        guard !events[index].isCreatedByMe else {
            return false
        }

        if events[index].isJoined {
            events[index].isJoined = false

            events[index].participants = max(
                0,
                events[index].participants - 1
            )
        } else {
            guard events[index].isRegistrationOpen else {
                return false
            }

            events[index].isJoined = true
            events[index].participants += 1
        }

        persistEvents()
        return true
    }

    private func persistEvents() {
        if let data = try? JSONEncoder().encode(events) {
            defaults.set(data, forKey: "events")
        }
    }

    private func createDemoEvents() {

        let calendar = Calendar.current

        let firstDay = calendar.date(
            byAdding: .day,
            value: 2,
            to: Date()
        ) ?? Date()

        let secondDay = calendar.date(
            byAdding: .day,
            value: 7,
            to: Date()
        ) ?? Date()

        let firstDate = calendar.date(
            bySettingHour: 8,
            minute: 0,
            second: 0,
            of: firstDay
        ) ?? firstDay

        let secondDate = calendar.date(
            bySettingHour: 7,
            minute: 0,
            second: 0,
            of: secondDay
        ) ?? secondDay

        events = [
            HikingEvent(
                id: UUID(),
                name: "Weekend hike",
                peakName: "Furmanov Peak",
                date: firstDate,
                meetingPoint: "Medeu, Almaty",
                maxParticipants: 15,
                participants: 8,
                notes: "Meet new friends and explore the mountains together on a group hike.",
                imageName: "hike",
                isJoined: false,
                isCreatedByMe: false
            ),

            HikingEvent(
                id: UUID(),
                name: "Sunrise hike",
                peakName: "Bukreev Peak",
                date: secondDate,
                meetingPoint: "Almaty",
                maxParticipants: 12,
                participants: 4,
                notes: "Enjoy the sunrise and beautiful mountain views.",
                imageName: "hike2",
                isJoined: false,
                isCreatedByMe: false
            )
        ]
    }
}
