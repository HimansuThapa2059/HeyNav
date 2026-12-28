import SwiftUI

struct MonthView: View {
    let today: Date
    let devanagari: Bool

    @State private var offset = 0
    @State private var isExpanded = false

    private static let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    private static let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    private static let weekdaysNepali = ["आइत", "सोम", "मंगल", "बुध", "बिहि", "शुक्र", "शनि"]
    private static let rowHeight: CGFloat = 32

    private func month(at offset: Int) -> NepaliMonth? {
        guard let now = NepaliDate.from(adDate: today) else { return nil }
        return NepaliMonth(year: now.year, month: now.month)?.adding(months: offset)
    }

    var body: some View {
        VStack(spacing: 6) {
            if isExpanded, let month = month(at: offset) {
                header(month)
                LazyVGrid(columns: Self.columns, spacing: 0) {
                    weekdayHeader
                    // Always six rows, so the popover doesn't change height between months.
                    ForEach(0..<42, id: \.self) { cell in
                        let index = cell - month.leadingBlanks
                        if month.days.indices.contains(index) {
                            dayCell(month.days[index].day, adDate: month.days[index].adDate)
                        } else {
                            Color.clear.frame(height: Self.rowHeight)
                        }
                    }
                }
            } else {
                LazyVGrid(columns: Self.columns, spacing: 0) {
                    weekdayHeader
                    ForEach(week, id: \.self) { date in
                        if let day = NepaliDate.from(adDate: date)?.day {
                            dayCell(day, adDate: date)
                        }
                    }
                }
            }

            Button {
                isExpanded.toggle()
                offset = 0
            } label: {
                HStack(spacing: 4) {
                    Text(isExpanded ? "Show this week" : "Show full month")
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down").imageScale(.small)
                }
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .padding(.vertical, 2)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var week: [Date] {
        let calendar = Calendar(identifier: .gregorian)
        let sinceSunday = calendar.component(.weekday, from: today) - 1
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0 - sinceSunday, to: today) }
    }

    private var weekdayHeader: some View {
        ForEach(0..<7, id: \.self) { column in
            Text((devanagari ? Self.weekdaysNepali : Self.weekdays)[column])
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(column == 6 ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
                .frame(height: 18)
        }
    }

    private func header(_ month: NepaliMonth) -> some View {
        HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 1) {
                Text("\(NepaliDate.monthName(month.month, devanagari: devanagari)) \(NepaliDate.digits(month.year, devanagari: devanagari))")
                    .font(.system(size: 13, weight: .semibold))
                Text(gregorianSpan(month))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if offset != 0 {
                Button("Today") { offset = 0 }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11))
            }
            stepButton("chevron.left", label: "Previous month", by: -1)
            stepButton("chevron.right", label: "Next month", by: 1)
        }
    }

    private func stepButton(_ symbol: String, label: String, by step: Int) -> some View {
        Button { offset += step } label: {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .disabled(month(at: offset + step) == nil)
        .accessibilityLabel(label)
    }

    private func dayCell(_ day: Int, adDate: Date) -> some View {
        let isToday = Calendar.current.isDate(adDate, inSameDayAs: today)
        let isSaturday = Calendar(identifier: .gregorian).component(.weekday, from: adDate) == 7
        return VStack(spacing: 0) {
            Text(NepaliDate.digits(day, devanagari: devanagari))
                .font(.system(size: 13, weight: isToday ? .bold : .regular))
                .foregroundStyle(isToday ? Color.white : isSaturday ? .red : .primary)
            Text(adDate.formatted(.dateTime.day()))
                .font(.system(size: 9))
                .foregroundStyle(isToday ? AnyShapeStyle(.white.opacity(0.85)) : AnyShapeStyle(.secondary))
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity)
        .frame(height: Self.rowHeight)
        .background {
            if isToday {
                RoundedRectangle(cornerRadius: 7).fill(Color.accentColor).padding(1)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(adDate.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isToday ? .isSelected : [])
    }

    private func gregorianSpan(_ month: NepaliMonth) -> String {
        guard let first = month.days.first?.adDate, let last = month.days.last?.adDate else { return "" }
        let name = Date.FormatStyle.dateTime.month(.abbreviated)
        return "\(first.formatted(name)) – \(last.formatted(name.year()))"
    }
}
