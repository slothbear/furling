//
//  DecemberTinselTests.swift
//  FurlingTests
//
//  The date and counting rules behind December's tree. Wrong answers here
//  are quiet — an ornament short, a tree left up in January, a catch-up that
//  drops everything again on every opening — so the edges are what these pin.
//

import Foundation
import Testing

struct DecemberTinselTests {

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }()

    private func date(_ month: Int, _ day: Int, hour: Int = 12, year: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    @Test func theFirstAndLastDaysOfDecemberAreOneAndThirtyOne() {
        #expect(DecemberTinsel.dayOfDecember(date(12, 1), calendar: calendar) == 1)
        #expect(DecemberTinsel.dayOfDecember(date(12, 31), calendar: calendar) == 31)
    }

    @Test func theTreeIsGoneOnTheFirstOfJanuary() {
        #expect(DecemberTinsel.dayOfDecember(date(1, 1, hour: 0, year: 2027), calendar: calendar) == nil)
        #expect(DecemberTinsel.dayOfDecember(date(11, 30), calendar: calendar) == nil)
    }

    @Test func itComesBackEveryYear() {
        #expect(DecemberTinsel.dayOfDecember(date(12, 14, year: 2029), calendar: calendar) == 14)
    }

    @Test func oneSlotForEveryDayAndNoTwoAlike() {
        let slots = DecemberTinsel.slots
        #expect(slots.count == 31)
        let looks = Set(slots.map { "\($0.shape)-\($0.colour)" })
        #expect(looks.count == 31)
        let places = Set(slots.map { "\($0.x),\($0.y)" })
        #expect(places.count == 31)
    }

    @Test func theTreeFillsFromTheBottomUp() {
        let heights = DecemberTinsel.slots.map(\.y)
        #expect(heights == heights.sorted(by: >))
    }

    @Test func theFirstOpeningDropsEverythingSoFar() {
        #expect(DecemberTinsel.fallingDays(today: 14, lastSeen: nil) == 1...14)
        #expect(DecemberTinsel.fallingDays(today: 1, lastSeen: nil) == 1...1)
    }

    @Test func laterOpeningsTheSameDayDropOnlyToday() {
        #expect(DecemberTinsel.fallingDays(today: 14, lastSeen: 14) == 14...14)
    }

    @Test func afterAGapTheMissedDaysDrop() {
        #expect(DecemberTinsel.fallingDays(today: 14, lastSeen: 10) == 11...14)
        #expect(DecemberTinsel.fallingDays(today: 14, lastSeen: 13) == 14...14)
    }

    @Test func aLastSeenDayInTheFutureCountsAsNone() {
        #expect(DecemberTinsel.fallingDays(today: 14, lastSeen: 20) == 1...14)
    }

    @Test func lastYearsDecemberIsNotRemembered() {
        let stamp = DecemberTinsel.stamp(date(12, 20, year: 2025), calendar: calendar)
        #expect(stamp == 202_520)
        #expect(DecemberTinsel.lastSeenDay(stamp: stamp, on: date(12, 3), calendar: calendar) == nil)
        let thisYear = DecemberTinsel.stamp(date(12, 2), calendar: calendar)
        #expect(DecemberTinsel.lastSeenDay(stamp: thisYear, on: date(12, 3), calendar: calendar) == 2)
    }

    @Test func theGarlandReachesTheTopOnTheLastDay() {
        #expect(DecemberTinsel.garlandShare(onDay: 0) == 0)
        #expect(DecemberTinsel.garlandShare(onDay: 31) == 1)
        #expect(DecemberTinsel.garlandShare(onDay: 14) < DecemberTinsel.garlandShare(onDay: 15))
    }

    @Test func theSkyIsDarkestOnTheSolsticeAndClearByTheThirtyFirst() {
        #expect(DecemberTinsel.darkness(onDay: 20) == 0)
        #expect(DecemberTinsel.darkness(onDay: 21) == 1)
        #expect(DecemberTinsel.darkness(onDay: 26) == 0.5)
        #expect(DecemberTinsel.darkness(onDay: 31) == 0)
    }

    @Test func noSurpriseSharesADayWithAPresentOrTheStar() {
        let taken: Set = [DecemberTinsel.solstice, DecemberTinsel.christmas, DecemberTinsel.lastDay]
        let days = DecemberTinsel.Surprise.allCases.map(\.day)
        #expect(Set(days).count == days.count)
        #expect(taken.isDisjoint(with: days))
    }
}
