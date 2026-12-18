import SwiftUI

enum AppID: String, CaseIterable, Identifiable {
    case messages, calendar, photos, camera, weather, clock, maps, notes, calculator, reminders, settings, appStore
    case phone, mail, safari, music

    var id: String { rawValue }
}

struct AppInfo: Identifiable {
    let id: AppID
    let name: String
    let colors: [Color]
    let symbol: String
    var glyphColor: Color = .white
}

enum AppCatalog {
    static let grid: [AppInfo] = [
        AppInfo(id: .messages, name: "Messages", colors: [Color(hex: 0x9BE36A), Color(hex: 0x2FA61E)], symbol: "message.fill"),
        AppInfo(id: .calendar, name: "Calendar", colors: [.white, Color(hex: 0xDADADA)], symbol: "calendar"),
        AppInfo(id: .photos, name: "Photos", colors: [Color(hex: 0xFFE07A), Color(hex: 0xF39C12)], symbol: "camera.macro"),
        AppInfo(id: .camera, name: "Camera", colors: [Color(hex: 0xD5DAE1), Color(hex: 0x7D8590)], symbol: "camera.fill", glyphColor: Color(hex: 0x2B2B2B)),
        AppInfo(id: .weather, name: "Weather", colors: [Color(hex: 0x6BC0FA), Color(hex: 0x1A6FD0)], symbol: "cloud.sun.fill"),
        AppInfo(id: .clock, name: "Clock", colors: [Color(hex: 0x4A4A4A), Color(hex: 0x050505)], symbol: "clock"),
        AppInfo(id: .maps, name: "Maps", colors: [Color(hex: 0xB4E39C), Color(hex: 0x4C9A3A)], symbol: "map.fill"),
        AppInfo(id: .notes, name: "Notes", colors: [Color(hex: 0xFFF29A), Color(hex: 0xF2C94C)], symbol: "note.text", glyphColor: Color(hex: 0x8A6A1A)),
        AppInfo(id: .calculator, name: "Calculator", colors: [Color(hex: 0x6A6A6A), Color(hex: 0x1F1F1F)], symbol: "plus.forwardslash.minus", glyphColor: Color(hex: 0xFFA24D)),
        AppInfo(id: .reminders, name: "Reminders", colors: [.white, Color(hex: 0xD9D9D9)], symbol: "checklist", glyphColor: Color(hex: 0x555555)),
        AppInfo(id: .settings, name: "Settings", colors: [Color(hex: 0xC3C8CF), Color(hex: 0x6E7681)], symbol: "gearshape.fill", glyphColor: Color(hex: 0x3A3F46)),
        AppInfo(id: .appStore, name: "App Store", colors: [Color(hex: 0x6FBEFA), Color(hex: 0x1663D6)], symbol: "a.circle.fill"),
    ]

    static let dock: [AppInfo] = [
        AppInfo(id: .phone, name: "Phone", colors: [Color(hex: 0x9BE57A), Color(hex: 0x2F9E1E)], symbol: "phone.fill"),
        AppInfo(id: .mail, name: "Mail", colors: [Color(hex: 0x8ACBFA), Color(hex: 0x1E6FD8)], symbol: "envelope.fill"),
        AppInfo(id: .safari, name: "Safari", colors: [Color(hex: 0xF7F9FC), Color(hex: 0xB9C7D6)], symbol: "safari", glyphColor: Color(hex: 0x1E6FD8)),
        AppInfo(id: .music, name: "Music", colors: [Color(hex: 0xFFB060), Color(hex: 0xF2661A)], symbol: "music.note"),
    ]

    static func info(_ id: AppID) -> AppInfo {
        (grid + dock).first { $0.id == id } ?? grid[0]
    }
}

struct HomeScreenView: View {
    let wallpaper: Wallpaper
    let onOpen: (AppID, CGRect) -> Void
    let iconSize: CGFloat = 60

    var body: some View {
        ZStack {
            WallpaperView(wallpaper: wallpaper)
            VStack(spacing: 0) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 4), spacing: 22) {
                    ForEach(AppCatalog.grid) { app in
                        IconCell(app: app, size: iconSize, onOpen: onOpen)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.top, 18)
                Spacer()
                PageDots(count: 2, current: 0)
                    .padding(.bottom, 6)
                DockView(apps: AppCatalog.dock, iconSize: iconSize, onOpen: onOpen)
            }
        }
    }
}

struct IconPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.brightness(configuration.isPressed ? -0.3 : 0)
    }
}

