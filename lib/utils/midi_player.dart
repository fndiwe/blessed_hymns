import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import 'package:dart_melty_soundfont/dart_melty_soundfont.dart';

class MidiPlayerController extends ChangeNotifier {
  MidiPlayerController._privateConstructor();
  static final MidiPlayerController instance = MidiPlayerController._privateConstructor();

  static const int _sampleRate = 44100;
  static const int _chunkSize = 2048; 

  Synthesizer? _synthesizer;
  MidiFileSequencer? _sequencer;
  
  bool _isInitialized = false;
  bool _isPlaying = false;

  bool get isInitialized => _isInitialized;
  bool get isPlaying => _isPlaying;

  Future<void> initialize() async {
    if (_isInitialized) return;

    final String soundfontAssetPath = 'assets/TimGM6mb.sf2';
    try {
      // 1. Setup the audio hardware
      await FlutterPcmSound.setup(
        sampleRate: _sampleRate,
        channelCount: 1, 
      );

      // 2. Load the soundfont instruments
      final sf2Data = await rootBundle.load(soundfontAssetPath);
      _synthesizer = Synthesizer.loadByteData(
        sf2Data,
        SynthesizerSettings(sampleRate: _sampleRate),
      );

      _sequencer = MidiFileSequencer(_synthesizer!);

      // 3. Hook up the event-driven callback
      FlutterPcmSound.setFeedCallback((remainingFrames) {
        _feedAudioSamples();
      });

      await FlutterPcmSound.setFeedThreshold(8000);

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint("MidiPlayerController Initialization failed: $e");
      rethrow;
    }
  }

  // The OS will call this whenever it needs audio data
  void _feedAudioSamples() {
    // FIX: If we are paused/stopped, DO NOT feed any data.
    // The hardware buffer will run dry and silence will happen instantly.
    if (_sequencer == null || !_isPlaying) return;

      // 1. Check if the MIDI file has reached the end of its timeline
  if (_sequencer!.endOfSequence) {
    _handleSongFinished();
    return;
  }

    final ArrayInt16 buffer = ArrayInt16.zeros(numShorts: _chunkSize);
    
    _sequencer!.renderMonoInt16(buffer);

    FlutterPcmSound.feed(PcmArrayInt16(bytes: buffer.bytes));
  }

  void _handleSongFinished() {
    _isPlaying = false;

    // Safely trigger UI updates without breaking the audio thread execution
    Future.microtask(() {
      notifyListeners();
    });
  }

  Future<void> _resetSequencer() async {
    if (_synthesizer != null) {
      _sequencer = MidiFileSequencer(_synthesizer!);
    }
  }

  Future<void> playMidiAsset(String midiAssetPath, {bool loop = false}) async {
    if (!_isInitialized) throw StateError("Controller must be initialized first");

    final midiData = await rootBundle.load(midiAssetPath);
    final midiFile = MidiFile.fromByteData(midiData);

    await _resetSequencer();
    _sequencer!.play(midiFile, loop: loop);

    _isPlaying = true;
    notifyListeners();

    _feedAudioSamples();
  }

  /// Pauses the music by halting data delivery
  void pause() {
    _isPlaying = false;
    notifyListeners();
    // The speaker buffer naturally empties in a few milliseconds, resulting in silence.
  }

  /// Stops the music and resets the song timeline back to the beginning
  void stop() {
    _isPlaying = false;
    // Overwrite the old sequencer to wipe clean the current song progress
    if (_synthesizer != null) {
      _sequencer = MidiFileSequencer(_synthesizer!); 
    }
    notifyListeners();
  }
}
