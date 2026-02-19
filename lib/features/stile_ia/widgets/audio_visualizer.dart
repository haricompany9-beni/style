import 'dart:math';
import 'package:flutter/material.dart';

/// Visualiseur audio avec barres animées
class AudioVisualizer extends StatefulWidget {
  final Stream<double> amplitudeStream;
  final bool isListening;

  const AudioVisualizer({
    super.key,
    required this.amplitudeStream,
    required this.isListening,
  });

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _currentAmplitude = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    widget.amplitudeStream.listen((amplitude) {
      if (mounted) {
        setState(() {
          _currentAmplitude = amplitude;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(7, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final double baseHeight = widget.isListening ? 8.0 : 8.0;
              final double maxHeight = widget.isListening ? 48.0 : 8.0;
              
              // Create wave effect
              final double phase = (index * pi / 3) + (_controller.value * 2 * pi);
              final double waveHeight = widget.isListening
                  ? baseHeight + ((maxHeight - baseHeight) * _currentAmplitude * (0.5 + 0.5 * sin(phase)))
                  : baseHeight;

              return Container(
                width: 4,
                height: waveHeight,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: widget.isListening 
                      ? const Color(0xFFDB2777)
                      : const Color(0xFF9CA3AF),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
