import SwiftUI

/// What is open.
@Observable
final class Stage {
    enum Page { case today, week, cities }
    var page = Page.today
    /// It is dark in the city on screen, so the Cities page goes dark too.
    var nightOutside = false
    var openDay: [WeekDay] = []
}
