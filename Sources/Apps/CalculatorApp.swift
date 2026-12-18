import SwiftUI

final class CalculatorEngine: ObservableObject {
    enum Op { case add, subtract, multiply, divide }

    @Published private(set) var display = "0"
    @Published private(set) var pending: Op?
    @Published private(set) var typing = false
    @Published private(set) var memory: Double = 0
    private var accumulator: Double?

    var hasMemory: Bool { memory != 0 }
    private var value: Double { Double(display) ?? 0 }

    func isActive(_ op: Op) -> Bool { pending == op && !typing }

    func digit(_ d: String) {
        if display == "Error" { clear() }
        if !typing {
            display = d == "." ? "0." : d
            typing = true
            return
        }
        if d == "." && display.contains(".") { return }
        if d != "." && display.filter({ $0.isNumber }).count >= 9 { return }
        if display == "0" && d != "." {
            display = d
        } else if display == "-0" && d != "." {
            display = "-" + d
        } else {
            display += d
        }
    }

    func operation(_ op: Op) {
        if display == "Error" { return }
        if let p = pending, let a = accumulator, typing {
            let result = apply(p, a, value)
            show(result)
            accumulator = display == "Error" ? nil : result
        } else if pending == nil || accumulator == nil {
            accumulator = value
        }
        pending = op
        typing = false
    }

    func equals() {
        guard let p = pending, let a = accumulator else {
            typing = false
            return
        }
        show(apply(p, a, value))
        accumulator = nil
        pending = nil
        typing = false
    }

    func clear() {
        display = "0"
        accumulator = nil
        pending = nil
        typing = false
    }

    func negate() {
        if display == "Error" { return }
        if display.hasPrefix("-") {
            display.removeFirst()
        } else {
            display = "-" + display
        }
    }

    func memoryClear() { memory = 0 }
    func memoryAdd() { memory += value; typing = false }
    func memorySubtract() { memory -= value; typing = false }
    func memoryRecall() { show(memory); typing = false }

    private func apply(_ op: Op, _ a: Double, _ b: Double) -> Double {
        switch op {
        case .add: return a + b
        case .subtract: return a - b
        case .multiply: return a * b
        case .divide: return b == 0 ? .nan : a / b
        }
    }

    private func show(_ v: Double) {
        if v.isNaN || v.isInfinite {
            display = "Error"
        } else if v == 0 {
            display = "0"
        } else if abs(v) >= 1e9 || abs(v) < 1e-7 {
            display = String(format: "%.5g", v)
        } else {
            display = String(format: "%.9g", v)
        }
    }
}

struct CalculatorApp: View {
    enum KeyKind { case memory, function, digit, op, equals }

    @StateObject private var engine = CalculatorEngine()

    var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = 7
            let w = (geo.size.width - gap * 5) / 4
            let keyH = max(min(w * 0.82, (geo.size.height - 120 - gap * 8) / 6), 36)
            VStack(spacing: gap) {
                Spacer(minLength: 0)
                display.frame(height: 96)
                HStack(spacing: gap) {
                    key("mc", .memory, w, keyH) { engine.memoryClear() }
                    key("m+", .memory, w, keyH) { engine.memoryAdd() }
                    key("m-", .memory, w, keyH) { engine.memorySubtract() }
                    key("mr", .memory, w, keyH) { engine.memoryRecall() }
                }
                HStack(spacing: gap) {
                    key("C", .function, w, keyH) { engine.clear() }
                    key("±", .function, w, keyH) { engine.negate() }
                    key("÷", .op, w, keyH, active: engine.isActive(.divide)) { engine.operation(.divide) }
                    key("×", .op, w, keyH, active: engine.isActive(.multiply)) { engine.operation(.multiply) }
                }
                HStack(spacing: gap) {
                    digitKey("7", w, keyH); digitKey("8", w, keyH); digitKey("9", w, keyH)
                    key("−", .op, w, keyH, active: engine.isActive(.subtract)) { engine.operation(.subtract) }
                }
                HStack(spacing: gap) {
                    digitKey("4", w, keyH); digitKey("5", w, keyH); digitKey("6", w, keyH)
                    key("+", .op, w, keyH, active: engine.isActive(.add)) { engine.operation(.add) }
                }
                HStack(alignment: .top, spacing: gap) {
                    VStack(spacing: gap) {
                        HStack(spacing: gap) {
                            digitKey("1", w, keyH); digitKey("2", w, keyH); digitKey("3", w, keyH)
                        }
                        HStack(spacing: gap) {
                            key("0", .digit, w * 2 + gap, keyH) { engine.digit("0") }
                            key(".", .digit, w, keyH) { engine.digit(".") }
                        }
                    }
                    key("=", .equals, w, keyH * 2 + gap) { engine.equals() }
                }
            }
            .padding(gap)
            .padding(.bottom, 4)
        }
        .background(LinearGradient(colors: [Color(hex: 0x3A3D42), Color(hex: 0x15171A)], startPoint: .top, endPoint: .bottom))
    }

    private var display: some View {
        Text(engine.display)
            .font(Helvetica.bold(52))
            .foregroundColor(Color(hex: 0x1E1E1E))
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .embossedLight()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [Color(hex: 0xE3E8DC), Color(hex: 0xBFC6B5)], startPoint: .top, endPoint: .bottom))
            )
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.black.opacity(0.6), lineWidth: 1))
            .overlay(alignment: .topLeading) {
                if engine.hasMemory {
                    Text("M")
                        .font(Helvetica.bold(14))
                        .foregroundColor(Color(hex: 0x333333))
                        .padding(8)
                }
            }
    }

    private func digitKey(_ d: String, _ w: CGFloat, _ h: CGFloat) -> some View {
        key(d, .digit, w, h) { engine.digit(d) }
    }

    private func colors(_ kind: KeyKind) -> [Color] {
        switch kind {
        case .digit: return [Color(hex: 0xFDFDFD), Color(hex: 0xD2D4D8)]
        case .memory, .function, .op: return [Color(hex: 0x8C9199), Color(hex: 0x555A61)]
        case .equals: return [Color(hex: 0xFDB062), Color(hex: 0xE9650A)]
        }
    }

    private func key(_ label: String, _ kind: KeyKind, _ width: CGFloat, _ height: CGFloat,
                     active: Bool = false, action: @escaping () -> Void) -> some View {
        let isDigit = kind == .digit
        return Button(action: action) {
            Text(label)
                .font(Helvetica.bold(kind == .memory ? 18 : (isDigit ? 28 : 26)))
                .foregroundColor(isDigit ? Color(hex: 0x2A2A2A) : .white)
                .shadow(color: isDigit ? .white.opacity(0.9) : .black.opacity(0.5), radius: 0, x: 0, y: isDigit ? 1 : -1)
                .frame(width: width, height: height)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(LinearGradient(colors: colors(kind), startPoint: .top, endPoint: .bottom))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(active ? Color.white : Color.black.opacity(0.55), lineWidth: active ? 2.5 : 1)
                )
        }
        .buttonStyle(DimPressStyle())
    }
}
