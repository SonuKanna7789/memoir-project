import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final SpeechToText _stt = SpeechToText();
  bool _initialized = false;

  bool get isListening => _stt.isListening;
  bool get isAvailable => _initialized;

  /// Returns false if mic permission is denied or device has no mic.
  Future<bool> initialize() async {
    if (_initialized) return true;
    _initialized = await _stt.initialize(
      onError: (_) {},
      onStatus: (_) {},
    );
    return _initialized;
  }

  /// Starts listening. [onResult] receives partial + final transcripts.
  /// Uses en_IN locale for Indian English accent recognition.
  Future<void> startListening({
    required void Function(String text, {required bool isFinal}) onResult,
  }) async {
    if (!_initialized) return;
    await _stt.listen(
      onResult: (result) => onResult(
        result.recognizedWords,
        isFinal: result.finalResult,
      ),
      listenOptions: SpeechListenOptions(
        localeId: 'en_IN',
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }

  Future<void> cancel() async {
    await _stt.cancel();
  }
}
