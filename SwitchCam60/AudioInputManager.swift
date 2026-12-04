import AVFoundation

/// Выбор микрофона через AVAudioSession. Сессии захвата не конфигурируют аудиосессию сами
/// (automaticallyConfiguresApplicationAudioSession = false) — это делаем мы.
enum AudioInputManager {
    static func configureSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .videoRecording, options: [.allowBluetooth, .defaultToSpeaker])
            try session.setActive(true)
        } catch {}
    }

    /// Какие варианты реально доступны на устройстве.
    static func availableChoices() -> [MicChoice] {
        configureSession()
        let inputs = AVAudioSession.sharedInstance().availableInputs ?? []
        var result: [MicChoice] = [.auto]
        if let builtIn = inputs.first(where: { $0.portType == .builtInMic }) {
            let orientations = (builtIn.dataSources ?? []).compactMap { $0.orientation }
            if orientations.isEmpty || orientations.contains(.bottom) { result.append(.bottom) }
            if orientations.contains(.front) { result.append(.front) }
            if orientations.contains(.back) { result.append(.back) }
        }
        if inputs.contains(where: { $0.portType != .builtInMic }) { result.append(.external) }
        return result
    }

    static func apply(_ choice: MicChoice) {
        configureSession()
        let session = AVAudioSession.sharedInstance()
        let inputs = session.availableInputs ?? []
        do {
            switch choice {
            case .auto:
                try session.setPreferredInput(nil)
            case .external:
                if let port = inputs.first(where: { $0.portType != .builtInMic }) {
                    try session.setPreferredInput(port)
                }
            case .bottom, .front, .back:
                guard let builtIn = inputs.first(where: { $0.portType == .builtInMic }) else { return }
                try session.setPreferredInput(builtIn)
                let wanted: AVAudioSession.Orientation = (choice == .bottom) ? .bottom : (choice == .front ? .front : .back)
                if let source = builtIn.dataSources?.first(where: { $0.orientation == wanted }) {
                    try builtIn.setPreferredDataSource(source)
                }
            }
        } catch {}
    }
}
