import Foundation

struct NepaliDate: Equatable {
    let year: Int
    let month: Int
    let day: Int

    static let monthNamesNepali = [
        "बैशाख", "जेठ", "असार", "श्रावण", "भदौ", "असोज",
        "कार्तिक", "मंसिर", "पुष", "माघ", "फागुन", "चैत"
    ]

    static let monthNamesEnglish = [
        "Baishakh", "Jestha", "Ashadh", "Shrawan", "Bhadra", "Ashoj",
        "Kartik", "Mangsir", "Poush", "Magh", "Falgun", "Chaitra"
    ]

    static let calendarData: [[Int]] = [
        [2000, 30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 365],
        [2001, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2002, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2003, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2004, 30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 365],
        [2005, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2006, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2007, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2008, 31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31, 365],
        [2009, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2010, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2011, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2012, 31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30, 365],
        [2013, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2014, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2015, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2016, 31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30, 365],
        [2017, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2018, 31, 32, 31, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2019, 31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 366],
        [2020, 31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2021, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2022, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30, 365],
        [2023, 31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 366],
        [2024, 31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2025, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2026, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2027, 30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 365],
        [2028, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2029, 31, 31, 32, 31, 32, 30, 30, 29, 30, 29, 30, 30, 365],
        [2030, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2031, 30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 365],
        [2032, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2033, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2034, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2035, 30, 32, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31, 365],
        [2036, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2037, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2038, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2039, 31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30, 365],
        [2040, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2041, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2042, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2043, 31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30, 365],
        [2044, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2045, 31, 32, 31, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2046, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2047, 31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2048, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2049, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30, 365],
        [2050, 31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 366],
        [2051, 31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2052, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2053, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30, 365],
        [2054, 31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 366],
        [2055, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2056, 31, 31, 32, 31, 32, 30, 30, 29, 30, 29, 30, 30, 365],
        [2057, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2058, 30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 365],
        [2059, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2060, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2061, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2062, 30, 32, 31, 32, 31, 31, 29, 30, 29, 30, 29, 31, 365],
        [2063, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2064, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2065, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2066, 31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31, 365],
        [2067, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2068, 31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2069, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2070, 31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30, 365],
        [2071, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2072, 31, 32, 31, 32, 31, 30, 30, 29, 30, 29, 30, 30, 365],
        [2073, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31, 366],
        [2074, 31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2075, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2076, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30, 365],
        [2077, 31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31, 366],
        [2078, 31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2079, 31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30, 365],
        [2080, 31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30, 365],
        [2081, 31, 31, 32, 32, 31, 30, 30, 30, 29, 30, 30, 30, 366],
        [2082, 30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30, 365],
        [2083, 31, 31, 32, 31, 31, 30, 30, 30, 29, 30, 30, 30, 365],
        [2084, 31, 31, 32, 31, 31, 30, 30, 30, 29, 30, 30, 30, 365],
        [2085, 31, 32, 31, 32, 30, 31, 30, 30, 29, 30, 30, 30, 366],
        [2086, 30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30, 365],
        [2087, 31, 31, 32, 31, 31, 31, 30, 30, 29, 30, 30, 30, 366],
        [2088, 30, 31, 32, 32, 30, 31, 30, 30, 29, 30, 30, 30, 365]
    ]

    static func from(adDate: Date) -> NepaliDate? {
        let calendar = Calendar(identifier: .gregorian)
        guard let epoch = calendar.date(from: DateComponents(year: 1943, month: 4, day: 14)) else {
            return nil
        }
        let startOfEpoch = calendar.startOfDay(for: epoch)
        let startOfInput = calendar.startOfDay(for: adDate)

        guard let daysSinceEpoch = calendar.dateComponents([.day], from: startOfEpoch, to: startOfInput).day,
              daysSinceEpoch >= 0 else {
            return nil
        }

        var remaining = daysSinceEpoch
        var bsYear = 2000
        var rowIndex = 0

        while rowIndex < calendarData.count {
            let totalDaysInYear = calendarData[rowIndex][13]
            if remaining < totalDaysInYear {
                break
            }
            remaining -= totalDaysInYear
            bsYear += 1
            rowIndex += 1
        }

        guard rowIndex < calendarData.count else {
            return nil
        }

        let row = calendarData[rowIndex]
        var bsMonth = 1
        var monthIndex = 1

        while monthIndex <= 12 {
            let daysInMonth = row[monthIndex]
            if remaining < daysInMonth {
                break
            }
            remaining -= daysInMonth
            bsMonth += 1
            monthIndex += 1
        }

        let bsDay = remaining + 1
        return NepaliDate(year: bsYear, month: bsMonth, day: bsDay)
    }

