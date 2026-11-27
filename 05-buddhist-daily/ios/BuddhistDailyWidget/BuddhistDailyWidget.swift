//  BuddhistDailyWidget.swift

import WidgetKit
import SwiftUI

private let appGroupId = "group.com.hw.buddhistDaily"

// MARK: - Hex Color

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >>  8) & 0xFF) / 255
        let b = Double( int        & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Theme

struct WidgetTheme {
    let bg:  Color
    let fg:  Color
    let fg2: Color
    let fg3: Color

    static func load(from defaults: UserDefaults?) -> WidgetTheme {
        func color(_ key: String, fallback: Color) -> Color {
            guard let hex = defaults?.string(forKey: key) else { return fallback }
            return Color(hex: hex)
        }
        return WidgetTheme(
            bg:  color("theme_bg",  fallback: Color(UIColor.systemBackground)),
            fg:  color("theme_fg",  fallback: Color(UIColor.label)),
            fg2: color("theme_fg2", fallback: Color(UIColor.secondaryLabel)),
            fg3: color("theme_fg3", fallback: Color(UIColor.tertiaryLabel))
        )
    }
}

// MARK: - Entry

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quoteText: String
    let day: String
    let yearMonth: String
    let theme: WidgetTheme
}

// MARK: - Provider

struct QuoteProvider: TimelineProvider {
    private let defaults = UserDefaults(suiteName: appGroupId)

    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(
            date: Date(),
            quoteText: "미움은 미움으로\n사라지지 않는다.",
            day: "16", yearMonth: "2026년 04월",
            theme: WidgetTheme.load(from: nil)
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        let nextMidnight = Calendar.current.nextDate(
            after: Date(),
            matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) ?? Date().addingTimeInterval(86400)
        completion(Timeline(entries: [makeEntry()], policy: .after(nextMidnight)))
    }

    private func makeEntry() -> QuoteEntry {
        QuoteEntry(
            date: Date(),
            quoteText: defaults?.string(forKey: "quote_text")      ?? "오늘의 법구",
            day:       defaults?.string(forKey: "date_day")        ?? "--",
            yearMonth: defaults?.string(forKey: "date_year_month") ?? "",
            theme: WidgetTheme.load(from: defaults)
        )
    }
}

// MARK: - Background helper

extension View {
    @ViewBuilder
    func widgetBg(_ color: Color) -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(color, for: .widget)
        } else {
            self
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(color)
        }
    }
}

// MARK: - Notebook 밑줄 + 문구

struct NotebookQuote: View {
    let text: String
    let fontSize: CGFloat
    let maxLines: Int
    let theme: WidgetTheme

    private var rowHeight: CGFloat { fontSize * 1.85 }
    private var totalHeight: CGFloat { rowHeight * CGFloat(maxLines) }

    var body: some View {
        ZStack(alignment: .top) {
            // 각 행 하단에 밑줄
            VStack(spacing: 0) {
                ForEach(0..<maxLines, id: \.self) { _ in
                    Color.clear
                        .frame(height: rowHeight * 1.2)
                        .overlay(
                            Rectangle()
                                .fill(theme.fg3.opacity(0.2))
                                .frame(height: 0.5),
                            alignment: .bottom
                        )
                }
            }

            // 텍스트를 각 행 중앙에 위치
            Text(text)
                .font(.system(size: fontSize, weight: .light))
                .multilineTextAlignment(.center)
                .lineSpacing(rowHeight - fontSize)
                .foregroundColor(theme.fg)
                .lineLimit(maxLines)
                .frame(maxWidth: .infinity)
                .padding(.top, (rowHeight - fontSize) / 1.5)
        }
        .frame(height: totalHeight)
    }
}

// MARK: - 날짜 블록

struct DateBlock: View {
    let day: String
    let yearMonth: String
    let dayFontSize: CGFloat
    let theme: WidgetTheme

    var body: some View {
        VStack(spacing: -2) {
            Text(day)
                .font(.custom("GravitasOne", size: dayFontSize))
                .foregroundColor(theme.fg)
                .padding(.bottom, -5)
            Text(yearMonth)
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(theme.fg2)
        }
    }
}

// MARK: - 1x1 Small

struct SmallWidgetView: View {
    let entry: QuoteEntry

    var body: some View {
        VStack(spacing: 0) {
            DateBlock(day: entry.day, yearMonth: entry.yearMonth,
                      dayFontSize: 36, theme: entry.theme)
                .padding(.top, 0)
            Spacer(minLength: 8)
            NotebookQuote(text: entry.quoteText,
                          fontSize: 11, maxLines: 3, theme: entry.theme)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 0)
        .padding(.vertical, 0)
        .widgetBg(entry.theme.bg)
    }
}

// MARK: - 2x1 날짜 왼쪽 | 글귀 오른쪽

struct MediumDateLeftView: View {
    let entry: QuoteEntry

    var body: some View {
        HStack(spacing: 0) {
            DateBlock(day: entry.day, yearMonth: entry.yearMonth,
                      dayFontSize: 52, theme: entry.theme)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            NotebookQuote(text: entry.quoteText,
                          fontSize: 12, maxLines: 4, theme: entry.theme)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 14)
        }
        .widgetBg(entry.theme.bg)
    }
}

// MARK: - 2x1 글귀 왼쪽 | 날짜 오른쪽

struct MediumQuoteLeftView: View {
    let entry: QuoteEntry

    var body: some View {
        HStack(spacing: 0) {
            NotebookQuote(text: entry.quoteText,
                          fontSize: 12, maxLines: 4, theme: entry.theme)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 14)

            DateBlock(day: entry.day, yearMonth: entry.yearMonth,
                      dayFontSize: 52, theme: entry.theme)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .widgetBg(entry.theme.bg)
    }
}

// MARK: - Widget 정의

struct SmallWidget: Widget {
    let kind = "SmallWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            SmallWidgetView(entry: entry)
        }
        .configurationDisplayName("날짜와 법구")
        .description("오늘의 부처님 말씀")
        .supportedFamilies([.systemSmall])
    }
}

struct MediumDateLeftWidget: Widget {
    let kind = "MediumDateLeftWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            MediumDateLeftView(entry: entry)
        }
        .configurationDisplayName("날짜 | 법구")
        .description("")
        .supportedFamilies([.systemMedium])
    }
}

struct MediumQuoteLeftWidget: Widget {
    let kind = "MediumQuoteLeftWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            MediumQuoteLeftView(entry: entry)
        }
        .configurationDisplayName("법구 | 날짜")
        .description("")
        .supportedFamilies([.systemMedium])
    }
}
