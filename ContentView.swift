import SwiftUI

struct ContentView: View {
    @EnvironmentObject var manager: StreamingManager
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "ipad.and.arrow.forward")
                .font(.system(size: 80))
                .foregroundColor(manager.isStreaming ? .green : .blue)
            
            Text("scrcpy-ios")
                .font(.largeTitle.bold())
            
            VStack(alignment: .leading) {
                Text("Windows PC IP Address")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("e.g. 192.168.1.15", text: $manager.serverIP)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.decimalPad)
            }
            .padding(.horizontal)
            
            Button(action: {
                manager.toggleStreaming()
            }) {
                Text(manager.isStreaming ? "Stop Stream" : "Start Stream")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(manager.isStreaming ? Color.red : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
        }
    }
}