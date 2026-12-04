import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    // Инструменты на экране
    @AppStorage(SettingsKey.enableZoomControls) private var enableZoomControls = true
    @AppStorage(SettingsKey.enableHorizonLockFeature) private var enableHorizonLockFeature = true
    @AppStorage(SettingsKey.enableTapFocus) private var enableTapFocus = true
    @AppStorage(SettingsKey.enableAudioMeter) private var enableAudioMeter = true
    @AppStorage(SettingsKey.enableTouchLock) private var enableTouchLock = false

    // Кадр и таймер
    @AppStorage(SettingsKey.frameGuide) private var frameGuideRaw = FrameGuide.off.rawValue
    @AppStorage(SettingsKey.startTimer) private var startTimerSeconds = 0

    // Видео и звук
    @AppStorage(SettingsKey.videoCodec) private var videoCodecRaw = VideoCodecChoice.h264.rawValue
    @AppStorage(SettingsKey.bitrateTier) private var bitrateRaw = BitrateTier.standard.rawValue
    @AppStorage(SettingsKey.micChoice) private var micRaw = MicChoice.auto.rawValue
    @AppStorage(SettingsKey.mirrorFront) private var mirrorFront = true

    @State private var micChoices: [MicChoice] = [.auto]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Кнопки зума (0.5x – 5x)", isOn: $enableZoomControls)
                    Toggle("Блокировка горизонта (HorizonLock)", isOn: $enableHorizonLockFeature)
                    Toggle("Фокус и экспозиция по тапу", isOn: $enableTapFocus)
                    Toggle("Индикатор уровня звука", isOn: $enableAudioMeter)
                    Toggle("Блокировка экрана при записи (тройной тап)", isOn: $enableTouchLock)
                } header: {
                    Text("Инструменты на экране")
                } footer: {
                    Text("Выключите всё, чтобы вернуть максимально чистый экран камеры.")
                }

                Section("Кадр и таймер") {
                    Picker("Разметка кадра", selection: $frameGuideRaw) {
                        ForEach(FrameGuide.allCases) { guide in
                            Text(guide.title).tag(guide.rawValue)
                        }
                    }
                    Picker("Таймер старта записи", selection: $startTimerSeconds) {
                        Text("Выкл").tag(0)
                        Text("3 сек").tag(3)
                        Text("5 сек").tag(5)
                    }
                }

                Section("Видео и звук") {
                    Picker("Видеокодек", selection: $videoCodecRaw) {
                        ForEach(VideoCodecChoice.allCases) { codec in
                            Text(codec.title).tag(codec.rawValue)
                        }
                    }
                    Picker("Битрейт записи", selection: $bitrateRaw) {
                        ForEach(BitrateTier.allCases) { tier in
                            Text(tier.title).tag(tier.rawValue)
                        }
                    }
                    Picker("Микрофон", selection: $micRaw) {
                        ForEach(micOptions) { choice in
                            Text(choice.title).tag(choice.rawValue)
                        }
                    }
                    Toggle("Зеркалирование фронтальной камеры", isOn: $mirrorFront)
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
            .onAppear { micChoices = AudioInputManager.availableChoices() }
        }
    }

    /// Доступные микрофоны + текущий выбор (даже если устройство сейчас не подключено).
    private var micOptions: [MicChoice] {
        var options = micChoices
        if let current = MicChoice(rawValue: micRaw), !options.contains(current) {
            options.append(current)
        }
        return options
    }
}
