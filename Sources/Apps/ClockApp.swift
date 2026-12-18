import SwiftUI
import AudioToolbox

struct ClockApp: View {
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case 0: WorldClockView()
                case 1: AlarmView()
                case 2: StopwatchView()
                default: TimerView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            TabBar6(items: [
                (title: "World Clock", icon: "globe"),
                (title: "Alarm", icon: "alarm"),
                (title: "Stopwatch", icon: "stopwatch"),
                (title: "Timer", icon: "timer"),
            ], selection: $tab)
        }
    }
}

private let darkBackground = LinearGradient(colors: [Color(hex: 0x2B2B2B), Color(hex: 0x0E0E0E)], startPoint: .top, endPoint: .bottom)

// MARK: - World Clock

struct WorldClockView: View {
    private let cities: [(name: String, zone: String)] = [
        ("Cupertino", "America/Los_Angeles"),
        ("New York", "America/New_York"),
        ("London", "Europe/London"),
        ("Tokyo", "Asia/Tokyo"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            NavBar(title: "World Clock", style: .black,
                   leading: AnyView(BarButton(title: "Edit", style: .black) {}),
                   trailing: AnyView(BarButton(title: "", style: .black, systemImage: "plus") {}))
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(cities.indices, id: \.self) { i in
                            let city = cities[i]
                            let tz = TimeZone(identifier: city.zone) ?? .current
                            HStack(spacing: 14) {
                                AnalogClock(date: ctx.date, timeZone: tz)
                                    .frame(width: 64, height: 64)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(city.name).font(Helvetica.bold(20)).foregroundColor(.white)
                                    Text(Self.dayLabel(ctx.date, tz)).font(Helvetica.regular(14)).foregroundColor(Color(hex: 0xA8A8A8))
                                }
                                Spacer()
                                Text(Self.digital(ctx.date, tz)).font(Helvetica.light(24)).foregroundColor(.white)
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 88)
                            .overlay(alignment: .bottom) { Color.white.opacity(0.08).frame(height: 1) }
                        }
                    }
                }
            }
            .background(darkBackground)
        }
    }

    static func digital(_ date: Date, _ tz: TimeZone) -> String {
        let f = DateFormatter()
        f.timeZone = tz
        f.dateFormat = "h:mm a"
        return f.string(from: date)
    }

    static func dayLabel(_ date: Date, _ tz: TimeZone) -> String {
        var there = Calendar(identifier: .gregorian)
        there.timeZone = tz
        var here = Calendar(identifier: .gregorian)
        here.timeZone = .current
        let plain = Calendar(identifier: .gregorian)
        let a = plain.date(from: there.dateComponents([.year, .month, .day], from: date)) ?? date
        let b = plain.date(from: here.dateComponents([.year, .month, .day], from: date)) ?? date
        let diff = plain.dateComponents([.day], from: b, to: a).day ?? 0
        let day = diff == 0 ? "Today" : (diff > 0 ? "Tomorrow" : "Yesterday")
        let hours = (tz.secondsFromGMT(for: date) - TimeZone.current.secondsFromGMT(for: date)) / 3600
        if hours == 0 { return day }
        return hours > 0 ? "\(day), +\(hours)HRS" : "\(day), \(hours)HRS"
    }
}

struct AnalogClock: View {
    let date: Date
    let timeZone: TimeZone

    private var parts: (hour: Int, minute: Int, second: Int) {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let c = cal.dateComponents([.hour, .minute, .second], from: date)
        return (c.hour ?? 0, c.minute ?? 0, c.second ?? 0)
    }

