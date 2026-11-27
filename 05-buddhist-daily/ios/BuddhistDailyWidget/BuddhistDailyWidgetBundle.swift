//  BuddhistDailyWidgetBundle.swift

import WidgetKit
import SwiftUI

@main
struct BuddhistDailyWidgetBundle: WidgetBundle {
    var body: some Widget {
        SmallWidget()
        MediumDateLeftWidget()
        MediumQuoteLeftWidget()
    }
}
