import SwiftUI

struct WeeklyOverviewView: View {
    let plan: TrainingPlanEntity
    let completedSessions: [WorkoutSessionEntity]

    private let today = Calendar.current.startOfDay(for: Date())

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.headline)

            HStack(spacing: 0) {
                ForEach(Weekday.allCases) { day in
                    DayCell(
                        day: day,
                        workout: plan.workout(for: day),
                        isToday: isToday(day),
                        isCompleted: isCompleted(day)
                    )
                }
            }
        }
    }

    private func isToday(_ day: Weekday) -> Bool {
        let weekdayMap: [Int: Weekday] = [
            1: .sunday, 2: .monday, 3: .tuesday, 4: .wednesday,
            5: .thursday, 6: .friday, 7: .saturday
        ]
        let todayWeekday = Calendar.current.component(.weekday, from: Date())
        return weekdayMap[todayWeekday] == day
    }

    private func isCompleted(_ day: Weekday) -> Bool {
        let calendar = Calendar.current
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) else { return false }
        guard let dayOffset = Weekday.allCases.firstIndex(of: day) else { return false }
        guard let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else { return false }
        let dayStart = calendar.startOfDay(for: dayDate)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return false }
        return completedSessions.contains {
            $0.isCompleted && $0.startDate >= dayStart && $0.startDate < dayEnd
        }
    }
}

private struct DayCell: View {
    let day: Weekday
    let workout: WorkoutTemplateEntity?
    let isToday: Bool
    let isCompleted: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text(day.rawValue)
                .font(.caption2)
                .foregroundStyle(isToday ? Color("DL") : .secondary)

            ZStack {
                Circle()
                    .fill(circleColor)
                    .frame(width: 32, height: 32)
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption).bold()
                        .foregroundStyle(Color("LD"))
                } else if workout != nil {
                    Circle()
                        .fill(Color("LD").opacity(isToday ? 1 : 0))
                        .frame(width: 6, height: 6)
                }
            }

            if let workout {
                Text(workout.focus.displayName.components(separatedBy: " ").first ?? "")
                    .font(.system(size: 8))
                    .foregroundStyle(isToday ? Color("DL") : .secondary)
                    .lineLimit(1)
            } else {
                Text("Rest")
                    .font(.system(size: 8))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var circleColor: Color {
        if isCompleted { return Color("DL") }
        if isToday { return Color("DL") }
        if workout != nil { return Color("DL").opacity(0.15) }
        return Color(.systemGray5)
    }
}
