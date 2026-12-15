//
//  TodayView.swift
//  Furling
//
//  The app exists mainly to hold the HealthKit permission the widget relies
//  on, so it stays deliberately thin: one number and a note about where that
//  number came from.
//

import SwiftUI
import UIKit
import WidgetKit

extension Color {
    /// Off-white and off-black rather than the system's pure values.
    /// Note this departs from `systemBackground`; on OLED the dark variant
    /// no longer switches pixels fully off.
    static let furlingBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.078, green: 0.094, blue: 0.114, alpha: 1)  // #14181D
            : UIColor(red: 0.953, green: 0.957, blue: 0.965, alpha: 1)  // #F3F4F6
    })

    /// The orange for health errors. System orange is too faint on the soft
    /// orange Halloween background, so light mode gets a burnt orange (about
    /// 4.3:1 against that peach, 5:1 against the usual off-white). Dark mode
    /// keeps the system's bright orange, which a darker one would lose against.
    static let furlingWarning = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor.systemOrange
            : UIColor(red: 0.65, green: 0.245, blue: 0.0, alpha: 1)  // #A63E00
    })
}

struct TodayView: View {
    @Environment(\.scenePhase) private var scenePhase

    @State private var reading: DistanceStore.Reading = .live(0)
    @State private var yesterday: Double?
    @State private var authProblem: String?
    @State private var showingSettings = false
    @State private var burstStart: Date?
    @State private var screenSize = CGSize.zero
    @State private var leavesStart: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Long-pressing the countdown caption pretends it is 31 October, so
    /// Halloween can be tried out in advance. Left in the shipped app on
    /// purpose, and not announced.
    @State private var previewHalloween = false
    /// Long-pressing the number offers a December day, or 1 January, to
    /// pretend it is, so the tree can be seen on any day in advance. Left in
    /// the shipped app on purpose like the Halloween one, and not announced.
    /// 1...31 is that day of December; 32 is 1 January.
    @State private var pretendDay: Int?
    @State private var choosingPretendDay = false
    /// December's tree: when this opening's animation started, and the
    /// first day whose ornament falls in it.
    @State private var treeStart: Date?
    @State private var treeFirstFalling = 1

