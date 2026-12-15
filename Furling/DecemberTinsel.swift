//
//  DecemberTinsel.swift
//  Furling
//
//  A tree on the main screen through December. It stands bare on the 1st
//  and gains one ornament a day, each falling from the top of the screen
//  onto a fixed slot, filling the tree from the bottom up. A red garland
//  spirals a little further up it each day and reaches the top on the 31st.
//
//  Two wrapped presents with date tags wait underneath. The 21st (the
//  winter solstice) opens to a darkened sky and the tree's lights coming on
//  for the first time; the sky then lightens a step a day to the 31st. The
//  25th opens to silver tinsel. On the 31st the star at the top lights up.
//
//  Five surprises arrive unannounced, with no present, and stay for the rest
//  of the month: a snowman on the 17th, cocoa on a windowsill on the 19th,
//  a second window with a poinsettia on the 20th,
//  rabbits on a blanket on the 23rd, and on the 28th a rabbit making off
//  with the candy cane that has hung on the tree all month. Those dates
//  avoid the 21st, 25th and 31st so no day has two things happening.
//
//  December only, decided by the date, so nothing needs removing and it
//  returns every year. Purely decorative: nothing here reads the distance.
//
//  Kept free of anything from the app target so the test target can compile
//  this file directly.
//

import SwiftUI
import UIKit

extension Color {
    /// The main screen's background through December: a pale frost in light
    /// mode, a deep winter night in dark. The frost was first #E4ECF1, which
    /// was too bright.
    static let furlingDecemberBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.059, green: 0.114, blue: 0.153, alpha: 1)  // #0F1D27
            : UIColor(red: 0.851, green: 0.886, blue: 0.910, alpha: 1)  // #D9E2E8
    })
}

// MARK: - Dates

enum DecemberTinsel {
    /// 1...31 during December, nil the rest of the year, so 1 January is
    /// the normal screen again.
    static func dayOfDecember(_ date: Date, calendar: Calendar = .current) -> Int? {
        let parts = calendar.dateComponents([.month, .day], from: date)
        guard parts.month == 12, let day = parts.day else { return nil }
        return day
    }

    /// The days with a present under the tree, tagged with their date.
    static let solstice = 21
    static let christmas = 25
    /// The star lights up.
    static let lastDay = 31

    /// The unannounced extras: no present, no warning, and once they arrive
    /// they stay to the end of the month.
    enum Surprise: CaseIterable {
        case snowman, cocoa, poinsettia, picnic, thief

        var day: Int {
            switch self {
            case .snowman: 17
            case .cocoa: 19
            case .poinsettia: 20
            case .picnic: 23
            case .thief: 28
            }
        }
    }

    /// The days something arrives beyond the day's ornament: the surprises,
    /// the presents and the star. All the pretend-day picker offers.
    static var eventDays: [Int] {
        (Surprise.allCases.map(\.day) + [solstice, christmas, lastDay]).sorted()
    }

    /// How far up the tree the garland has reached: a thirty-first a day,
    /// all the way on the 31st.
    static func garlandShare(onDay day: Int) -> Double {
        min(max(Double(day) / Double(lastDay), 0), 1)
    }

    /// Whose ornaments fall when the app opens on `today`, given the last
    /// December day it was opened. The first time, every ornament so far
    /// falls in at once; after a gap, the days missed; and opening again on
    /// the same day replays only today's.
    static func fallingDays(today: Int, lastSeen: Int?) -> ClosedRange<Int> {
        guard let lastSeen, (1...today).contains(lastSeen) else { return 1...today }
        return lastSeen == today ? today...today : (lastSeen + 1)...today
    }

    /// Where the last day seen is kept, as year × 100 + day, so last year's
    /// December never counts as seen this year.
    static let lastSeenKey = "decemberLastSeen"

    static func stamp(_ date: Date, calendar: Calendar = .current) -> Int? {
        guard let day = dayOfDecember(date, calendar: calendar) else { return nil }
        return calendar.component(.year, from: date) * 100 + day
    }

    static func lastSeenDay(stamp: Int?, on date: Date, calendar: Calendar = .current) -> Int? {
        guard let stamp, stamp / 100 == calendar.component(.year, from: date) else { return nil }
        return stamp % 100
    }

    /// How much of the solstice darkness is left on a given day: none before
    /// the 21st, all of it on the 21st once the present has opened, and a
    /// tenth less each day after, back to the usual sky on the 31st.
    static func darkness(onDay day: Int) -> Double {
        guard day >= solstice else { return 0 }
        return Double(lastDay - day) / Double(lastDay - solstice)
    }

    /// The scene is drawn in a 390 × 430 point space and scaled to the
    /// screen's width, a little larger on the widest phones.
    static let sceneSize = CGSize(width: 390, height: 430)

    static func scale(width: CGFloat) -> CGFloat {
        min((width > 0 ? width : sceneSize.width) / sceneSize.width, 1.15)
    }

    /// The room the main screen keeps clear at the bottom for the scene, so
    /// the number centres in the space above the star. The top 20 points of
    /// the scene are empty.
    static func reservedHeight(width: CGFloat) -> CGFloat {
        (sceneSize.height - 20) * scale(width: width)
    }
}

// MARK: - Ornaments

enum OrnamentShape {
    case ball, drop, bell, star, heart, diamond
}

struct OrnamentSlot {
    let x: CGFloat
    let y: CGFloat
    let shape: OrnamentShape
    /// Into `TinselPalette.ornaments`.
    let colour: Int
}