struct IconCell: View {
    let app: AppInfo
    let size: CGFloat
    let onOpen: (AppID, CGRect) -> Void
    @State var frame: CGRect = .zero

    var body: some View {
        Button {
            onOpen(app.id, frame)
        } label: {
            VStack(spacing: 5) {
                AppIconView(app: app, size: size)
                    .background(
                        GeometryReader { g in
                            Color.clear
                                .onAppear { frame = g.frame(in: .global) }
                                .onChange(of: g.frame(in: .global)) { frame = $0 }
                        }
                    )
                Text(app.name)
                    .font(Helvetica.bold(11))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.85), radius: 1, x: 0, y: 1)
                    .lineLimit(1)
            }
        }
        .buttonStyle(IconPressStyle())
    }
}

struct AppIconView: View {
    let app: AppInfo
    let size: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
        ZStack {
            shape.fill(LinearGradient(colors: app.colors, startPoint: .top, endPoint: .bottom))
            glyph
            // The famous iOS 6 glossy shine.
            Ellipse()
                .fill(LinearGradient(colors: [Color.white.opacity(0.6), Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom))
                .frame(width: size * 1.7, height: size * 1.05)
                .offset(y: -size * 0.52)
        }
        .frame(width: size, height: size)
        .clipShape(shape)
        .overlay(shape.stroke(Color.white.opacity(0.3), lineWidth: 0.6))
        .shadow(color: .black.opacity(0.55), radius: 2, x: 0, y: 2)
    }

    @ViewBuilder
    private var glyph: some View {
        if app.id == .calendar {
            CalendarIconFace(size: size)
        } else {
            Image(systemName: app.symbol)
                .font(.system(size: size * 0.48, weight: .semibold))
                .foregroundColor(app.glyphColor)
                .shadow(color: .black.opacity(0.35), radius: 0.5, x: 0, y: -0.5)
        }
    }
}

struct CalendarIconFace: View {
    let size: CGFloat

    var body: some View {
        let now = Date()
        VStack(spacing: 0) {
            Text(now, format: .dateTime.weekday(.wide))
                .font(Helvetica.bold(size * 0.14))
                .foregroundColor(Color(hex: 0x7A7A7A))
            Text(now, format: .dateTime.day())
                .font(Helvetica.bold(size * 0.5))
                .foregroundColor(Color(hex: 0x1E1E1E))
        }
        .offset(y: size * 0.03)
    }
}

struct PageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Circle()
                    .fill(Color.white.opacity(i == current ? 1 : 0.4))
                    .frame(width: 7, height: 7)
            }
        }
    }
}

struct DockShelf: Shape {
    func path(in r: CGRect) -> Path {
        let inset: CGFloat = 16
        var p = Path()
        p.move(to: CGPoint(x: r.minX + inset, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - inset, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// The reflective glass shelf dock.
struct DockView: View {
    let apps: [AppInfo]
    let iconSize: CGFloat
    let onOpen: (AppID, CGRect) -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            DockShelf()
                .fill(LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0.28), Color.white.opacity(0.14)],
                                     startPoint: .top, endPoint: .bottom))
                .overlay(DockShelf().stroke(Color.white.opacity(0.7), lineWidth: 1))
                .frame(height: 46)
            HStack(spacing: 0) {
                ForEach(apps) { app in
                    ZStack(alignment: .top) {
                        AppIconView(app: app, size: iconSize)
                            .scaleEffect(x: 1, y: -1)
                            .opacity(0.35)
                            .mask(LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom))
                            .frame(height: iconSize * 0.4, alignment: .top)
                            .clipped()
                            .offset(y: iconSize + 3)
                        IconCell(app: app, size: iconSize, onOpen: onOpen)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 10)
        }
        .frame(height: 104)
    }
}

struct PlaceholderApp: View {
    let info: AppInfo

    var body: some View {
        VStack(spacing: 0) {
            NavBar(title: info.name)
            ZStack {
                PinstripeBackground()
                VStack(spacing: 14) {
                    AppIconView(app: info, size: 76)
                    Text(info.name)
                        .font(Helvetica.bold(20))
                        .foregroundColor(Color(hex: 0x4C566C))
                        .embossedLight()
                    Text("This app isn't part of the recreation yet.\nPress the Home button to go back.")
                        .font(Helvetica.regular(15))
                        .foregroundColor(Color(hex: 0x4C566C))
                        .embossedLight()
                        .multilineTextAlignment(.center)
                }
                .padding(30)
            }
        }
    }
}
