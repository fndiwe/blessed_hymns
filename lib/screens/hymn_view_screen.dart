import 'package:blessed_hymns/utils/midi_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/db.dart';
import '../models/hymn.dart';
import '../providers/settings_provider.dart';

class HymnViewScreen extends StatefulWidget {
  final int hymnNumber;

  const HymnViewScreen({super.key, required this.hymnNumber});

  @override
  State<HymnViewScreen> createState() => _HymnViewScreenState();
}

class _HymnViewScreenState extends State<HymnViewScreen> {
  late Future<Hymn?> _hymnFuture;
  bool _isPlaying = false;
  int _repeatIndex = 0;
  bool _isFavorite = false;
  double _fontSize = 16;
  double _lineHeight = 1.6;
  bool _showFontControls = false;
  bool _isManualPauseOrStop = false;
  Hymn? _loadedHymn;
  final MidiPlayerController _midiPlayer = MidiPlayerController.instance;
  static const Duration _repeatPauseDuration = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _hymnFuture = DBProvider.getHymn(widget.hymnNumber).then((hymn) {
      if (hymn != null) {
        _isFavorite = hymn.favorite;
      }
      return hymn;
    });
    _midiPlayer.addListener(_onMidiStateChanged);
    _midiPlayer.initialize();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = context.watch<SettingsProvider>();
    _fontSize = settings.fontSize;
    _lineHeight = settings.lineHeight;
  }

  Future<void> _playMidi(String? midiFile) async {
    if (midiFile == null || midiFile.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('MIDI file not available.')),
        );
      }
      return;
    }

    final hymn = await _hymnFuture;
    if (hymn == null) return;

    try {
      await _midiPlayer.initialize();
      _isManualPauseOrStop = false;
      if (_midiPlayer.isPlaying) {
        _midiPlayer.stop();
      }

      _loadedHymn = hymn;
      _repeatIndex = 0;
      if (mounted) {
        setState(() {
          _isPlaying = true;
        });
      }

      await _midiPlayer.playMidiAsset('assets/$midiFile');
    } catch (e) {
      if (mounted) {
        setState(() => _isPlaying = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error playing MIDI: $e')));
      }
    }
  }

  void _onMidiStateChanged() async {
    final isPlaying = _midiPlayer.isPlaying;
    final repeatSections = context.read<SettingsProvider>().repeatSections;

    if (!mounted) return;

    if (_isPlaying &&
        !isPlaying &&
        !_isManualPauseOrStop &&
        repeatSections &&
        _loadedHymn != null) {
      _repeatIndex += 1;
      if (_repeatIndex < _loadedHymn!.sections.length) {
        await Future.delayed(_repeatPauseDuration);
        await _midiPlayer.playMidiAsset('assets/${_loadedHymn!.midiFile}');
        if (mounted) {
          setState(() {
            _isPlaying = true;
          });
        }
        return;
      }
    }

    if (mounted) {
      setState(() {
        _isPlaying = isPlaying;
      });
    }
  }

  void _stopMidi() async {
    try {
      _isManualPauseOrStop = true;
      _midiPlayer.stop();
      if (mounted) setState(() => _isPlaying = false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error stopping MIDI: $e')));
      }
    }
  }

  void _pauseMidi() {
    _isManualPauseOrStop = true;
    _midiPlayer.pause();
    if (mounted) setState(() => _isPlaying = false);
  }

  @override
  void dispose() {
    _midiPlayer.removeListener(_onMidiStateChanged);
    _stopMidi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final repeatSections = settings.repeatSections;

    return FutureBuilder<Hymn?>(
      future: _hymnFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Loading...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('Error: ${snapshot.error ?? 'Hymn not found'}'),
            ),
          );
        }

        final hymn = snapshot.data!;

        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              _stopMidi();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                hymn.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorite ? Colors.red : null,
                  ),
                  onPressed: () async {
                    await DBProvider.setFavorite(hymn.number, !_isFavorite);
                    if (mounted) {
                      setState(() => _isFavorite = !_isFavorite);
                    }
                  },
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Builder(
                      builder: (context) {
                        final sections = List<HymnSection>.from(hymn.sections);
                        final chorusIndex = sections.indexWhere(
                          (section) => section.type.toLowerCase() == 'chorus',
                        );
                        if (chorusIndex > 1) {
                          final chorusSection = sections.removeAt(chorusIndex);
                          sections.insert(1, chorusSection);
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (int i = 0; i < sections.length; i++)
                              _buildSectionWidget(
                                sections[i],
                                i == 1 &&
                                    sections[i].type.toLowerCase() == 'chorus',
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Display Options',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () {
                          setState(
                            () => _showFontControls = !_showFontControls,
                          );
                        },
                        icon: Icon(
                          _showFontControls
                              ? Icons.expand_less
                              : Icons.expand_more,
                        ),
                        label: Text(_showFontControls ? 'Hide' : 'Show'),
                      ),
                    ],
                  ),
                ),
                if (_showFontControls)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Font Size', style: TextStyle(fontSize: 12)),
                        Slider(
                          value: _fontSize,
                          min: 12,
                          max: 28,
                          divisions: 8,
                          label: _fontSize.toStringAsFixed(0),
                          onChanged: (value) {
                            context.read<SettingsProvider>().setFontSize(value);
                          },
                        ),
                        const Text(
                          'Line Height',
                          style: TextStyle(fontSize: 12),
                        ),
                        Slider(
                          value: _lineHeight,
                          min: 1.0,
                          max: 2.2,
                          divisions: 6,
                          label: _lineHeight.toStringAsFixed(1),
                          onChanged: (value) {
                            context.read<SettingsProvider>().setLineHeight(
                              value,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            floatingActionButton: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FloatingActionButton(
                  heroTag: 'repeat',
                  mini: true,
                  backgroundColor: repeatSections ? Colors.blue : Colors.grey,
                  onPressed: () {
                    settings.setRepeatSections(!repeatSections);
                  },
                  child: Icon(
                    repeatSections ? Icons.repeat : Icons.repeat_on_outlined,
                  ),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  onPressed: _isPlaying
                      ? _pauseMidi
                      : () => _playMidi(hymn.midiFile),
                  child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionWidget(
    HymnSection section,
    bool isChorusAfterFirstVerse,
  ) {
    final isChorus = section.type.toLowerCase() == 'chorus';
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final color = isChorus && isChorusAfterFirstVerse
        ? theme.colorScheme.error
        : textColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (section.number != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                '${section.type[0].toUpperCase()}${section.type.substring(1)} ${section.number}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          if (isChorus)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                'CHORUS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ...section.lines.map((line) {
            return Text(
              line,
              style: TextStyle(
                fontSize: _fontSize,
                height: _lineHeight,
                color: color,
              ),
            );
          }),
        ],
      ),
    );
  }
}