extension DecemberTinsel {
    /// Where each day's ornament hangs, in scene points, the 1st's first.
    /// Generated once and pasted in, so they never move between launches
    /// and are the same on every phone: best-candidate sampling inside the
    /// tree's outline for an even spread, a few points of jitter, then three
    /// pairs pulled to about 18 points apart, the way a person decorating
    /// leaves a couple a little close. Sorted bottom to top. No two share a
    /// shape and colour, and near neighbours differ in both. The space at
    /// the lower right is left for the candy cane.
    static let slots: [OrnamentSlot] = [
        OrnamentSlot(x: 139, y: 344, shape: .bell, colour: 5),
        OrnamentSlot(x: 185, y: 339, shape: .star, colour: 0),
        OrnamentSlot(x: 99, y: 338, shape: .star, colour: 7),
        OrnamentSlot(x: 235, y: 335, shape: .heart, colour: 7),
        OrnamentSlot(x: 253, y: 335, shape: .diamond, colour: 2),
        OrnamentSlot(x: 110, y: 324, shape: .diamond, colour: 6),
        OrnamentSlot(x: 162, y: 319, shape: .heart, colour: 4),
        OrnamentSlot(x: 194, y: 309, shape: .bell, colour: 1),
        OrnamentSlot(x: 255, y: 299, shape: .ball, colour: 6),
        OrnamentSlot(x: 138, y: 296, shape: .ball, colour: 0),
        OrnamentSlot(x: 223, y: 294, shape: .diamond, colour: 3),
        OrnamentSlot(x: 193, y: 291, shape: .ball, colour: 2),
        OrnamentSlot(x: 237, y: 273, shape: .star, colour: 4),
        OrnamentSlot(x: 111, y: 272, shape: .bell, colour: 2),
        OrnamentSlot(x: 261, y: 260, shape: .heart, colour: 5),
        OrnamentSlot(x: 164, y: 255, shape: .star, colour: 6),
        OrnamentSlot(x: 216, y: 254, shape: .drop, colour: 0),
        OrnamentSlot(x: 134, y: 246, shape: .heart, colour: 1),
        OrnamentSlot(x: 247, y: 239, shape: .bell, colour: 3),
        OrnamentSlot(x: 153, y: 218, shape: .ball, colour: 3),
        OrnamentSlot(x: 231, y: 213, shape: .heart, colour: 2),
        OrnamentSlot(x: 197, y: 207, shape: .diamond, colour: 0),
        OrnamentSlot(x: 170, y: 197, shape: .drop, colour: 2),
        OrnamentSlot(x: 244, y: 193, shape: .ball, colour: 1),
        OrnamentSlot(x: 206, y: 179, shape: .star, colour: 3),
        OrnamentSlot(x: 167, y: 177, shape: .bell, colour: 6),
        OrnamentSlot(x: 182, y: 151, shape: .heart, colour: 0),
        OrnamentSlot(x: 216, y: 149, shape: .ball, colour: 5),
        OrnamentSlot(x: 174, y: 132, shape: .star, colour: 1),
        OrnamentSlot(x: 211, y: 106, shape: .heart, colour: 6),
        OrnamentSlot(x: 183, y: 104, shape: .bell, colour: 7),
    ]
}

private enum TinselPalette {
    /// Red, gold, blue, purple, silver, teal, pink, orange.
    static let ornaments: [UInt32] = [
        0xD7263D, 0xF2B134, 0x2E6FD8, 0x8E44AD, 0xC9CED6, 0x17A398, 0xF06CA8, 0xF28C28,
    ]
    /// The tree's lights, once they are on.
    static let lights: [UInt32] = [0xFF4D4D, 0xFFD23F, 0x4DA3FF, 0x5BE37D, 0xFF7AD9]
    static let gold: UInt32 = 0xFFC83A
}

// MARK: - The tree's geometry

/// Everything in scene points: 390 wide, the floor at 410.
private enum Tree {
    static let centre: CGFloat = 195
    static let ground: CGFloat = 410
    static let star = CGPoint(x: 195, y: 39)
    /// Where the candy cane hangs until the 28th.
    static let cane = CGPoint(x: 293, y: 330)

    struct Tier {
        let top: CGFloat
        let bottom: CGFloat
        let half: CGFloat
    }

    /// Four overlapping tiers, top first. Drawn bottom first, so each sits
    /// over the one below.
    static let tiers = [
        Tier(top: 46, bottom: 140, half: 52),
        Tier(top: 90, bottom: 205, half: 78),
        Tier(top: 145, bottom: 275, half: 103),
        Tier(top: 205, bottom: 360, half: 128),
    ]

    /// A tier with gently curved sides and a scalloped hem.
    static func path(_ tier: Tier) -> Path {
        let height = tier.bottom - tier.top
        var path = Path()
        path.move(to: CGPoint(x: centre, y: tier.top))
        path.addQuadCurve(to: CGPoint(x: centre + tier.half, y: tier.bottom),
                          control: CGPoint(x: centre + tier.half * 0.47, y: tier.top + height * 0.55))
        let scallops = max(3, Int((tier.half * 2 / 22).rounded()))
        let step = tier.half * 2 / CGFloat(scallops)
        for i in 1...scallops {
            let x = centre + tier.half - step * CGFloat(i)
            path.addQuadCurve(to: CGPoint(x: x, y: tier.bottom),
                              control: CGPoint(x: x + step / 2, y: tier.bottom + 7))
        }
        path.addQuadCurve(to: CGPoint(x: centre, y: tier.top),
                          control: CGPoint(x: centre - tier.half * 0.47, y: tier.top + height * 0.55))
        path.closeSubpath()
        return path
    }

    /// The tree as a plain cone, half its width at `y`.
    static func cone(_ y: CGFloat) -> CGFloat {
        max(0, 128 * (y - 46) / (360 - 46))
    }

    /// A point on a spiral round the tree, `s` from 0 at the bottom to 1 at
    /// the top, and whether it is on the near side. The near side of each
    /// turn sits a little lower, as a ring round a cone does seen from
    /// slightly above.
    static func spiral(_ s: Double, turns: Double, phase: Double,
                       from: CGFloat = 352, to: CGFloat = 76, width: CGFloat = 0.82) -> (point: CGPoint, front: Bool) {
        let y = from + (to - from) * s
        let half = cone(y) * width
        let angle = -Double.pi / 2 + phase + s * turns * 2 * .pi
        return (CGPoint(x: centre + half * sin(angle), y: y + 0.2 * half * cos(angle)), cos(angle) > 0)
    }

    /// The garland: a red ribbon, four and a half turns from the bottom tier
    /// to just under the star.
    static let garlandTurns = 4.5

    /// The lights, strung on a spiral of their own so they don't sit on the
    /// garland: the near-side points of forty spaced evenly along it.
    static let lights: [CGPoint] = (0..<40).compactMap { i in
        let (point, front) = spiral((Double(i) + 0.5) / 40, turns: 3.5, phase: 1.9,
                                    from: 345, to: 70, width: 0.92)
        return front ? point : nil
    }

    /// Tinsel strands hang straight down from the hem of each tier, a few
    /// points in from the edge, seven points apart.
    struct Strand {
        let x: CGFloat
        let top: CGFloat
        let length: CGFloat
        let phase: Double
    }

    static let strands: [Strand] = tiers.enumerated().flatMap { t, tier -> [Strand] in
        let span = tier.half * 0.9
        let count = Int(span * 2 / 7)
        // The top tier's strands are a little shorter, in keeping with it.
        let reach: CGFloat = t == 0 ? 0.75 : 1
        return (0...count).map { i in
            let x = centre - span + CGFloat(i) * span * 2 / CGFloat(count)
            let n = Double(i * 7 + t * 31)
            return Strand(x: x, top: tier.bottom - 3,
                          length: (12 + 11 * CGFloat(noise(n, 1))) * reach,
                          phase: noise(n, 2) * 6)
        }
    }
}

/// The presents with tags. The mystery present on the 31st is to come.
private struct Present {
    let day: Int
    let centre: CGFloat
    let width: CGFloat
    let height: CGFloat
    let wrap: UInt32
    let ribbon: UInt32
    /// Which way its lid goes once open, to lie on the floor in front.
    /// Both go right: to the left of the 21st is the rabbits' blanket.
    let lidSide: CGFloat

