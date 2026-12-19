# گفتا (Gofta)

Offline speech-to-text for Persian, English, Chinese and Japanese. Android first; Windows and Linux later.

## Models (downloaded on first use, not bundled)
| Language | Model |
|---|---|
| Persian | Shenava Rizeh (sherpa-onnx build) |
| English | Parakeet TDT 0.6B v2 int8 (or a small Whisper) |
| Chinese / Japanese | SenseVoice (zh/en/ja/ko/yue) |

Runtime: [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) with Silero VAD.

## Status
- [x] Theme, home screen, settings, personal dictionary, licences screen
- [ ] Microphone capture + VAD + recogniser
- [ ] File import (audio, video, Telegram voice) via Android MediaExtractor
- [ ] History database, copy / share / export (txt, pdf, docx)
- [ ] 15 free minutes + Cafe Bazaar purchase (Poolakey)
- [ ] Ticket API
- [ ] Model downloader with mirror

## Build
```
flutter create --platforms=android --project-name gofta .   # first time only
flutter pub get
flutter run
```
CI: `.github/workflows/build.yml` builds release APKs on every push.

## Font
Add Vazirmatn (OFL) under `assets/fonts/` and declare it in `pubspec.yaml`.