    /// Today, unless the caption or the number has been long-pressed.
    private var shownDate: Date {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: Date())
        if previewHalloween {
            return calendar.date(from: DateComponents(year: year, month: 10, day: 31, hour: 12)) ?? Date()
        }
        if let pretendDay {
            let parts = pretendDay > 31
                ? DateComponents(year: year + 1, month: 1, day: 1, hour: 12)
                : DateComponents(year: year, month: 12, day: pretendDay, hour: 12)
            return calendar.date(from: parts) ?? Date()
        }
        return Date()
    }

    private var decemberDay: Int? { DecemberTinsel.dayOfDecember(shownDate) }

    /// October gets the candy corn and a soft orange background.
    private var isOctober: Bool {
        OctoberOrnament.dayOfOctober(shownDate) != nil
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Spacer()
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Settings")
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Spacer()

            Text("Today")
                .font(.footnote.weight(.semibold))
                .kerning(1.6)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            Text(String(format: "%.2f", reading.miles))
                .font(.system(size: 88, weight: .light, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(.default, value: reading)
                .onLongPressGesture { choosingPretendDay = true }

            Text("miles walked")
                .font(.title3)
                .foregroundStyle(.secondary)

            // No unit here — "miles walked" directly above already says it.
            //
            // Zero is hidden as well as nil. HealthKit answers an unauthorised
            // or empty read with "no data", which the query treats as a real
            // zero — correct for today, but for yesterday it can't be told
            // apart from a day you genuinely didn't walk. Rather than assert
            // either, say nothing.
            Group {
                if let yesterday, yesterday > 0 {
                    Text("yesterday " + String(format: "%.2f", yesterday))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .monospacedDigit()
                        .padding(.top, 10)
                        .transition(.opacity)
                }
            }
            .animation(.default, value: yesterday)

            Spacer()

            // In the stack rather than floating over it, so the two Spacers
            // share whatever room is left and the number sits clear of the
            // candy corn on any screen size. Present only in October.
            if isOctober {
                OctoberOrnamentView(
                    date: shownDate,
                    burstStart: burstStart,
                    screen: screenSize,
                    onCaptionLongPress: { previewHalloween.toggle() })
                    .padding(.top, 8)
            }

            status
                .font(.footnote)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .frame(minHeight: 40)
                .padding(.bottom, 24)

            // In November, room kept for the hedge and the leaves piling on
            // it, so the number centres in the open space above them. A
            // spacer of its own rather than padding on `status`: when there
            // is nothing to report, `status` is empty and its padding goes
            // with it.
            if NovemberLeaves.dayOfNovember(shownDate) != nil {
                Color.clear.frame(height: 110)
            }
            // The same for December's tree, which is taller.
            if decemberDay != nil {
                Color.clear.frame(height: DecemberTinsel.reservedHeight(width: screenSize.width))
            }
        }
        .frame(maxWidth: .infinity)
        // The confetti spreads itself across this whole view, so it needs this
        // view's size and a coordinate space to locate the candy corn within.
        .overlay {
            if let leavesStart, let day = NovemberLeaves.dayOfNovember(Date()) {
                FallingLeaves(day: day,
                              ballot: NovemberLeaves.isElectionDay(leavesStart),
                              thanksgiving: NovemberLeaves.isThanksgiving(leavesStart),
                              blackFriday: NovemberLeaves.isBlackFriday(leavesStart),
                              still: reduceMotion,
                              start: leavesStart)
                    .id(leavesStart)
            }
        }
        .coordinateSpace(name: OctoberOrnament.screenSpace)
        .onGeometryChange(for: CGSize.self) { $0.size } action: { screenSize = $0 }
        .background {
            seasonalBackground
                .ignoresSafeArea()
            // Shown even under Reduce Motion: a hedge that stands still is fine.
            if NovemberLeaves.dayOfNovember(shownDate) != nil {
                NovemberHedge()
            }
            if let treeStart, let decemberDay {
                TinselTree(day: decemberDay, firstFalling: treeFirstFalling,
                           still: reduceMotion, start: treeStart)
                    .id(treeStart)
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $choosingPretendDay) {
            PretendDayPicker(day: $pretendDay)
        }
        .onChange(of: pretendDay) {
            previewHalloween = false
            celebrate()
        }
        .task {
            celebrate()
            await begin()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                celebrate()
                Task { await load() }
            } else {
                // Clear November's pile on the way out, before iOS takes the
                // snapshot it shows on return, so the app reopens on a bare
                // hedge rather than flashing yesterday's leaves.
                leavesStart = nil
                // December's tree stays, but set back to before today's
                // ornament falls, which is what the next opening replays.
                if let decemberDay {
                    treeFirstFalling = decemberDay
                    treeStart = .distantFuture
                }
            }
            // Only a real day is remembered, never a pretend one.
            if phase == .background, pretendDay == nil, previewHalloween == false,
               let stamp = DecemberTinsel.stamp(Date()) {
                UserDefaults.standard.set(stamp, forKey: DecemberTinsel.lastSeenKey)
            }
        }
    }

    /// Each time the app opens on Halloween, set off the burst.
    private func celebrate() {
        if OctoberOrnament.isHalloween(Date()) { burstStart = Date() }
        // Under Reduce Motion nothing falls, but the leaf bag still shows.
        if NovemberLeaves.dayOfNovember(Date()) != nil { leavesStart = Date() }
        // The first opening in December drops every ornament so far, later
        // ones today's alone. A pretend day always drops them all. The last
        // day seen is written on the way out rather than here, since the
        // app can come through here twice as it launches.
        if let decemberDay {
            let lastSeen = pretendDay == nil
                ? DecemberTinsel.lastSeenDay(
                    stamp: UserDefaults.standard.object(forKey: DecemberTinsel.lastSeenKey) as? Int,
                    on: shownDate)
                : nil
            treeFirstFalling = DecemberTinsel.fallingDays(today: decemberDay, lastSeen: lastSeen).lowerBound
            treeStart = Date()
        } else {
            treeStart = nil
        }
    }

    /// Peach in October, wheat or rust in November, frost or winter night in
    /// December, the usual otherwise.
    private var seasonalBackground: Color {
        if isOctober { return .furlingOctoberBackground }
        if NovemberLeaves.dayOfNovember(shownDate) != nil { return .furlingNovemberBackground }
        if decemberDay != nil { return .furlingDecemberBackground }
        return .furlingBackground
    }

    /// Mirrors the widget's symbol vocabulary, with room here to explain.
    @ViewBuilder
    private var status: some View {
        switch reading {
        case .live:
            if let authProblem {
                Label(authProblem, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(Color.furlingWarning)
            }
        case .stale:
            Label("Showing the last reading from earlier today.",
                  systemImage: "clock.arrow.circlepath")
                .foregroundStyle(.secondary)
        case .unavailable:
            Label("Can't read Health data right now. Unlock the phone, or check Settings › Privacy & Security › Health › Furling.",
                  systemImage: "exclamationmark.triangle")
                .foregroundStyle(Color.furlingWarning)
        }
    }


    private func begin() async {
        do {
            try await DistanceStore.requestAuthorization()
        } catch {
            authProblem = error.localizedDescription
        }
        await DistanceStore.requestMotionAuthorization()
        await load()
    }

    private func load() async {
        reading = await DistanceStore.reading()
        yesterday = await DistanceStore.milesYesterday()
        WidgetCenter.shared.reloadAllTimelines()
    }
}

/// The day picker behind a long press on the number: today, the December
/// days when something new arrives, or 1 January to see it gone again.
private struct PretendDayPicker: View {
    @Binding var day: Int?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    row("today", nil)
                    ForEach(DecemberTinsel.eventDays, id: \.self) { d in row("\(d) December", d) }
                    row("1 January", 32)
                } header: {
                    Text("pretend it's").textCase(nil)
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func row(_ label: String, _ value: Int?) -> some View {
        Button {
            day = value
            dismiss()
        } label: {
            HStack {
                Text(label).foregroundStyle(.primary)
                Spacer()
                if day == value {
                    Image(systemName: "checkmark").foregroundStyle(.tint)
                }
            }
        }
    }
}

#Preview {
    TodayView()
}