    static let all = [
        Present(day: DecemberTinsel.solstice, centre: 155, width: 44, height: 32,
                wrap: 0x2B4C8C, ribbon: 0xDDE3EA, lidSide: 1),
        Present(day: DecemberTinsel.christmas, centre: 240, width: 50, height: 38,
                wrap: 0xC0392B, ribbon: 0xF2C14E, lidSide: 1),
    ]
}

/// A fixed pseudo-random number in 0..<1 for `n`, so scattered things land
/// in the same places every time.
private func noise(_ n: Double, _ salt: Double) -> Double {
    let v = sin(n * 12.9898 + salt * 78.233) * 43758.5453
    return v - v.rounded(.down)
}

private func ramp(_ t: Double, from start: Double, over duration: Double) -> Double {
    min(max((t - start) / duration, 0), 1)
}

private func easeOut(_ x: Double) -> Double { 1 - pow(1 - x, 3) }

private func easeInOut(_ x: Double) -> Double { x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2 }

/// Overshoots a touch and settles, for things popping into place.
private func easeOutBack(_ x: Double) -> Double {
    let c = 1.70158
    return 1 + (c + 1) * pow(x - 1, 3) + c * pow(x - 1, 2)
}

private func lerp(_ a: CGFloat, _ b: CGFloat, _ x: Double) -> CGFloat { a + (b - a) * x }

private extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xff) / 255,
                  green: Double((hex >> 8) & 0xff) / 255,
                  blue: Double(hex & 0xff) / 255)
    }
}

// MARK: - Timing

/// When things happen after the app opens, in seconds.
private struct Plan {
    let day: Int
    /// The first day whose ornament falls; earlier ones are already hanging.
    /// Past `day` when nothing falls, as under Reduce Motion.
    let first: Int

    static let fall = 1.5

    var fallingCount: Int { max(0, day - first + 1) }

    /// The more there are to catch up on, the closer together they come,
    /// so even thirty-one are all down in about five seconds.
    private var spacing: Double {
        fallingCount <= 1 ? 0 : min(0.4, 3.6 / Double(fallingCount - 1))
    }

    func delay(ofDay d: Int) -> Double { 0.4 + Double(d - first) * spacing }

    /// Once today's ornament has landed and stopped swinging.
    var fallsEnd: Double { fallingCount == 0 ? 0 : delay(ofDay: day) + Plan.fall + 0.3 }

    /// The day's event: a present opening, a surprise arriving, the star.
    var eventAt: Double { fallsEnd + 0.4 }

    /// What a present opens to, once its lid is off.
    var effectAt: Double { eventAt + 0.8 }

    /// Long enough for the slowest thing to finish: the star's sparks.
    var total: Double { effectAt + 4 }

    /// How far the garland has got at `t`: it grows from where it was
    /// before the first falling day up to today's length while they fall.
    func garland(at t: Double) -> Double {
        let to = DecemberTinsel.garlandShare(onDay: day)
        guard fallingCount > 0 else { return to }
        let from = DecemberTinsel.garlandShare(onDay: first - 1)
        return from + (to - from) * easeInOut(ramp(t, from: 0.3, over: max(1.2, fallsEnd - 0.3)))
    }

    /// The share of the solstice darkness at `t`.
    func darkness(at t: Double) -> Double {
        guard day == DecemberTinsel.solstice else { return DecemberTinsel.darkness(onDay: day) }
        return easeInOut(ramp(t, from: effectAt, over: 2))
    }

    /// How far a present has opened: shut before its day, opening once the
    /// day's ornament is in, and open after.
    func opened(_ present: Present, at t: Double) -> Double {
        if day < present.day { return 0 }
        if day > present.day { return 1 }
        return ramp(t, from: eventAt, over: 1)
    }

    /// How far a surprise has arrived, or nil before its day.
    func arrival(_ surprise: DecemberTinsel.Surprise, at t: Double) -> Double? {
        if day < surprise.day { return nil }
        if day > surprise.day { return 1 }
        return ramp(t, from: eventAt, over: 1.4)
    }
}

// MARK: - The scene

/// The whole December scene, drawn over the screen's background and behind
/// its content. Fills the screen: the floor runs to the bottom edge, the
/// dimming of the sky covers everything, and ornaments fall from the top.
struct TinselTree: View {
    let day: Int
    /// The first day whose ornament falls this time.
    let firstFalling: Int
    /// Reduce Motion: nothing falls or moves, and the day's events show as
    /// already happened.
    var still = false
    let start: Date

    @Environment(\.colorScheme) private var colorScheme
    @State private var finished = false

    /// A time long after every animation has finished.
    private static let settled = 10_000.0

    private var plan: Plan { Plan(day: day, first: still ? day + 1 : firstFalling) }

    /// Steam from the 19th, twinkling lights from the 21st, shimmering
    /// tinsel from the 25th: past then the scene never quite stops.
    private var keepsMoving: Bool { day >= DecemberTinsel.Surprise.cocoa.day }