    var body: some View {
        let p = parts
        let night = p.hour < 6 || p.hour >= 18
        Canvas { ctx, size in
            let r = min(size.width, size.height) / 2 - 1
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let face = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
            ctx.fill(face, with: .linearGradient(
                Gradient(colors: night ? [Color(hex: 0x3A3A3A), .black] : [.white, Color(hex: 0xDADADA)]),
                startPoint: CGPoint(x: center.x, y: center.y - r),
                endPoint: CGPoint(x: center.x, y: center.y + r)))
            ctx.stroke(face, with: .color(night ? Color(hex: 0x777777) : Color(hex: 0x9A9A9A)), lineWidth: 1.5)

            let ink: Color = night ? .white : .black

            func point(_ length: CGFloat, _ fraction: Double) -> CGPoint {
                let a = fraction * 2 * Double.pi
                return CGPoint(x: center.x + CGFloat(sin(a)) * length, y: center.y - CGFloat(cos(a)) * length)
            }

            for i in 0..<12 {
                let major = i % 3 == 0
                var tick = Path()
                tick.move(to: point(r * (major ? 0.72 : 0.8), Double(i) / 12))
                tick.addLine(to: point(r * 0.9, Double(i) / 12))
                ctx.stroke(tick, with: .color(ink.opacity(0.8)), lineWidth: major ? 2 : 1)
            }

            let gc = ctx
            func hand(_ length: CGFloat, _ fraction: Double, _ width: CGFloat, _ color: Color) {
                var path = Path()
                path.move(to: point(-length * 0.15, fraction))
                path.addLine(to: point(length, fraction))
                gc.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
            }

            let hourFraction = (Double(p.hour % 12) + Double(p.minute) / 60) / 12
            let minuteFraction = (Double(p.minute) + Double(p.second) / 60) / 60
            hand(r * 0.5, hourFraction, 3.5, ink)
            hand(r * 0.75, minuteFraction, 2.5, ink)
            hand(r * 0.82, Double(p.second) / 60, 1, Color(hex: 0xE0281E))
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 2.5, y: center.y - 2.5, width: 5, height: 5)),
                     with: .color(Color(hex: 0xE0281E)))
        }
    }
}

// MARK: - Alarm

struct AlarmView: View {
    var body: some View {
        VStack(spacing: 0) {
            NavBar(title: "Alarm", style: .black,
                   leading: AnyView(BarButton(title: "Edit", style: .black) {}),
                   trailing: AnyView(BarButton(title: "", style: .black, systemImage: "plus") {}))
            ZStack {
                darkBackground
                Text("No Alarms")
                    .font(Helvetica.bold(22))
                    .foregroundColor(Color(hex: 0x6A6A6A))
                    .embossedDark()
            }
        }
    }
}

// MARK: - Stopwatch

struct StopwatchView: View {
    @State private var running = false
    @State private var startDate: Date?
    @State private var accumulated: TimeInterval = 0
    @State private var laps: [TimeInterval] = []

    var body: some View {
        VStack(spacing: 0) {
            NavBar(title: "Stopwatch", style: .black)
            TimelineView(.periodic(from: .now, by: running ? 0.05 : 60)) { ctx in
                let total = elapsed(at: ctx.date)
                let lapsTotal = laps.reduce(0, +)
                VStack(spacing: 0) {
                    VStack(spacing: 2) {
                        Text(Self.format(total))
                            .font(Helvetica.light(58))
                            .monospacedDigit()
                            .foregroundColor(Color(hex: 0x222222))
                            .embossedLight()
                        Text(Self.format(total - lapsTotal))
                            .font(Helvetica.regular(18))
                            .monospacedDigit()
                            .foregroundColor(Color(hex: 0x666666))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 130)
                    .background(LinearGradient(colors: [Color(hex: 0xF7F7F7), Color(hex: 0xC9CDD3)], startPoint: .top, endPoint: .bottom))

                    HStack(spacing: 12) {
                        bigButton(running ? "Stop" : "Start",
                                  colors: running ? [Color(hex: 0xF07070), Color(hex: 0xC41E1E)] : [Color(hex: 0x8BE07A), Color(hex: 0x2E9E1E)]) {
                            toggle(at: ctx.date)
                        }
                        bigButton(running ? "Lap" : "Reset",
                                  colors: [Color(hex: 0x9A9EA5), Color(hex: 0x5A5F67)]) {
                            lapOrReset(at: ctx.date)
                        }
                    }
                    .padding(12)
                    .background(Color(hex: 0x262626))

                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(Array(laps.enumerated()), id: \.offset) { index, lap in
                                HStack {
                                    Text("Lap \(laps.count - index)").font(Helvetica.bold(17))
                                    Spacer()
                                    Text(Self.format(lap)).font(Helvetica.regular(17)).monospacedDigit()
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 44)
                                .overlay(alignment: .bottom) { Color(hex: 0xE0E0E0).frame(height: 1) }
                            }
                        }
                    }
                    .background(Color.white)
                }
            }
        }
    }

    private func elapsed(at date: Date) -> TimeInterval {
        accumulated + (startDate.map { date.timeIntervalSince($0) } ?? 0)
    }

    private func toggle(at date: Date) {
        if running {
            accumulated = elapsed(at: Date())
            startDate = nil
        } else {
            startDate = Date()
        }
        running.toggle()
    }

    private func lapOrReset(at date: Date) {
        if running {
            let total = elapsed(at: Date())
            laps.insert(total - laps.reduce(0, +), at: 0)
        } else {
            accumulated = 0
            laps = []
        }
    }

    private func bigButton(_ title: String, colors: [Color], action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Helvetica.bold(20))
                .foregroundColor(.white)
                .embossedDark()
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.6), lineWidth: 1))
        }
        .buttonStyle(DimPressStyle())
    }

    static func format(_ t: TimeInterval) -> String {
        let tenths = Int((max(0, t) * 10).rounded(.down))
        return String(format: "%02d:%02d.%d", tenths / 600, (tenths / 10) % 60, tenths % 10)
    }
}

