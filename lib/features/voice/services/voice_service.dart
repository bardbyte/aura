import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

/// Voice recording and transcription service using Whisper
class VoiceService {
  final AudioRecorder _recorder = AudioRecorder();
  final SupabaseClient _supabase = Supabase.instance.client;

  String? _currentRecordingPath;
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  /// Request microphone permission
  Future<bool> requestPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Check if microphone permission is granted
  Future<bool> hasPermission() async {
    return await Permission.microphone.isGranted;
  }

  /// Start recording audio
  Future<bool> startRecording() async {
    if (_isRecording) return false;

    final hasPerms = await hasPermission();
    if (!hasPerms) {
      final granted = await requestPermission();
      if (!granted) return false;
    }

    try {
      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentRecordingPath = '${dir.path}/voice_$timestamp.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: _currentRecordingPath!,
      );

      _isRecording = true;
      return true;
    } catch (e) {
      _isRecording = false;
      return false;
    }
  }

  /// Stop recording and return the file path
  Future<String?> stopRecording() async {
    if (!_isRecording) return null;

    try {
      final path = await _recorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      _isRecording = false;
      return null;
    }
  }

  /// Cancel current recording
  Future<void> cancelRecording() async {
    if (_isRecording) {
      await _recorder.stop();
      _isRecording = false;

      // Delete the partial recording
      if (_currentRecordingPath != null) {
        final file = File(_currentRecordingPath!);
        if (await file.exists()) {
          await file.delete();
        }
      }
    }
  }

  /// Transcribe audio file using Whisper via Supabase Edge Function
  Future<String> transcribe(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Audio file not found');
      }

      final bytes = await file.readAsBytes();
      final base64Audio = bytes.toString(); // Will need proper base64 encoding

      final response = await _supabase.functions.invoke(
        'whisper-transcribe',
        body: {
          'audio': base64Audio,
          'model': 'whisper-large-v3',
          'language': 'auto', // Auto-detect Portuguese or Spanish
        },
      );

      if (response.status != 200) {
        throw Exception('Transcription failed: ${response.data}');
      }

      final data = response.data as Map<String, dynamic>;
      return data['text'] as String? ?? '';
    } catch (e) {
      throw Exception('Failed to transcribe: $e');
    }
  }

  /// Get recording amplitude for visualization
  Stream<double> get amplitudeStream async* {
    while (_isRecording) {
      try {
        final amplitude = await _recorder.getAmplitude();
        yield amplitude.current;
      } catch (_) {
        yield 0.0;
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Dispose resources
  void dispose() {
    _recorder.dispose();
  }
}

/// Voice recording state
class VoiceState {
  final bool isRecording;
  final bool isTranscribing;
  final double amplitude;
  final Duration recordingDuration;
  final String? transcribedText;
  final String? error;

  const VoiceState({
    this.isRecording = false,
    this.isTranscribing = false,
    this.amplitude = 0.0,
    this.recordingDuration = Duration.zero,
    this.transcribedText,
    this.error,
  });

  VoiceState copyWith({
    bool? isRecording,
    bool? isTranscribing,
    double? amplitude,
    Duration? recordingDuration,
    String? transcribedText,
    String? error,
  }) {
    return VoiceState(
      isRecording: isRecording ?? this.isRecording,
      isTranscribing: isTranscribing ?? this.isTranscribing,
      amplitude: amplitude ?? this.amplitude,
      recordingDuration: recordingDuration ?? this.recordingDuration,
      transcribedText: transcribedText,
      error: error,
    );
  }
}

/// Voice state notifier
class VoiceNotifier extends StateNotifier<VoiceState> {
  final VoiceService _voiceService;
  DateTime? _recordingStartTime;

  VoiceNotifier({VoiceService? voiceService})
      : _voiceService = voiceService ?? VoiceService(),
        super(const VoiceState());

  Future<bool> startRecording() async {
    final success = await _voiceService.startRecording();
    if (success) {
      _recordingStartTime = DateTime.now();
      state = state.copyWith(
        isRecording: true,
        amplitude: 0.0,
        recordingDuration: Duration.zero,
        transcribedText: null,
        error: null,
      );
      _startAmplitudeMonitoring();
      _startDurationMonitoring();
    }
    return success;
  }

  Future<String?> stopAndTranscribe() async {
    final filePath = await _voiceService.stopRecording();
    _recordingStartTime = null;

    if (filePath == null) {
      state = state.copyWith(
        isRecording: false,
        error: 'Recording failed',
      );
      return null;
    }

    state = state.copyWith(
      isRecording: false,
      isTranscribing: true,
    );

    try {
      final text = await _voiceService.transcribe(filePath);
      state = state.copyWith(
        isTranscribing: false,
        transcribedText: text,
      );

      // Clean up the audio file
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      return text;
    } catch (e) {
      state = state.copyWith(
        isTranscribing: false,
        error: e.toString(),
      );
      return null;
    }
  }

  Future<void> cancelRecording() async {
    await _voiceService.cancelRecording();
    _recordingStartTime = null;
    state = state.copyWith(
      isRecording: false,
      amplitude: 0.0,
      recordingDuration: Duration.zero,
    );
  }

  void _startAmplitudeMonitoring() {
    _voiceService.amplitudeStream.listen((amplitude) {
      if (state.isRecording) {
        state = state.copyWith(amplitude: amplitude);
      }
    });
  }

  void _startDurationMonitoring() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      if (state.isRecording && _recordingStartTime != null) {
        final duration = DateTime.now().difference(_recordingStartTime!);
        state = state.copyWith(recordingDuration: duration);
        return true;
      }
      return false;
    });
  }

  void clearTranscription() {
    state = state.copyWith(transcribedText: null, error: null);
  }

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }
}

/// Provider for voice service
final voiceServiceProvider = Provider<VoiceService>((ref) {
  return VoiceService();
});

/// Provider for voice state notifier
final voiceProvider = StateNotifierProvider<VoiceNotifier, VoiceState>((ref) {
  return VoiceNotifier();
});
