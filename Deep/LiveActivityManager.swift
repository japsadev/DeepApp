import Foundation
import ActivityKit

class LiveActivityManager {
    static let shared = LiveActivityManager()
    private var activity: Activity<DeepWorkAttributes>?
    private var initialDuration: TimeInterval = 0
    
    private init() {}
    
    func startLiveActivity(taskTitle: String, taskName: String, duration: TimeInterval) {
        self.initialDuration = duration
        
        let attributes = DeepWorkAttributes(taskTitle: taskTitle)
        let contentState = DeepWorkAttributes.ContentState(
            timeRemaining: duration, 
            taskName: taskName,
            totalDuration: duration
        )
        
        do {
            activity = try Activity.request(
                attributes: attributes,
                contentState: contentState,
                pushType: nil)
            print("Live activity started with duration: \(duration) seconds")
        } catch {
            print("Error starting live activity \(error.localizedDescription)")
        }
    }
    
    func updateLiveActivity(timeRemaining: TimeInterval, taskName: String) {
        Task {
            let updatedContentState = DeepWorkAttributes.ContentState(
                timeRemaining: timeRemaining,
                taskName: taskName,
                totalDuration: initialDuration
            )
            
            await activity?.update(using: updatedContentState)
            print("Live activity updated, remaining time: \(timeRemaining) seconds, total duration: \(initialDuration) seconds")
        }
    }
    
    func stopLiveActivity() {
        Task {
            await activity?.end(dismissalPolicy: .immediate)
            print("Live activity stopped")
        }
    }
} 