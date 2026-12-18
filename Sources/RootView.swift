import SwiftUI
import UIKit

struct RootView: View {
    @State private var locked = true
    @State private var openApp: AppID?
    @State private var anchor: UnitPoint = .center
    @State private var keyboardShown = false
    @AppStorage("wallpaper") private var wallpaperRaw = Wallpaper.raindrops.rawValue

    private var wallpaper: Wallpaper { Wallpaper(rawValue: wallpaperRaw) ?? .raindrops }

    var body: some View {
        GeometryReader { outer in
            VStack(spacing: 0) {
                StatusBarView(locked: locked)
                    .padding(.top, outer.safeAreaInsets.top)
                    .background(Color.black)

                GeometryReader { screen in
                    let screenFrame = screen.frame(in: .global)
                    ZStack {
                        HomeScreenView(wallpaper: wallpaper) { app, iconFrame in
                            anchor = UnitPoint(
                                x: (iconFrame.midX - screenFrame.minX) / max(screenFrame.width, 1),
                                y: (iconFrame.midY - screenFrame.minY) / max(screenFrame.height, 1))
                            withAnimation(.easeOut(duration: 0.32)) { openApp = app }
                        }

                        if let app = openApp {
                            AppContainer(app: app)
                                .transition(.scale(scale: 0.04, anchor: anchor).combined(with: .opacity))
                                .zIndex(1)
                        }

                        if locked {
                            LockScreenView(wallpaper: wallpaper) {
                                withAnimation(.easeInOut(duration: 0.35)) { locked = false }
                            }
                            .transition(.opacity)
                            .zIndex(2)
                        }
                    }
                    .frame(width: screen.size.width, height: screen.size.height)
                    .clipped()
                }

                if !keyboardShown {
                    HomeBezel(onPress: goHome, onLongPress: lock)
                        .padding(.bottom, max(outer.safeAreaInsets.bottom, 8))
                        .background(LinearGradient(colors: [Color(hex: 0x111111), .black], startPoint: .top, endPoint: .bottom))
                }
            }
            .ignoresSafeArea(.container)
        }
        .background(Color.black.ignoresSafeArea())
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardShown = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardShown = false
        }
    }

    private func goHome() {
        guard !locked, openApp != nil else { return }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        withAnimation(.easeIn(duration: 0.28)) { openApp = nil }
    }

    private func lock() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        withAnimation(.easeInOut(duration: 0.3)) { locked = true }
    }
}

/// The black chin with a physical-looking Home button.
/// Tap = go home. Press and hold = lock.
struct HomeBezel: View {
    var onPress: () -> Void
    var onLongPress: () -> Void

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(hex: 0x030303), Color(hex: 0x2A2A2A)], startPoint: .top, endPoint: .bottom))
                .overlay(Circle().stroke(
                    LinearGradient(colors: [Color(hex: 0x0A0A0A), Color(hex: 0x5A5A5A)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1.5))
                .frame(width: 50, height: 50)
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(Color(hex: 0x8A8A8A), lineWidth: 1.4)
                .frame(width: 15, height: 15)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 62)
        .contentShape(Rectangle())
        .gesture(
            LongPressGesture(minimumDuration: 0.6)
                .onEnded { _ in onLongPress() }
                .exclusively(before: TapGesture().onEnded { onPress() })
        )
    }
}

struct AppContainer: View {
    let app: AppID

    var body: some View {
        Group {
            switch app {
            case .notes: NotesApp()
            case .calculator: CalculatorApp()
            case .clock: ClockApp()
            case .settings: SettingsApp()
            case .calendar: CalendarApp()
            default: PlaceholderApp(info: AppCatalog.info(app))
            }
        }
    }
}
