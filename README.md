scrcpy-ios: GitHub README.md
scrcpy-ios 📱➡️💻
A high-performance screen mirroring solution for iPadOS built with Swift Playgrounds and Python.

🚀 Features
• Low Latency: Uses Apple's `VideoToolbox` for hardware-accelerated H.264 encoding.

• Native Capture: Leverages `ReplayKit` for high-quality frame grabbing.

• Lightweight Receiver: Python-based Windows receiver using `ffplay` for minimal overhead.

🛠️ Tech Stack
• iPad Side: Swift 6.0, SwiftUI, ReplayKit, VideoToolbox, Network.framework.

• PC Side: Python 3.10+, FFmpeg (ffplay), Sockets.

📂 Project Structure
iPad (Swift Playgrounds)

• `App.swift`: App lifecycle & dependency injection.

• `ContentView.swift`: UI for IP configuration and stream toggle.

• `StreamingManager.swift`: State management logic.

• `ScrcpySender.swift`: The H.264 encoder and TCP client.

PC (VS Code)

• `main.py`: The entry point for the receiver.

• `core/receiver.py`: Handles TCP socket data & 4-byte length headers.

• `core/decoder.py`: Pipes raw H.264 stream into `ffplay`.

⚙️ Setup
1. Windows: Ensure `ffplay` is installed and added to your System PATH (or update the path in `decoder.py`).

2. iPad: Enter your PC's local IP address in the app.

3. Run: Start `main.py` on Windows first, then tap "Start Stream" on the iPad.

---

Developed as a Pro-tier exploration into iPadOS hardware encoding.
