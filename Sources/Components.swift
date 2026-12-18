import SwiftUI
import UIKit

// MARK: - Bars

enum BarStyle {
    case blue, black, leather, silver

    var colors: [Color] {
        switch self {
        case .blue: return [Color(hex: 0xB2BFD0), Color(hex: 0x8DA0BA), Color(hex: 0x6D84A2)]
        case .black: return [Color(hex: 0x5C5C5C), Color(hex: 0x262626), Color(hex: 0x050505)]
        case .leather: return [Color(hex: 0x9A6A3A), Color(hex: 0x744A22), Color(hex: 0x553212)]
        case .silver: return [Color(hex: 0xE4E6EA), Color(hex: 0xBFC4CC), Color(hex: 0x9EA5AF)]
        }
    }

    var buttonColors: [Color] {
        switch self {
        case .blue: return [Color(hex: 0x8DA1BD), Color(hex: 0x587397), Color(hex: 0x4A6890)]
        case .black: return [Color(hex: 0x4A4A4A), Color(hex: 0x1A1A1A), Color(hex: 0x0A0A0A)]
        case .leather: return [Color(hex: 0x7F5328), Color(hex: 0x5C3815), Color(hex: 0x4A2A0D)]
        case .silver: return [Color(hex: 0xA9B0BA), Color(hex: 0x7F8894), Color(hex: 0x6C7581)]
        }
    }
}

struct TitleShadow: ViewModifier {
    var light: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if light { content.embossedLight() } else { content.embossedDark() }
    }
}

struct NavBar: View {
    var title: String
    var style: BarStyle = .blue
    var leading: AnyView? = nil
    var trailing: AnyView? = nil

    var body: some View {
        ZStack {
            LinearGradient(colors: style.colors, startPoint: .top, endPoint: .bottom)
            VStack(spacing: 0) {
                Color.white.opacity(0.45).frame(height: 1)
                Spacer()
                Color.black.opacity(0.55).frame(height: 1)
            }
            Text(title)
                .font(Helvetica.bold(20))
                .foregroundColor(style == .silver ? Color(hex: 0x4F5663) : .white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 92)
                .modifier(TitleShadow(light: style == .silver))
            HStack {
                leading
                Spacer()
                trailing
            }
            .padding(.horizontal, 6)
        }
        .frame(height: 44)
    }
}

struct BackArrowShape: Shape {
    func path(in r: CGRect) -> Path {
        let c: CGFloat = 5
        let p: CGFloat = 12
        var path = Path()
        path.move(to: CGPoint(x: r.minX, y: r.midY))
        path.addLine(to: CGPoint(x: r.minX + p, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX - c, y: r.minY))
        path.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY + c), control: CGPoint(x: r.maxX, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX, y: r.maxY - c))
        path.addQuadCurve(to: CGPoint(x: r.maxX - c, y: r.maxY), control: CGPoint(x: r.maxX, y: r.maxY))
        path.addLine(to: CGPoint(x: r.minX + p, y: r.maxY))
        path.closeSubpath()
        return path
    }
}

struct BarButton: View {
    enum Kind { case plain, done, back, destructive }

    let title: String
    var kind: Kind = .plain
    var style: BarStyle = .blue
    var systemImage: String? = nil
    let action: () -> Void

    private var shape: AnyShape {
        kind == .back
            ? AnyShape(BackArrowShape())
            : AnyShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
    }

    private var colors: [Color] {
        switch kind {
        case .done: return [Color(hex: 0x7AA5F0), Color(hex: 0x3A6FDC), Color(hex: 0x2457C8)]
        case .destructive: return [Color(hex: 0xE86A6A), Color(hex: 0xC92A2A), Color(hex: 0xA81818)]
        default: return style.buttonColors
        }
    }

    var body: some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Image(systemName: systemImage).font(.system(size: 15, weight: .bold))
                } else {
                    Text(title).font(Helvetica.bold(12))
                }
            }
            .foregroundColor(.white)
            .embossedDark()
            .padding(.leading, kind == .back ? 17 : 10)
            .padding(.trailing, 10)
            .frame(minWidth: 34)
            .frame(height: 30)
            .background(shape.fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)))
            .overlay(shape.stroke(Color.black.opacity(0.5), lineWidth: 1))
            .shadow(color: .white.opacity(0.3), radius: 0, x: 0, y: 1)
        }
        .buttonStyle(DimPressStyle())
    }
}

/// iOS 6 black tab bar with glowing blue selected icons.
struct TabBar6: View {
    let items: [(title: String, icon: String)]
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items.indices, id: \.self) { i in
                let selected = i == selection
                VStack(spacing: 2) {
                    Image(systemName: items[i].icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(selected
                            ? AnyShapeStyle(LinearGradient(colors: [Color(hex: 0xA8DCFF), Color(hex: 0x1F8BF2)], startPoint: .top, endPoint: .bottom))
                            : AnyShapeStyle(Color(hex: 0x8E8E8E)))
                    Text(items[i].title)
                        .font(Helvetica.bold(10))
                        .foregroundColor(selected ? .white : Color(hex: 0x9A9A9A))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(selected ? 0.14 : 0)))
                .contentShape(Rectangle())
                .onTapGesture { selection = i }
            }
        }
        .padding(.horizontal, 4)
        .frame(height: 50)
        .background(
            ZStack(alignment: .top) {
                LinearGradient(colors: [Color(hex: 0x3A3A3A), Color(hex: 0x141414), .black], startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [Color.white.opacity(0.12), Color.white.opacity(0.03)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 25)
            }
        )
    }
}