    var body: some View {
        GeometryReader { geometry in
            let safe = geometry.safeAreaInsets
            let size = geometry.size
            TimelineView(.animation(minimumInterval: 1.0 / 30,
                                    paused: still || (finished && !keepsMoving))) { context in
                let t = still ? Self.settled : context.date.timeIntervalSince(start)
                let dark = colorScheme == .dark
                let dim = plan.darkness(at: t) * (dark ? 0.4 : 0.28)
                ZStack {
                    Color.black.opacity(dim)
                    Canvas { canvas, full in
                        let scale = DecemberTinsel.scale(width: size.width)
                        let origin = CGPoint(
                            x: (full.width - DecemberTinsel.sceneSize.width * scale) / 2,
                            y: safe.top + size.height - DecemberTinsel.sceneSize.height * scale)
                        var scene = canvas
                        scene.translateBy(x: origin.x, y: origin.y)
                        scene.scaleBy(x: scale, y: scale)
                        let bounds = CGRect(x: -origin.x / scale, y: -origin.y / scale,
                                            width: full.width / scale, height: full.height / scale)
                        draw(in: scene, bounds: bounds, t: t, dim: dim, dark: dark)
                    }
                }
                .ignoresSafeArea()
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task {
            try? await Task.sleep(for: .seconds(plan.total))
            finished = true
        }
    }

    private func draw(in ctx: GraphicsContext, bounds: CGRect, t: Double, dim: Double, dark: Bool) {
        // The floor, from the foot of the tree to the bottom of the screen.
        let floor = CGRect(x: bounds.minX, y: Tree.ground,
                           width: bounds.width, height: bounds.maxY - Tree.ground)
        ctx.fill(Path(floor), with: .color(Color(hex: dark ? 0x0A161E : 0xC8D2DA)))
        ctx.fill(Path(floor), with: .color(.black.opacity(dim)))
        ctx.fill(Path(CGRect(x: bounds.minX, y: Tree.ground - 1, width: bounds.width, height: 2)),
                 with: .color(Color(hex: dark ? 0x1E2E38 : 0xB2BEC8)))

        if let a = plan.arrival(.cocoa, at: t) { cocoaWindow(ctx, arrived: a, t: t, dark: dark) }
        if let a = plan.arrival(.poinsettia, at: t) { poinsettiaWindow(ctx, arrived: a, dark: dark) }

        tree(ctx, dark: dark)
        garland(ctx, share: plan.garland(at: t))
        lights(ctx, t: t, dark: dark)
        if day >= DecemberTinsel.christmas { tinsel(ctx, t: t, dark: dark) }
        candyCaneOnTree(ctx, t: t)
        ornaments(ctx, bounds: bounds, t: t)
        star(ctx, t: t, dark: dark)

        // In front of the tree's lowest branches, as if standing beside it.
        if let a = plan.arrival(.snowman, at: t) { snowman(ctx, arrived: a, dark: dark) }
        for present in Present.all { self.present(ctx, present, t: t) }
        if let a = plan.arrival(.picnic, at: t) { picnic(ctx, arrived: a, dark: dark) }
        if let a = plan.arrival(.thief, at: t) { thief(ctx, arrived: a, dark: dark) }
    }

    // MARK: Tree

    private func tree(_ ctx: GraphicsContext, dark: Bool) {
        let trunk = Path(roundedRect: CGRect(x: 182, y: 350, width: 26, height: Tree.ground - 350),
                         cornerRadius: 2)
        ctx.fill(trunk, with: .color(Color(hex: dark ? 0x5A3E28 : 0x6B4A2F)))
        let needles = Color(hex: dark ? 0x2F6A45 : 0x2E7446)
        let edge = Color(hex: dark ? 0x1B4029 : 0x1E5232)
        for tier in Tree.tiers.reversed() {
            let path = Tree.path(tier)
            ctx.fill(path, with: .color(needles))
            ctx.stroke(path, with: .color(edge), lineWidth: 1.5)
        }
    }

    /// The near side of each turn shows; the far side is behind the tree.
    private func garland(_ ctx: GraphicsContext, share: Double) {
        guard share > 0 else { return }
        var path = Path()
        var drawing = false
        let steps = Int(800 * share) + 2
        for i in 0...steps {
            let s = share * Double(i) / Double(steps)
            let (point, front) = Tree.spiral(s, turns: Tree.garlandTurns, phase: 0)
            if front {
                if drawing { path.addLine(to: point) } else { path.move(to: point) }
            }
            drawing = front
        }
        let round = StrokeStyle(lineWidth: 7.5, lineCap: .round, lineJoin: .round)
        ctx.stroke(path, with: .color(Color(hex: 0x7E0A1C)), style: round)
        ctx.stroke(path, with: .color(Color(hex: 0xC8102E)),
                   style: StrokeStyle(lineWidth: 5.5, lineCap: .round, lineJoin: .round))
        var shine = ctx
        shine.translateBy(x: 0, y: -1.2)
        shine.stroke(path, with: .color(Color(hex: 0xF0566A).opacity(0.8)),
                     style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round))
    }

    /// Dark bulbs until the solstice, then on, one after another up the
    /// tree, and twinkling from then on.
    private func lights(_ ctx: GraphicsContext, t: Double, dark: Bool) {
        for (i, point) in Tree.lights.enumerated() {
            let on: Double = {
                if day < DecemberTinsel.solstice { return 0 }
                if day > DecemberTinsel.solstice { return 1 }
                return ramp(t, from: plan.effectAt + 0.8 + Double(i) * 0.08, over: 0.25)
            }()
            let colour = Color(hex: TinselPalette.lights[i % TinselPalette.lights.count])
            let bulb = Path(ellipseIn: CGRect(x: point.x - 2.1, y: point.y - 2.1, width: 4.2, height: 4.2))
            // Unlit: faint coloured glass, there to be noticed only later.
            ctx.fill(bulb, with: .color(colour.opacity(dark ? 0.25 : 0.35)))
            guard on > 0 else { continue }
            let twinkle = still ? 1 : 0.7 + 0.3 * sin(t * 1.7 + Double(i) * 2.3)
            let glow = Path(ellipseIn: CGRect(x: point.x - 8, y: point.y - 8, width: 16, height: 16))
            ctx.fill(glow, with: .radialGradient(
                Gradient(colors: [colour.opacity(0.55 * on * twinkle), colour.opacity(0)]),
                center: point, startRadius: 0, endRadius: 8))
            ctx.fill(bulb, with: .color(colour.opacity(on)))
            ctx.fill(Path(ellipseIn: CGRect(x: point.x - 0.9, y: point.y - 1.4, width: 1.6, height: 1.6)),
                     with: .color(.white.opacity(0.8 * on)))
        }
    }

    /// Thin silver strands hanging straight down from the tiers' hems, with
    /// a glint running along them. Unlike the garland: silver not red, thin
    /// and vertical rather than a broad diagonal, and moving.
    private func tinsel(_ ctx: GraphicsContext, t: Double, dark: Bool) {
        let appear = day == DecemberTinsel.christmas ? plan.effectAt : -Double.infinity
        for strand in Tree.strands {
            // They drop into place from the middle outwards.
            let grow = appear.isInfinite ? 1
                : easeOut(ramp(t, from: appear + Double(abs(strand.x - Tree.centre)) / 140, over: 0.7))
            guard grow > 0 else { continue }
            let glint = still ? 0.3 : pow(max(0, sin(t * 2.4 - Double(strand.x) * 0.06 + strand.phase)), 6)
            let silver = Color(white: 0.74 + 0.26 * glint)
            let length = strand.length * grow
            for dx in [-0.8, 0.8] as [CGFloat] {
                var line = Path()
                line.move(to: CGPoint(x: strand.x + dx, y: strand.top))
                line.addLine(to: CGPoint(x: strand.x + dx, y: strand.top + length - abs(dx) * 3))
                ctx.stroke(line, with: .color(silver.opacity(0.95)), lineWidth: 0.9)
            }
            // Now and then a strand catches the light: a brief four-point
            // glint somewhere along it, each on its own slow rhythm, so
            // only a few are lit at any moment.
            guard !still, grow >= 1 else { continue }
            let flash = pow(max(0, sin(t * (1.1 + strand.phase * 0.15) + strand.phase * 5)), 60)
            guard flash > 0.02 else { continue }
            let at = CGPoint(x: strand.x,
                             y: strand.top + length * (0.3 + 0.6 * noise(Double(strand.phase * 100), 9)))
            sparkle(ctx, at: at, size: 3.6 * flash, opacity: flash)
        }
    }

    /// A small four-point star of light, for tinsel glints.
    private func sparkle(_ ctx: GraphicsContext, at p: CGPoint, size r: CGFloat, opacity: Double) {
        var star = Path()
        for i in 0..<8 {
            let radius = i % 2 == 0 ? r : r * 0.22
            let a = Double(i) * .pi / 4 - .pi / 2
            let q = CGPoint(x: p.x + radius * cos(a), y: p.y + radius * sin(a))
            if i == 0 { star.move(to: q) } else { star.addLine(to: q) }
        }
        star.closeSubpath()
        ctx.fill(star, with: .color(.white.opacity(opacity)))
    }

    private func candyCaneOnTree(_ ctx: GraphicsContext, t: Double) {
        let taken = plan.arrival(.thief, at: t) ?? 0
        // On the 28th it leaves the tree once the rabbit is underneath.
        guard taken < 0.6 else { return }
        candyCane(ctx, at: Tree.cane, angle: 0)
    }

    private func candyCane(_ ctx: GraphicsContext, at point: CGPoint, angle: Double) {
        var c = ctx
        c.translateBy(x: point.x, y: point.y)
        c.rotate(by: .degrees(angle))
        var cane = Path()
        cane.move(to: CGPoint(x: 0, y: 18))
        cane.addLine(to: CGPoint(x: 0, y: 2))
        cane.addQuadCurve(to: CGPoint(x: -7, y: 2), control: CGPoint(x: -3.5, y: -4))
        cane.addLine(to: CGPoint(x: -7, y: 5))
        c.stroke(cane, with: .color(.white), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
        c.stroke(cane, with: .color(Color(hex: 0xD7263D)),
                 style: StrokeStyle(lineWidth: 3.2, lineCap: .butt, dash: [2.4, 2.4]))
    }

    // MARK: Ornaments

    private func ornaments(_ ctx: GraphicsContext, bounds: CGRect, t: Double) {
        let sky = bounds.minY - 20
        for d in 1...min(day, DecemberTinsel.slots.count) {
            let slot = DecemberTinsel.slots[d - 1]
            let home = CGPoint(x: slot.x, y: slot.y)
            guard d >= plan.first else {
                ornament(ctx, slot, at: home, swing: 0)
                continue
            }
            let u = (t - plan.delay(ofDay: d)) / Plan.fall
            guard u > 0 else { continue }
            if u < 1 {
                // Falling, faster as it goes, swaying less as it nears its slot.
                let x = slot.x + 10 * sin(u * 6 + Double(d)) * (1 - u)
                let y = sky + (slot.y - sky) * u * u
                ornament(ctx, slot, at: CGPoint(x: x, y: y), swing: 25 * sin(u * 9 + Double(d)) * (1 - u))
            } else {
                // Landed: a small bounce, then a swing that dies away.
                let v = min((u - 1) * Plan.fall / 1.0, 1)
                let hop = v < 0.35 ? 4 * sin(.pi * v / 0.35) : 0
                ornament(ctx, slot, at: CGPoint(x: slot.x, y: slot.y - hop),
                         swing: 20 * sin(v * 14) * pow(1 - v, 2))
            }
        }
    }

    /// One ornament centred on `point`, swinging about its hook.
    private func ornament(_ ctx: GraphicsContext, _ slot: OrnamentSlot, at point: CGPoint, swing: Double) {
        var c = ctx
        c.translateBy(x: point.x, y: point.y - 10)
        c.rotate(by: .degrees(swing))
        c.translateBy(x: 0, y: 10)
        var hook = Path()
        hook.move(to: CGPoint(x: 0, y: -12.5))
        hook.addLine(to: CGPoint(x: 0, y: -9.5))
        c.stroke(hook, with: .color(.gray), lineWidth: 0.7)
        c.fill(Path(roundedRect: CGRect(x: -2.2, y: -10.2, width: 4.4, height: 2.8), cornerRadius: 0.6),
               with: .color(Color(hex: 0xB9B9B9)))
        let shape = Self.shape(slot.shape)
        c.fill(shape, with: .color(Color(hex: TinselPalette.ornaments[slot.colour])))
        if slot.shape == .bell {
            c.fill(Path(ellipseIn: CGRect(x: -1.7, y: 5, width: 3.4, height: 3.4)),
                   with: .color(.black.opacity(0.35)))
        }
        c.stroke(shape, with: .color(.black.opacity(0.22)), lineWidth: 0.7)
        c.fill(Path(ellipseIn: CGRect(x: -4.2, y: -4.6, width: 3, height: 2.2)),
               with: .color(.white.opacity(0.55)))
    }

    /// About fifteen points tall, centred on the origin, the top near -7.5
    /// where the cap goes.
    private static func shape(_ shape: OrnamentShape) -> Path {
        var p = Path()
        switch shape {
        case .ball:
            p.addEllipse(in: CGRect(x: -7.5, y: -7.5, width: 15, height: 15))
        case .drop:
            p.move(to: CGPoint(x: 0, y: 10))
            p.addCurve(to: CGPoint(x: 0, y: -7.5), control1: CGPoint(x: -9.5, y: 2), control2: CGPoint(x: -6.5, y: -7.5))
            p.addCurve(to: CGPoint(x: 0, y: 10), control1: CGPoint(x: 6.5, y: -7.5), control2: CGPoint(x: 9.5, y: 2))
        case .bell:
            p.move(to: CGPoint(x: -2.5, y: -7.5))
            p.addLine(to: CGPoint(x: 2.5, y: -7.5))
            p.addCurve(to: CGPoint(x: 7.5, y: 5.5), control1: CGPoint(x: 6, y: -7), control2: CGPoint(x: 5, y: 3))
            p.addQuadCurve(to: CGPoint(x: -7.5, y: 5.5), control: CGPoint(x: 0, y: 7.5))
            p.addCurve(to: CGPoint(x: -2.5, y: -7.5), control1: CGPoint(x: -5, y: 3), control2: CGPoint(x: -6, y: -7))
        case .star:
            for i in 0..<10 {
                let r: CGFloat = i % 2 == 0 ? 8.8 : 3.9
                let a = -Double.pi / 2 + Double(i) * .pi / 5
                let q = CGPoint(x: r * cos(a), y: r * sin(a) + 0.8)
                if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
            }
        case .heart:
            p.move(to: CGPoint(x: 0, y: 7.5))
            p.addCurve(to: CGPoint(x: 0, y: -3.5), control1: CGPoint(x: -10, y: 1), control2: CGPoint(x: -7, y: -10.5))
            p.addCurve(to: CGPoint(x: 0, y: 7.5), control1: CGPoint(x: 7, y: -10.5), control2: CGPoint(x: 10, y: 1))
        case .diamond:
            p.move(to: CGPoint(x: 0, y: -8))
            p.addLine(to: CGPoint(x: 6.5, y: 0.5))
            p.addLine(to: CGPoint(x: 0, y: 10))
            p.addLine(to: CGPoint(x: -6.5, y: 0.5))
        }
        p.closeSubpath()
        return p
    }

    // MARK: Star

    private static func starPath(_ centre: CGPoint, outer: CGFloat, inner: CGFloat) -> Path {
        var p = Path()
        for i in 0..<10 {
            let r = i % 2 == 0 ? outer : inner
            let a = -Double.pi / 2 + Double(i) * .pi / 5
            let q = CGPoint(x: centre.x + r * cos(a), y: centre.y + r * sin(a))
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        p.closeSubpath()
        return p
    }

    /// Pale and unlit all month; on the 31st, once the last ornament is in,
    /// it lights with a flash of rays and a spray of sparks, then glows.
    private func star(_ ctx: GraphicsContext, t: Double, dark: Bool) {
        let litAt = plan.eventAt
        let lit: Double = day < DecemberTinsel.lastDay ? 0 : ramp(t, from: litAt, over: 0.6)
        let centre = Tree.star
        let gold = Color(hex: TinselPalette.gold)
        if lit > 0 {
            let pulse = still ? 1 : 1 + 0.08 * sin(t * 2.2)
            let r = 34 * pulse
            ctx.fill(Path(ellipseIn: CGRect(x: centre.x - r, y: centre.y - r, width: r * 2, height: r * 2)),
                     with: .radialGradient(Gradient(colors: [gold.opacity(0.6 * lit), gold.opacity(0)]),
                                           center: centre, startRadius: 0, endRadius: r))
        }
        let shape = Self.starPath(centre, outer: 17, inner: 7.5)
        ctx.fill(shape, with: .color(Color(hex: dark ? 0x5E5A44 : 0xD9D0A8)))
        ctx.fill(shape, with: .color(gold.opacity(lit)))
        ctx.stroke(shape, with: .color(Color(hex: 0x8A6A1F).opacity(0.6)), lineWidth: 1)

        guard lit > 0, !still else { return }
        // Rays, out and gone in a second and a half.
        let burst = ramp(t, from: litAt, over: 1.5)
        if burst < 1 {
            for i in 0..<12 {
                let a = Double(i) * .pi / 6
                var ray = Path()
                ray.move(to: CGPoint(x: centre.x + cos(a) * (20 + 10 * burst), y: centre.y + sin(a) * (20 + 10 * burst)))
                ray.addLine(to: CGPoint(x: centre.x + cos(a) * (24 + 40 * burst), y: centre.y + sin(a) * (24 + 40 * burst)))
                ctx.stroke(ray, with: .color(gold.opacity(1 - burst)),
                           style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        }
        // Sparks in the ornaments' colours, thrown out and falling away.
        let age = t - litAt
        guard age > 0, age < 2.8 else { return }
        for i in 0..<28 {
            let n = Double(i)
            let a = n / 28 * 2 * .pi + noise(n, 3) * 0.3
            let speed = 70 + 70 * noise(n, 4)
            let x = centre.x + cos(a) * speed * age
            let y = centre.y + sin(a) * speed * age + 60 * age * age
            let colour = Color(hex: TinselPalette.ornaments[i % TinselPalette.ornaments.count])
            ctx.fill(Self.starPath(CGPoint(x: x, y: y), outer: 3.2, inner: 1.3),
                     with: .color(colour.opacity(1 - age / 2.8)))
        }
    }

    // MARK: Presents

    private func present(_ ctx: GraphicsContext, _ p: Present, t: Double) {
        let k = plan.opened(p, at: t)
        let wrap = Color(hex: p.wrap)
        let ribbon = Color(hex: p.ribbon)
        let top = Tree.ground - p.height
        let body = CGRect(x: p.centre - p.width / 2, y: top, width: p.width, height: p.height)

        ctx.fill(Path(body), with: .color(wrap))
        if k > 0.3 {
            // Open: the inside shows at the top.
            ctx.fill(Path(CGRect(x: body.minX + 1.5, y: top, width: p.width - 3, height: 5)),
                     with: .color(.black.opacity(0.4)))
        }
        ctx.fill(Path(CGRect(x: p.centre - 3, y: top, width: 6, height: p.height)), with: .color(ribbon))
        ctx.fill(Path(CGRect(x: body.minX, y: top + p.height * 0.5, width: p.width, height: 5)),
                 with: .color(ribbon))
        ctx.stroke(Path(body), with: .color(.black.opacity(0.25)), lineWidth: 0.8)

        // The tag, with the date the present opens.
        var tag = ctx
        tag.translateBy(x: body.minX + 10, y: top + 10)
        tag.rotate(by: .degrees(-10))
        let card = Path(roundedRect: CGRect(x: -7.5, y: -5.5, width: 15, height: 11), cornerRadius: 2)
        tag.fill(card, with: .color(Color(hex: 0xFFF8E7)))
        tag.stroke(card, with: .color(.black.opacity(0.3)), lineWidth: 0.6)
        tag.draw(Text("\(p.day)")
                    .font(.system(size: 7.5, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: 0x7A2E1F)),
                 at: .zero)

        // A puff of sparkles as it opens.
        if k > 0, k < 1 || day == p.day {
            let age = t - plan.eventAt - 0.2
            if age > 0, age < 1.2, !still {
                for i in 0..<12 {
                    let n = Double(i + p.day * 10)
                    let a = -Double.pi * (0.15 + 0.7 * noise(n, 5))
                    let speed = 40 + 40 * noise(n, 6)
                    let x = p.centre + cos(a) * speed * age
                    let y = top + sin(a) * speed * age + 50 * age * age
                    ctx.fill(Path(ellipseIn: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2)),
                             with: .color(Color(hex: i % 2 == 0 ? p.ribbon : TinselPalette.gold).opacity(1 - age / 1.2)))
                }
            }
        }

        // The lid, with its bow: on top, or tossed off to lie on the floor
        // in front, away from the trunk.
        let e = easeInOut(k)
        let from = CGPoint(x: p.centre, y: top - 3.5)
        let to = CGPoint(x: p.centre + p.lidSide * 16, y: Tree.ground + 9)
        var lid = ctx
        lid.translateBy(x: lerp(from.x, to.x, e), y: lerp(from.y, to.y, e) - 36 * sin(.pi * e))
        lid.rotate(by: .degrees(Double(p.lidSide) * (8 * e + 360 * easeOut(k))))  // a full turn in the air
        let lidRect = CGRect(x: -p.width / 2 - 2, y: -3.5, width: p.width + 4, height: 7)
        lid.fill(Path(lidRect), with: .color(wrap))
        lid.fill(Path(lidRect), with: .color(.black.opacity(0.12)))
        lid.fill(Path(CGRect(x: -3, y: -3.5, width: 6, height: 7)), with: .color(ribbon))
        lid.stroke(Path(lidRect), with: .color(.black.opacity(0.25)), lineWidth: 0.8)
        for side in [-1.0, 1.0] {
            var loop = lid
            loop.translateBy(x: 0, y: -4)
            loop.rotate(by: .degrees(side * -25))
            let ring = Path(ellipseIn: CGRect(x: side < 0 ? -10 : 0, y: -3.5, width: 10, height: 7))
            loop.fill(ring, with: .color(ribbon))
            loop.stroke(ring, with: .color(.black.opacity(0.25)), lineWidth: 0.6)
        }
        lid.fill(Path(ellipseIn: CGRect(x: -2.5, y: -6.5, width: 5, height: 5)), with: .color(ribbon))
    }

    // MARK: Surprises

    /// A snowman to the left of the tree, rising out of the floor on the 17th.
    private func snowman(_ ctx: GraphicsContext, arrived a: Double, dark: Bool) {
        guard a > 0 else { return }
        var c = ctx
        c.translateBy(x: 42, y: Tree.ground)
        c.scaleBy(x: 1, y: easeOutBack(a))
        c.translateBy(x: 0, y: -Tree.ground)
        let snow = Color(hex: dark ? 0xE6ECF0 : 0xFFFFFF)
        let shadow = Color(hex: 0x9FB0BC)
        let stick = Color(hex: 0x6B4A2F)
        for (y, r) in [(390.0, 20.0), (359.0, 14.0), (336.0, 10.0)] as [(CGFloat, CGFloat)] {
            let ball = Path(ellipseIn: CGRect(x: 42 - r, y: y - r, width: r * 2, height: r * 2))
            c.fill(ball, with: .color(snow))
            c.stroke(ball, with: .color(shadow), lineWidth: 1)
        }
        var arms = Path()
        arms.move(to: CGPoint(x: 29, y: 357)); arms.addLine(to: CGPoint(x: 14, y: 344))
        arms.move(to: CGPoint(x: 55, y: 357)); arms.addLine(to: CGPoint(x: 70, y: 345))
        arms.move(to: CGPoint(x: 66, y: 348)); arms.addLine(to: CGPoint(x: 70, y: 340))
        c.stroke(arms, with: .color(stick), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        for p in [CGPoint(x: 38.5, y: 333), CGPoint(x: 45.5, y: 333),
                  CGPoint(x: 42, y: 354), CGPoint(x: 42, y: 361), CGPoint(x: 42, y: 383)] {
            c.fill(Path(ellipseIn: CGRect(x: p.x - 1.3, y: p.y - 1.3, width: 2.6, height: 2.6)),
                   with: .color(Color(hex: 0x222222)))
        }
        var nose = Path()
        nose.move(to: CGPoint(x: 42, y: 336)); nose.addLine(to: CGPoint(x: 52, y: 338.5))
        nose.addLine(to: CGPoint(x: 42, y: 339)); nose.closeSubpath()
        c.fill(nose, with: .color(Color(hex: 0xF28C28)))
        let scarf = Color(hex: 0xC8102E)
        c.fill(Path(roundedRect: CGRect(x: 32, y: 344, width: 20, height: 5), cornerRadius: 2), with: .color(scarf))
        c.fill(Path(roundedRect: CGRect(x: 44, y: 346, width: 5, height: 13), cornerRadius: 1.5), with: .color(scarf))
        // Near-black in light mode; a charcoal with a pale edge in dark,
        // where black vanished into the night background.
        let hat = Color(hex: dark ? 0x4A4E57 : 0x1E1E24)
        let brim = Path(CGRect(x: 32, y: 325, width: 20, height: 2.5))
        let crown = Path(CGRect(x: 35.5, y: 313, width: 13, height: 12.5))
        c.fill(brim, with: .color(hat))
        c.fill(crown, with: .color(hat))
        if dark {
            c.stroke(brim, with: .color(.white.opacity(0.35)), lineWidth: 0.6)
            c.stroke(crown, with: .color(.white.opacity(0.35)), lineWidth: 0.6)
        }
        c.fill(Path(CGRect(x: 35.5, y: 321, width: 13, height: 2.2)), with: .color(scarf))
    }

    /// A night window with snow outside and a sill, faded in by `a`. The
    /// glass and sill are in scene points; `seed` scatters its stars.
    private func window(_ c: GraphicsContext, glass: CGRect, sill: CGRect, seed: Double, dark: Bool) {
        c.fill(Path(glass), with: .color(Color(hex: dark ? 0x0C1A2E : 0x24405E)))
        for i in 0..<6 {
            let n = Double(i) + seed
            let x = glass.minX + 6 + (glass.width - 12) * noise(n, 7)
            let y = glass.minY + 6 + (glass.height - 24) * noise(n, 8)
            c.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 1.8, height: 1.8)), with: .color(.white.opacity(0.85)))
        }
        // Snow on the ground outside.
        c.fill(Path(CGRect(x: glass.minX, y: glass.maxY - 12, width: glass.width, height: 12)),
               with: .color(Color(hex: 0xDDE6EE)))
        let wood = Color(hex: dark ? 0xC9BBA4 : 0xF4EEE4)
        let edge = Color(hex: 0x9C8E78)
        var bars = Path()
        bars.move(to: CGPoint(x: glass.midX, y: glass.minY)); bars.addLine(to: CGPoint(x: glass.midX, y: glass.maxY))
        bars.move(to: CGPoint(x: glass.minX, y: glass.midY)); bars.addLine(to: CGPoint(x: glass.maxX, y: glass.midY))
        c.stroke(bars, with: .color(wood), lineWidth: 2.5)
        c.stroke(Path(glass), with: .color(wood), lineWidth: 4)
        c.stroke(Path(glass.insetBy(dx: -2, dy: -2)), with: .color(edge.opacity(0.6)), lineWidth: 0.6)
        c.fill(Path(roundedRect: sill, cornerRadius: 1.5), with: .color(wood))
        c.stroke(Path(roundedRect: sill, cornerRadius: 1.5), with: .color(edge), lineWidth: 0.8)
    }

    /// The window at the top left, with a mug of cocoa steaming on its sill,
    /// fading in on the 19th. Larger than the one on the right, so the mug
    /// reads at a glance.
    private func cocoaWindow(_ ctx: GraphicsContext, arrived a: Double, t: Double, dark: Bool) {
        guard a > 0 else { return }
        var c = ctx
        c.opacity = a
        let sill = CGRect(x: 6, y: 104, width: 90, height: 7)
        window(c, glass: CGRect(x: 14, y: 22, width: 74, height: 82), sill: sill, seed: 0, dark: dark)

        // The mug, with cocoa in it and a handle on the right.
        let mug = CGRect(x: 56, y: sill.minY - 18, width: 18, height: 18)
        var handle = Path()
        handle.addEllipse(in: CGRect(x: mug.maxX - 4, y: mug.minY + 4, width: 10, height: 10))
        c.stroke(handle, with: .color(Color(hex: 0xB03A2E)), lineWidth: 2.4)
        c.fill(Path(roundedRect: mug, cornerRadius: 3), with: .color(Color(hex: 0xC0392B)))
        c.fill(Path(CGRect(x: mug.minX, y: mug.minY + 8, width: mug.width, height: 3)),
               with: .color(.white.opacity(0.85)))
        c.fill(Path(ellipseIn: CGRect(x: mug.minX + 1, y: mug.minY - 2, width: mug.width - 2, height: 4.5)),
               with: .color(Color(hex: 0x5A3420)))
        // Steam, three wisps rising and fading.
        for i in 0..<3 {
            var wisp = Path()
            let x0 = mug.midX - 5 + CGFloat(i) * 5
            for j in 0...18 {
                let h = CGFloat(j)
                let p = CGPoint(x: x0 + 1.8 * sin(Double(h) * 0.45 - t * 2.5 + Double(i) * 2),
                                y: mug.minY - 3 - h * 1.4)
                if j == 0 { wisp.move(to: p) } else { wisp.addLine(to: p) }
            }
            c.stroke(wisp, with: .linearGradient(
                Gradient(colors: [Color(white: dark ? 0.9 : 0.55).opacity(0.6), .clear]),
                startPoint: CGPoint(x: x0, y: mug.minY - 3), endPoint: CGPoint(x: x0, y: mug.minY - 28)),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
    }

    /// A second window at the top right, the day after the cocoa, so the
    /// first one isn't alone on the wall: smaller and set lower, with a
    /// poinsettia in a terracotta pot on its sill.
    private func poinsettiaWindow(_ ctx: GraphicsContext, arrived a: Double, dark: Bool) {
        guard a > 0 else { return }
        var c = ctx
        c.opacity = a
        let sill = CGRect(x: 298, y: 124, width: 72, height: 6)
        window(c, glass: CGRect(x: 306, y: 58, width: 56, height: 66), sill: sill, seed: 40, dark: dark)

        // The pot, narrower at the foot, with a rim.
        let base = CGPoint(x: 322, y: sill.minY)
        var pot = Path()
        pot.move(to: CGPoint(x: base.x - 6.5, y: base.y - 11))
        pot.addLine(to: CGPoint(x: base.x + 6.5, y: base.y - 11))
        pot.addLine(to: CGPoint(x: base.x + 4.5, y: base.y))
        pot.addLine(to: CGPoint(x: base.x - 4.5, y: base.y))
        pot.closeSubpath()
        c.fill(pot, with: .color(Color(hex: 0xB8613A)))
        c.fill(Path(CGRect(x: base.x - 7.5, y: base.y - 13, width: 15, height: 3)),
               with: .color(Color(hex: 0xC97448)))

        // Green leaves underneath, red bracts over them in a star, and the
        // small yellow flowers in the middle.
        let heart = CGPoint(x: base.x, y: base.y - 19)
        func petal(_ angle: Double, length: CGFloat, width: CGFloat, colour: Color) {
            var p = c
            p.translateBy(x: heart.x, y: heart.y)
            p.rotate(by: .degrees(angle))
            p.fill(Path(ellipseIn: CGRect(x: 0, y: -width / 2, width: length, height: width)), with: .color(colour))
        }
        for i in 0..<5 {
            petal(Double(i) * 72 + 36, length: 11, width: 5.5, colour: Color(hex: dark ? 0x2F6A45 : 0x2E7446))
        }
        for i in 0..<6 {
            petal(Double(i) * 60 - 90, length: 10, width: 5, colour: Color(hex: 0xC8102E))
        }
        for (dx, dy) in [(-1.2, -0.8), (1.3, -0.5), (0.0, 1.2)] as [(CGFloat, CGFloat)] {
            c.fill(Path(ellipseIn: CGRect(x: heart.x + dx - 1, y: heart.y + dy - 1, width: 2, height: 2)),
                   with: .color(Color(hex: 0xF2C14E)))
        }
    }

    /// Two rabbits on a plaid blanket at the front left, dropping onto it on
    /// the 23rd.
    private func picnic(_ ctx: GraphicsContext, arrived a: Double, dark: Bool) {
        guard a > 0 else { return }
        var c = ctx
        c.opacity = min(a * 3, 1)
        // Out on the floor, clear of the snowman's base.
        let tl = CGPoint(x: 40, y: 413), tr = CGPoint(x: 118, y: 413)
        let bl = CGPoint(x: 32, y: 433), br = CGPoint(x: 126, y: 433)
        var blanket = Path()
        blanket.move(to: tl); blanket.addLine(to: tr); blanket.addLine(to: br); blanket.addLine(to: bl)
        blanket.closeSubpath()
        c.fill(blanket, with: .color(Color(hex: 0xB03A2E)))
        var plaid = Path()
        for f in [0.33, 0.66] {
            plaid.move(to: CGPoint(x: lerp(tl.x, bl.x, f), y: lerp(tl.y, bl.y, f)))
            plaid.addLine(to: CGPoint(x: lerp(tr.x, br.x, f), y: lerp(tr.y, br.y, f)))
        }
        for f in [0.2, 0.4, 0.6, 0.8] {
            plaid.move(to: CGPoint(x: lerp(tl.x, tr.x, f), y: tl.y))
            plaid.addLine(to: CGPoint(x: lerp(bl.x, br.x, f), y: bl.y))
        }
        c.stroke(plaid, with: .color(Color(hex: 0xF4E9D8).opacity(0.7)), lineWidth: 2)
        c.stroke(plaid, with: .color(Color(hex: 0x1E5232)), lineWidth: 0.8)

        let drop = 40 * pow(1 - a, 2)
        rabbit(c, centre: CGPoint(x: 62, y: 410 - drop), height: 20,
               colour: Color(hex: dark ? 0xB89A80 : 0x8B6F5A), facingRight: true)
        rabbit(c, centre: CGPoint(x: 96, y: 411 - drop * 1.3), height: 18,
               colour: Color(hex: dark ? 0xE0D3C4 : 0xB9A794), facingRight: false)
    }

    /// On the 28th a rabbit hops in from the right, and the candy cane that
    /// has hung on the tree all month ends up in its paws.
    private func thief(_ ctx: GraphicsContext, arrived a: Double, dark: Bool) {
        guard a > 0 else { return }
        let hop = min(a / 0.6, 1)
        let x = lerp(420, 340, easeOut(hop))
        let lift = hop < 1 ? 10 * abs(sin(hop * 3 * .pi)) : 0
        rabbit(ctx, centre: CGPoint(x: x, y: Tree.ground - 12 - lift), height: 24,
               colour: Color(hex: dark ? 0xCDBBA8 : 0x9C7B62), facingRight: false)
        guard a >= 0.6 else { return }
        let grab = easeInOut(min((a - 0.6) / 0.4, 1))
        let paws = CGPoint(x: 326, y: 380)
        let p = CGPoint(x: lerp(Tree.cane.x, paws.x, grab),
                        y: lerp(Tree.cane.y, paws.y, grab) - 14 * sin(.pi * grab))
        candyCane(ctx, at: p, angle: -25 * grab)
    }

    /// The hare symbol, as on the widget. It faces right as drawn.
    private func rabbit(_ ctx: GraphicsContext, centre: CGPoint, height: CGFloat,
                        colour: Color, facingRight: Bool) {
        var image = ctx.resolve(Image(systemName: "hare.fill"))
        image.shading = .color(colour)
        let width = height * 1.25
        var c = ctx
        c.translateBy(x: centre.x, y: centre.y)
        if !facingRight { c.scaleBy(x: -1, y: 1) }
        c.draw(image, in: CGRect(x: -width / 2, y: -height / 2, width: width, height: height))
    }
}
