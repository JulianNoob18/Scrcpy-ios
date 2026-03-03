import ReplayKit
import VideoToolbox
import Network

class ScrcpySender {
    var connection: NWConnection?
    var compressionSession: VTCompressionSession?
    let recorder = RPScreenRecorder.shared()

    func start(ip: String) {
        let host = NWEndpoint.Host(ip)
        let port = NWEndpoint.Port(integerLiteral: 8080)
        connection = NWConnection(host: host, port: port, using: .tcp)
        connection?.stateUpdateHandler = { state in
            print("[NW] connection state: \(state)")
        }
        connection?.start(queue: .global())

        // configure compression session for realtime H264
        let status = VTCompressionSessionCreate(allocator: nil,
                                                width: 1280,
                                                height: 720,
                                                codecType: kCMVideoCodecType_H264,
                                                encoderSpecification: nil,
                                                imageBufferAttributes: nil,
                                                compressedDataAllocator: nil,
                                                outputCallback: compressionCallback,
                                                refcon: Unmanaged.passUnretained(self).toOpaque(),
                                                sessionOut: &compressionSession)
        if status != noErr {
            print("[VT] compression session creation failed: \(status)")
        }
        if let sess = compressionSession {
            VTSessionSetProperty(sess, key: kVTCompressionPropertyKey_RealTime, value: kCFBooleanTrue)
            VTSessionSetProperty(sess, key: kVTCompressionPropertyKey_ProfileLevel, value: kVTProfileLevel_H264_Baseline_AutoLevel)
            VTCompressionSessionPrepareToEncodeFrames(sess)
        }

        recorder.startCapture(handler: { (buffer, type, error) in
            if let err = error {
                print("[RPScreenRecorder] startCapture error: \(err)")
                return
            }
            guard type == .video, let imageBuffer = CMSampleBufferGetImageBuffer(buffer) else { return }
            VTCompressionSessionEncodeFrame(self.compressionSession!,
                                            imageBuffer: imageBuffer,
                                            presentationTimeStamp: CMSampleBufferGetPresentationTimeStamp(buffer),
                                            duration: .invalid,
                                            frameProperties: nil,
                                            sourceFrameRefcon: nil,
                                            infoFlagsOut: nil)
        }, completionHandler: nil)
    }

    func stop() {
        recorder.stopCapture()
        connection?.cancel()
    }
}

func compressionCallback(outputCallbackRefCon: UnsafeMutableRawPointer?, sourceFrameRefCon: UnsafeMutableRawPointer?, status: OSStatus, infoFlags: VTEncodeInfoFlags, sampleBuffer: CMSampleBuffer?) {
    guard status == noErr, let sampleBuffer = sampleBuffer else { return }
    let sender = Unmanaged<ScrcpySender>.fromOpaque(outputCallbackRefCon!).takeUnretainedValue()
    if let dataBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) {
        var length = 0
        var dataPointer: UnsafeMutablePointer<Int8>?
        CMBlockBufferGetDataPointer(dataBuffer, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &dataPointer)
        guard let ptr = dataPointer else { return }

        // VideoToolbox often produces AVCC format with 4‑byte NAL lengths. ffplay
        // expects Annex‑B (start codes). Convert here so Python/ffplay sees regular
        // H.264 stream.
        var nalData = Data()
        var offset = 0
        while offset + 4 <= length {
            let nalSize: UInt32 = ptr.advanced(by: offset).withMemoryRebound(to: UInt32.self, capacity: 1) { $0.pointee }
            let sz = Int(CFSwapInt32BigToHost(nalSize))
            offset += 4
            if sz <= 0 || offset + sz > length { break }
            nalData.append(contentsOf: [0, 0, 0, 1]) // start code
            nalData.append(Data(bytes: ptr.advanced(by: offset), count: sz))
            offset += sz
        }
        if nalData.isEmpty {
            // fallback: send raw bytes if conversion failed
            nalData = Data(bytes: ptr, count: length)
        }

        // prefix with length so the Python receiver can reassemble frames
        var frameLen = UInt32(nalData.count).bigEndian
        let packet = Data(bytes: &frameLen, count: 4) + nalData
        sender.connection?.send(content: packet, completion: .contentProcessed({ _ in }))
    }
}