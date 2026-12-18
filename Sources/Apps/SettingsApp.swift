import SwiftUI

struct SettingsApp: View {
    enum Page: Hashable { case main, general, about, update, wallpaper }

    @State private var stack: [Page] = [.main]
    @AppStorage("airplane") private var airplane = false
    @AppStorage("dnd") private var doNotDisturb = false
    @AppStorage("wallpaper") private var wallpaperRaw = Wallpaper.raindrops.rawValue

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(stack.enumerated()), id: \.offset) { index, page in
                    pageView(page)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .offset(x: index < stack.count - 1 ? -geo.size.width : 0)
                        .transition(.move(edge: .trailing))
                        .zIndex(Double(index))
                }
            }
        }
        .clipped()
    }

    private func push(_ page: Page) {
        withAnimation(.easeInOut(duration: 0.3)) { stack.append(page) }
    }

    private func pop() {
        guard stack.count > 1 else { return }
        withAnimation(.easeInOut(duration: 0.3)) { _ = stack.removeLast() }
    }

    @ViewBuilder
    private func pageView(_ page: Page) -> some View {
        switch page {
        case .main: mainPage
        case .general: generalPage
        case .about: aboutPage
        case .update: updatePage
        case .wallpaper: wallpaperPage
        }
    }

    private func settingsPage<Content: View>(_ title: String, back: String? = nil,
                                             @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            NavBar(title: title,
                   leading: back.map { label in AnyView(BarButton(title: label, kind: .back) { pop() }) })
            ScrollView {
                VStack(spacing: 20) { content() }
                    .padding(.vertical, 18)
            }
        }
        .background(PinstripeBackground())
    }

    // MARK: Pages

    private var mainPage: some View {
        settingsPage("Settings") {
            GroupedSection {
                TableRow(title: "Airplane Mode", icon: "airplane", iconColor: Color(hex: 0xF29B1D),
                         accessory: AnyView(OnOffSwitch(isOn: $airplane)))
                TableRow(title: "Wi-Fi", icon: "wifi", iconColor: Color(hex: 0x2F7BEF),
                         detail: airplane ? "Off" : "Not Connected", showsChevron: true)
                TableRow(title: "Bluetooth", icon: "dot.radiowaves.left.and.right", iconColor: Color(hex: 0x2F7BEF),
                         detail: "Off", showsChevron: true, showsDivider: false)
            }
            GroupedSection {
                TableRow(title: "Do Not Disturb", icon: "moon.fill", iconColor: Color(hex: 0x6A4FC8),
                         accessory: AnyView(OnOffSwitch(isOn: $doNotDisturb)))
                TableRow(title: "Notifications", icon: "app.badge", iconColor: Color(hex: 0xD8342C), showsChevron: true)
                TableRow(title: "General", icon: "gearshape.fill", iconColor: Color(hex: 0x8E8E93), showsChevron: true,
                         action: { push(.general) })
                TableRow(title: "Sounds", icon: "speaker.wave.2.fill", iconColor: Color(hex: 0xD8342C), showsChevron: true)
                TableRow(title: "Brightness & Wallpaper", icon: "sun.max.fill", iconColor: Color(hex: 0x2F7BEF), showsChevron: true,
                         action: { push(.wallpaper) })
                TableRow(title: "Privacy", icon: "hand.raised.fill", iconColor: Color(hex: 0x6E6E73), showsChevron: true,
                         showsDivider: false)
            }
            GroupedSection {
                TableRow(title: "iCloud", icon: "icloud.fill", iconColor: Color(hex: 0x5AA0F0), showsChevron: true)
                TableRow(title: "Mail, Contacts, Calendars", icon: "envelope.fill", iconColor: Color(hex: 0x2F7BEF), showsChevron: true)
                TableRow(title: "Notes", icon: "note.text", iconColor: Color(hex: 0xE0B32A), showsChevron: true, showsDivider: false)
            }
        }
    }

    private var generalPage: some View {
        settingsPage("General", back: "Settings") {
            GroupedSection {
                TableRow(title: "About", showsChevron: true, action: { push(.about) })
                TableRow(title: "Software Update", showsChevron: true, action: { push(.update) })
                TableRow(title: "Usage", showsChevron: true, showsDivider: false)
            }
            GroupedSection {
                TableRow(title: "Auto-Lock", detail: "1 Minute", showsChevron: true)
                TableRow(title: "Restrictions", detail: "Off", showsChevron: true, showsDivider: false)
            }
            GroupedSection(footer: "This is a recreation of iOS 6. Press and hold the Home button to lock.") {
                TableRow(title: "Reset", showsChevron: true, showsDivider: false)
            }
        }
    }

    private var aboutPage: some View {
        settingsPage("About", back: "General") {
            GroupedSection {
                TableRow(title: "Name", detail: "iPhone")
                TableRow(title: "Network", detail: "Carrier")
                TableRow(title: "Songs", detail: "0")
                TableRow(title: "Videos", detail: "0")
                TableRow(title: "Photos", detail: "0")
                TableRow(title: "Applications", detail: "16")
                TableRow(title: "Capacity", detail: "13.3 GB")
                TableRow(title: "Available", detail: "11.8 GB")
                TableRow(title: "Version", detail: "6.1.4 (10B350)")
                TableRow(title: "Model", detail: "MD297LL/A", showsDivider: false)
            }
        }
    }

    private var updatePage: some View {
        settingsPage("Software Update", back: "General") {
            VStack(spacing: 6) {
                Text("iOS 6.1.4")
                    .font(Helvetica.bold(20))
                Text("Your software is up to date.")
                    .font(Helvetica.regular(16))
            }
            .foregroundColor(Color(hex: 0x4C566C))
            .embossedLight()
            .padding(.top, 60)
        }
    }

    private var wallpaperPage: some View {
        settingsPage("Wallpaper", back: "Settings") {
            HStack(spacing: 12) {
                ForEach(Wallpaper.allCases) { wp in
                    WallpaperView(wallpaper: wp)
                        .frame(width: 84, height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6)
                            .stroke(wp.rawValue == wallpaperRaw ? Color(hex: 0x2F7BEF) : Color.white, lineWidth: 3))
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        .onTapGesture { wallpaperRaw = wp.rawValue }
                }
            }
            GroupedSection(header: "Choose Wallpaper") {
                ForEach(Wallpaper.allCases) { wp in
                    TableRow(title: wp.name, checked: wp.rawValue == wallpaperRaw,
                             showsDivider: wp != Wallpaper.allCases.last,
                             action: { wallpaperRaw = wp.rawValue })
                }
            }
        }
    }
}
