import ActivityKit
import SwiftUI

struct DeepWorkAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var timeRemaining: TimeInterval
        var taskName: String
        var totalDuration: TimeInterval? = nil
    }
    
    var taskTitle: String
} 