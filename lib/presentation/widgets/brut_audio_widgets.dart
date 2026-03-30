import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/design/brut_theme.dart';

class BrutAudioWaveform extends StatefulWidget {
  final Stream<double>? amplitudeStream;
  final bool isRecording;

  const BrutAudioWaveform({
    super.key,
    required this.amplitudeStream,
    required this.isRecording,
  });

  @override
  State<BrutAudioWaveform> createState() => _BrutAudioWaveformState();
}

class _BrutAudioWaveformState extends State<BrutAudioWaveform> {
  final List<double> _amplitudes = List.filled(30, 0.1);
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _subscription?.cancel();
    if (widget.amplitudeStream != null) {
      _subscription = widget.amplitudeStream!.listen((amp) {
        if (mounted && widget.isRecording) {
          setState(() {
            _amplitudes.removeAt(0);
            // Convert dB to a 0.0 - 1.0 range roughly
            double normalized = (amp + 60) / 60;
            _amplitudes.add(normalized.clamp(0.1, 1.0));
          });
        }
      });
    }
  }

  @override
  void didUpdateWidget(BrutAudioWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording != oldWidget.isRecording || widget.amplitudeStream != oldWidget.amplitudeStream) {
      _startListening();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: double.infinity,
      decoration: BoxDecoration(
        color: BrutColors.kSweetDaisy,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: _amplitudes.map((amp) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutBack,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 5,
              height: widget.isRecording ? (20 + 30 * amp) : 4,
              decoration: BoxDecoration(
                color: widget.isRecording 
                  ? BrutColors.kBlack 
                  : BrutColors.kBlack.withValues(alpha: 0.2),
                border: widget.isRecording 
                  ? null 
                  : Border.all(color: BrutColors.kBlack, width: 0.5),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class BrutAudioPlayer extends StatefulWidget {
  final String source;
  final VoidCallback onDelete;

  const BrutAudioPlayer({
    super.key,
    required this.source,
    required this.onDelete,
  });

  @override
  State<BrutAudioPlayer> createState() => _BrutAudioPlayerState();
}

class _BrutAudioPlayerState extends State<BrutAudioPlayer> {
  late AudioPlayer _player;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playerState = s);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _playerState = PlayerState.stopped;
          _position = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    try {
      if (_playerState == PlayerState.playing) {
        await _player.pause();
      } else {
        await _player.play(DeviceFileSource(widget.source));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to play audio')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BrutColors.kSage,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Row(
        children: [
          Semantics(
            label: _playerState == PlayerState.playing ? 'Pause' : 'Play',
            button: true,
            child: GestureDetector(
              onTap: _togglePlay,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BrutColors.kBlack,
                  border: Border.all(color: BrutColors.kBlack, width: 2),
                ),
                child: Icon(
                  _playerState == PlayerState.playing 
                    ? PhosphorIconsFill.pause 
                    : PhosphorIconsFill.play,
                  color: BrutColors.kSweetDaisy,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VOICE NOTE',
                  style: GoogleFonts.archivoBlack(fontSize: 12),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  child: LinearProgressIndicator(
                    value: _duration.inMilliseconds > 0 
                      ? _position.inMilliseconds / _duration.inMilliseconds 
                      : 0.0,
                    backgroundColor: BrutColors.kBlack.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation(BrutColors.kBlack),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Semantics(
            label: 'Delete voice note',
            button: true,
            child: GestureDetector(
              onTap: widget.onDelete,
              child: const Icon(PhosphorIconsBold.trash, color: BrutColors.kBlack),
            ),
          ),
        ],
      ),
    );
  }
}
