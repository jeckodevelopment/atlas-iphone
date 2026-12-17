import Foundation

extension AtlasDates {
    static func daysFromToday(_ count: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timezone
        let date = calendar.date(byAdding: .day, value: count, to: Date()) ?? Date()
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timezone
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
