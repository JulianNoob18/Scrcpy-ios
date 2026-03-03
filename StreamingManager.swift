import SwiftUI

class StreamingManager: ObservableObject {
    @Published var isStreaming = false
    @Published var serverIP = ""
    private let sender = ScrcpySender()
    
    func toggleStreaming() {
        if isStreaming {
            sender.stop()
            isStreaming = false
        } else {
            guard !serverIP.isEmpty else { return }
            sender.start(ip: serverIP)
            isStreaming = true
        }
    }
}