// MARK: - Timer

struct TimerView: View {
    @State private var hours = 0
    @State private var minutes = 1
    @State private var endDate: Date?
    @State private var finished = false

    var body: some View {
        VStack(spacing: 0) {
            NavBar(title: "Timer", style: .black)
            ZStack {
                darkBackground
                VStack(spacing: 22) {
                    if let endDate {
                        TimelineView(.periodic(from: .now, by: 0.25)) { ctx in
                            let remaining = max(0, endDate.timeIntervalSince(ctx.date))
                            Text(Self.format(remaining))
                                .font(Helvetica.light(64))
                                .monospacedDigit()
                                .foregroundColor(.white)
                                .onChange(of: remaining <= 0) { done in
                                    if done { finish() }
                                }
                        }
                        .frame(height: 216)
                    } else {
                        HStack(spacing: 0) {
                            Picker("Hours", selection: $hours) {
                                ForEach(0..<24, id: \.self) { Text("\($0) hours").tag($0) }
                            }
                            .pickerStyle(.wheel)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            Picker("Minutes", selection: $minutes) {
                                ForEach(0..<60, id: \.self) { Text("\($0) min").tag($0) }
                            }
                            .pickerStyle(.wheel)
                            .frame(maxWidth: .infinity)
                            .clipped()
                        }
                        .frame(height: 216)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.black, lineWidth: 2))
                        .environment(\.colorScheme, .light)
                    }

                    Button {
                        if endDate == nil {
                            let seconds = TimeInterval(hours * 3600 + minutes * 60)
                            guard seconds > 0 else { return }
                            finished = false
                            endDate = Date().addingTimeInterval(seconds)
                        } else {
                            endDate = nil
                        }
                    } label: {
                        Text(endDate == nil ? "Start" : "Cancel")
                            .font(Helvetica.bold(20))
                            .foregroundColor(.white)
                            .embossedDark()
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(LinearGradient(colors: endDate == nil
                                                     ? [Color(hex: 0x8BE07A), Color(hex: 0x2E9E1E)]
                                                     : [Color(hex: 0xF07070), Color(hex: 0xC41E1E)],
                                                     startPoint: .top, endPoint: .bottom)))
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.6), lineWidth: 1))
                    }
                    .buttonStyle(DimPressStyle())

                    if finished {
                        Text("Timer Done!")
                            .font(Helvetica.bold(20))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .padding(16)
            }
        }
    }

    private func finish() {
        endDate = nil
        finished = true
        AudioServicesPlaySystemSound(1005)
    }

    static func format(_ t: TimeInterval) -> String {
        let s = Int(t.rounded(.up))
        return String(format: "%d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60)
    }
}
