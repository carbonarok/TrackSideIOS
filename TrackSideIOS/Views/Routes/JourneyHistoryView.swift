import SwiftUI
import SwiftData

struct JourneyHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JourneyRecord.completedAt, order: .reverse) private var records: [JourneyRecord]

    var body: some View {
        Group {
            if records.isEmpty {
                ContentUnavailableView {
                    Label("No History", systemImage: "clock.arrow.circlepath")
                } description: {
                    Text("Completed tracked journeys will appear here")
                }
            } else {
                List {
                    // Stats summary
                    Section {
                        statsSummary
                    }

                    // Records
                    Section {
                        ForEach(records) { record in
                            recordRow(record)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(records[index])
                            }
                        }
                    } header: {
                        Text("\(records.count) journey\(records.count == 1 ? "" : "s")")
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Journey History")
    }

    @ViewBuilder
    private func recordRow(_ record: JourneyRecord) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            // Route
            HStack {
                Text(record.routeName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                if record.wasCancelled {
                    Text("Cancelled")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.red)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                } else if record.maxDelayMinutes > 0 {
                    Text("+\(record.maxDelayMinutes) min")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.delay(minutes: record.maxDelayMinutes))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.delay(minutes: record.maxDelayMinutes).opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                } else {
                    Text("On time")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.onTime)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.onTime.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }

            // Time and date
            HStack(spacing: 12) {
                if let dep = record.scheduledDeparture {
                    Label(formatTime(dep), systemImage: "arrow.up.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let arr = record.actualArrival ?? record.scheduledArrival {
                    Label(formatTime(arr), systemImage: "arrow.down.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(formatDate(record.completedAt))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            // Leg details
            if !record.legSummaries.isEmpty {
                HStack(spacing: 6) {
                    ForEach(Array(record.legSummaries.enumerated()), id: \.offset) { _, leg in
                        HStack(spacing: 3) {
                            Text(leg.headcode)
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(.secondary.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 3))
                            if leg.cancelled {
                                Image(systemName: "xmark")
                                    .font(.system(size: 8))
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    Text("\(record.totalLegs) train\(record.totalLegs == 1 ? "" : "s")")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Stats Summary

    @ViewBuilder
    private var statsSummary: some View {
        let onTimeCount = records.filter { $0.maxDelayMinutes < 5 && !$0.wasCancelled }.count
        let cancelledCount = records.filter { $0.wasCancelled }.count
        let avgDelay = records.isEmpty ? 0 : records.map(\.maxDelayMinutes).reduce(0, +) / records.count
        let onTimePercent = records.isEmpty ? 0 : Int(Double(onTimeCount) / Double(records.count) * 100)

        HStack(spacing: 0) {
            statCard(value: "\(onTimePercent)%", label: "On Time", color: onTimePercent >= 80 ? .onTime : .delayModerate)
            Divider().frame(height: 36)
            statCard(value: "\(avgDelay)m", label: "Avg Delay", color: avgDelay < 5 ? .onTime : .delay(minutes: avgDelay))
            Divider().frame(height: 36)
            statCard(value: "\(cancelledCount)", label: "Cancelled", color: cancelledCount == 0 ? .onTime : .delaySevere)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func statCard(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    // Formatters are slow to make and these run for every row, so each is
    // made once.
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone(identifier: "Europe/London")
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter
    }()

    private func formatTime(_ date: Date) -> String {
        Self.timeFormatter.string(from: date)
    }

    private func formatDate(_ date: Date) -> String {
        Self.dateFormatter.string(from: date)
    }
}
