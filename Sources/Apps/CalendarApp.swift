import SwiftUI

struct CalendarApp: View {
    @State private var monthOffset = 0
    @State private var selected = Date()
    private let cal = Calendar(identifier: .gregorian)
    private let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        let month = cal.date(byAdding: .month, value: monthOffset, to: startOfMonth(Date())) ?? Date()
        VStack(spacing: 0) {
            NavBar(title: "Calendar",
                   leading: AnyView(BarButton(title: "Calendars") {}),
                   trailing: AnyView(BarButton(title: "", systemImage: "plus") {}))

            VStack(spacing: 4) {
                HStack {
                    Button { monthOffset -= 1 } label: { Image(systemName: "arrowtriangle.left.fill") }
                    Spacer()
                    Text(month, format: .dateTime.month(.wide).year())
                        .font(Helvetica.bold(20))
                    Spacer()
                    Button { monthOffset += 1 } label: { Image(systemName: "arrowtriangle.right.fill") }
                }
                .font(.system(size: 14))
                .foregroundColor(Color(hex: 0x4F5663))
                .embossedLight()
                .padding(.horizontal, 16)
                .padding(.top, 8)
                HStack(spacing: 0) {
                    ForEach(weekdays, id: \.self) { day in
                        Text(day)
                            .font(Helvetica.bold(10))
                            .foregroundColor(Color(hex: 0x4F5663))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.bottom, 3)
            }
            .background(LinearGradient(colors: BarStyle.silver.colors, startPoint: .top, endPoint: .bottom))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 0) {
                ForEach(days(in: month), id: \.self) { day in
                    dayCell(day, month: month)
                }
            }

            VStack(spacing: 6) {
                Text(selected, format: .dateTime.weekday(.wide).month(.wide).day().year())
                    .font(Helvetica.bold(15))
                    .foregroundColor(Color(hex: 0x333333))
                Text("No Events")
                    .font(Helvetica.bold(17))
                    .foregroundColor(Color(hex: 0x9A9A9A))
                    .embossedLight()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: 0xF4F4F4))

            HStack {
                BarButton(title: "Today", style: .silver) {
                    withAnimation { monthOffset = 0 }
                    selected = Date()
                }
                Spacer()
                HStack(spacing: 0) {
                    ForEach(["List", "Day", "Month"], id: \.self) { label in
                        Text(label)
                            .font(Helvetica.bold(12))
                            .foregroundColor(.white)
                            .embossedDark()
                            .frame(width: 58, height: 30)
                            .background(LinearGradient(
                                colors: label == "Month" ? BarStyle.blue.buttonColors : BarStyle.silver.buttonColors,
                                startPoint: .top, endPoint: .bottom))
                            .overlay(Rectangle().stroke(Color.black.opacity(0.35), lineWidth: 0.5))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).stroke(Color.black.opacity(0.5), lineWidth: 1))
                Spacer()
                Color.clear.frame(width: 54, height: 1)
            }
            .padding(.horizontal, 6)
            .frame(height: 44)
            .background(LinearGradient(colors: BarStyle.silver.colors, startPoint: .top, endPoint: .bottom))
        }
    }

    private func dayCell(_ day: Date, month: Date) -> some View {
        let inMonth = cal.isDate(day, equalTo: month, toGranularity: .month)
        let isToday = cal.isDateInToday(day)
        let isSelected = cal.isDate(day, inSameDayAs: selected)
        let fill: [Color] = isSelected
            ? [Color(hex: 0x6AA8F4), Color(hex: 0x1F67D6)]
            : (inMonth ? [Color(hex: 0xEDEEF1), Color(hex: 0xD6D8DD)] : [Color(hex: 0xD5D7DC), Color(hex: 0xC4C7CD)])
        let textColor: Color = isSelected ? .white : (isToday ? Color(hex: 0x2463C4) : (inMonth ? Color(hex: 0x3A3F48) : Color(hex: 0x8E939B)))
        return Text("\(cal.component(.day, from: day))")
            .font(Helvetica.bold(20))
            .foregroundColor(textColor)
            .shadow(color: isSelected ? .black.opacity(0.4) : .white.opacity(0.9), radius: 0, x: 0, y: isSelected ? -1 : 1)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(LinearGradient(colors: fill, startPoint: .top, endPoint: .bottom))
            .overlay(Rectangle().stroke(Color(hex: 0xA8ACB3), lineWidth: 0.5))
            .contentShape(Rectangle())
            .onTapGesture { selected = day }
    }

    private func startOfMonth(_ date: Date) -> Date {
        cal.date(from: cal.dateComponents([.year, .month], from: date)) ?? date
    }

    private func days(in month: Date) -> [Date] {
        let first = startOfMonth(month)
        let weekday = cal.component(.weekday, from: first) // 1 = Sunday
        guard let start = cal.date(byAdding: .day, value: -(weekday - 1), to: first) else { return [] }
        return (0..<42).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }
}