// MARK: - Switch

struct OnOffSwitch: View {
    @Binding var isOn: Bool
    let width: CGFloat = 78
    let height: CGFloat = 27

    var body: some View {
        ZStack {
            Capsule().fill(LinearGradient(
                colors: isOn ? [Color(hex: 0x2A66CF), Color(hex: 0x5C9CF2)] : [Color(hex: 0xDCDCDC), Color(hex: 0xFDFDFD)],
                startPoint: .top, endPoint: .bottom))
            HStack {
                if isOn {
                    Text("ON").font(Helvetica.bold(16)).foregroundColor(.white).embossedDark().padding(.leading, 12)
                    Spacer()
                } else {
                    Spacer()
                    Text("OFF").font(Helvetica.bold(16)).foregroundColor(Color(hex: 0x808080)).embossedLight().padding(.trailing, 10)
                }
            }
            HStack {
                if isOn { Spacer() }
                Circle()
                    .fill(LinearGradient(colors: [Color(hex: 0xCFCFCF), .white], startPoint: .top, endPoint: .bottom))
                    .overlay(Circle().stroke(Color.black.opacity(0.25), lineWidth: 0.5))
                    .frame(width: height, height: height)
                    .shadow(color: .black.opacity(0.3), radius: 1)
                if !isOn { Spacer() }
            }
        }
        .frame(width: width, height: height)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.black.opacity(0.35), lineWidth: 1))
        .onTapGesture { withAnimation(.easeOut(duration: 0.18)) { isOn.toggle() } }
    }
}

// MARK: - Grouped tables

struct GroupedSection<Content: View>: View {
    var header: String? = nil
    var footer: String? = nil
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let header {
                Text(header)
                    .font(Helvetica.bold(17))
                    .foregroundColor(Color(hex: 0x4C566C))
                    .embossedLight()
                    .padding(.leading, 20)
            }
            VStack(spacing: 0) { content }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Color(hex: 0xA9ABAE), lineWidth: 1))
                .shadow(color: .white.opacity(0.8), radius: 0, x: 0, y: 1)
                .padding(.horizontal, 10)
            if let footer {
                Text(footer)
                    .font(Helvetica.regular(15))
                    .foregroundColor(Color(hex: 0x4C566C))
                    .embossedLight()
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
            }
        }
    }
}

struct TableRow: View {
    var title: String
    var icon: String? = nil
    var iconColor: Color = .gray
    var detail: String? = nil
    var showsChevron = false
    var checked = false
    var showsDivider = true
    var accessory: AnyView? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 29, height: 29)
                        .background(RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(LinearGradient(colors: [iconColor.opacity(0.7), iconColor], startPoint: .top, endPoint: .bottom)))
                        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Color.black.opacity(0.2), lineWidth: 0.5))
                }
                Text(title)
                    .font(Helvetica.bold(17))
                    .foregroundColor(.black)
                    .lineLimit(1)
                Spacer(minLength: 8)
                if let detail {
                    Text(detail)
                        .font(Helvetica.regular(17))
                        .foregroundColor(Color(hex: 0x385487))
                        .lineLimit(1)
                }
                if let accessory { accessory }
                if checked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(hex: 0x385487))
                }
                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: 0x8E8E93))
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 44)
            .contentShape(Rectangle())
            .onTapGesture { action?() }
            if showsDivider {
                Color(hex: 0xE0E0E0).frame(height: 1)
            }
        }
    }
}

// MARK: - Status bar

struct SignalBars: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 1) {
            ForEach(0..<5, id: \.self) { i in
                RoundedRectangle(cornerRadius: 0.5)
                    .fill(Color.white)
                    .frame(width: 3, height: CGFloat(3 + i * 2))
            }
        }
    }
}

struct BatteryIcon: View {
    let level: Float

    var body: some View {
        HStack(spacing: 1) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2).stroke(Color.white, lineWidth: 1).frame(width: 22, height: 10)
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.white)
                    .frame(width: max(2, 18 * CGFloat(level)), height: 6)
                    .padding(.leading, 2)
            }
            Rectangle().fill(Color.white).frame(width: 2, height: 4)
        }
    }
}

struct StatusBarView: View {
    let locked: Bool

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let raw = UIDevice.current.batteryLevel
            let level: Float = raw < 0 ? 1 : raw
            ZStack {
                HStack(spacing: 4) {
                    SignalBars()
                    Text("Carrier").font(Helvetica.bold(12))
                    Image(systemName: "wifi").font(.system(size: 11, weight: .bold))
                    Spacer()
                    Text("\(Int((level * 100).rounded()))%").font(Helvetica.bold(12))
                    BatteryIcon(level: level)
                }
                if locked {
                    Image(systemName: "lock.fill").font(.system(size: 11, weight: .bold))
                } else {
                    Text(context.date, format: .dateTime.hour().minute()).font(Helvetica.bold(13))
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 6)
            .frame(height: 20)
        }
    }
}

// MARK: - Panels

/// Dark glossy glass used on the lock screen bars.
struct GlassPanel: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.black.opacity(0.35), Color.black.opacity(0.62)], startPoint: .top, endPoint: .bottom)
            VStack(spacing: 0) {
                LinearGradient(colors: [Color.white.opacity(0.22), Color.white.opacity(0.05)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 48)
                Spacer()
            }
            VStack(spacing: 0) {
                Color.white.opacity(0.25).frame(height: 1)
                Spacer()
                Color.black.opacity(0.6).frame(height: 1)
            }
        }
    }
}