    static func daysInMonth(year: Int, month: Int) -> Int? {
        guard (1...12).contains(month), let row = calendarData.first(where: { $0[0] == year }) else { return nil }
        return row[month]
    }

    var adDate: Date? {
        guard let length = Self.daysInMonth(year: year, month: month), (1...length).contains(day) else { return nil }
        let earlierYears = Self.calendarData.prefix { $0[0] < year }.reduce(0) { $0 + $1[13] }
        let earlierMonths = Self.calendarData[year - 2000][1..<month].reduce(0, +)
        let calendar = Calendar(identifier: .gregorian)
        return calendar.date(from: DateComponents(year: 1943, month: 4, day: 14 + earlierYears + earlierMonths + day - 1))
    }

    static func monthName(_ month: Int, devanagari: Bool) -> String {
        (devanagari ? monthNamesNepali : monthNamesEnglish)[month - 1]
    }

    static func digits(_ value: Int, devanagari: Bool) -> String {
        devanagari ? Self.devanagari(value) : String(value)
    }

    func formatted(style: DateStyle) -> String {
        guard (1...12).contains(month) else { return "—" }

        let english = Self.monthNamesEnglish[month - 1]
        let nepali = Self.monthNamesNepali[month - 1]

        switch style {
        case .englishNumeric:
            return "\(year)-\(String(format: "%02d", month))-\(String(format: "%02d", day))"
        case .nepaliNumeric:
            return "\(Self.devanagari(year))-\(Self.devanagari(month, padded: true))-\(Self.devanagari(day, padded: true))"
        case .englishNamed:
            return "\(year) \(english) \(day)"
        case .englishNamedDayFirst:
            return "\(day) \(english) \(year)"
        case .englishNamedShort:
            return "\(english) \(day)"
        case .nepaliNamed:
            return "\(Self.devanagari(year)) \(nepali) \(Self.devanagari(day))"
        case .nepaliNamedDayFirst:
            return "\(Self.devanagari(day)) \(nepali) \(Self.devanagari(year))"
        case .nepaliNamedShort:
            return "\(nepali) \(Self.devanagari(day))"
        }
    }

    private static let devanagariDigits: [Character: Character] = [
        "0": "०", "1": "१", "2": "२", "3": "३", "4": "४",
        "5": "५", "6": "६", "7": "७", "8": "८", "9": "९"
    ]

    private static func devanagari(_ value: Int, padded: Bool = false) -> String {
        let raw = padded ? String(format: "%02d", value) : String(value)
        return String(raw.map { devanagariDigits[$0] ?? $0 })
    }
}

struct NepaliMonth: Equatable {
    struct Day: Equatable, Identifiable {
        let day: Int
        let adDate: Date
        var id: Int { day }
    }

    let year: Int
    let month: Int
    let leadingBlanks: Int
    let days: [Day]

    init?(year: Int, month: Int) {
        guard let length = NepaliDate.daysInMonth(year: year, month: month) else { return nil }
        let days = (1...length).compactMap { day in
            NepaliDate(year: year, month: month, day: day).adDate.map { Day(day: day, adDate: $0) }
        }
        guard let first = days.first else { return nil }
        self.year = year
        self.month = month
        self.days = days
        leadingBlanks = Calendar(identifier: .gregorian).component(.weekday, from: first.adDate) - 1
    }

    func adding(months: Int) -> NepaliMonth? {
        let index = year * 12 + month - 1 + months
        return NepaliMonth(year: index / 12, month: index % 12 + 1)
    }
}
