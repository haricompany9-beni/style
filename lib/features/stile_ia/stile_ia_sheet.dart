import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../services/stile_ia_service.dart';
import '../widgets/audio_visualizer.dart';

/// Bottom sheet de l'assistant vocal Stilé IA
class StileIaSheet extends StatefulWidget {
  const StileIaSheet({super.key});

  @override
  State<StileIaSheet> createState() => _StileIaSheetState();
}

class _StileIaSheetState extends State<StileIaSheet> with SingleTickerProviderStateMixin {
  final StileIaService _service = StileIaService.instance;
  final List<_Message> _messages = [];
  
  bool _isListening = false;
  bool _isProcessing = false;
  String _statusText = 'Appuyez pour parler';

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _initializeService();
  }

  Future<void> _initializeService() async {
    await _service.initialize();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      // Stop listening
      setState(() {
        _isProcessing = true;
        _statusText = 'Analyse en cours...';
      });

      final transcript = await _service.stopListening();
      
      if (transcript.isNotEmpty) {
        // Add user message
        setState(() {
          _messages.insert(0, _Message(
            text: transcript,
            isUser: true,
            timestamp: DateTime.now(),
          ));
        });

        // Analyze
        final result = await _service.analyze(transcript);

        // Add IA response
        setState(() {
          _messages.insert(0, _Message(
            text: result.message,
            isUser: false,
            timestamp: DateTime.now(),
          ));
          _isProcessing = false;
          _statusText = 'Appuyez pour parler';
        });

        // Execute action if confirmed
        if (result.needsConfirmation) {
          await _handleResult(result);
        }
      } else {
        setState(() {
          _isProcessing = false;
          _statusText = 'Appuyez pour parler';
        });
      }

      setState(() => _isListening = false);
    } else {
      // Start listening
      final started = await _service.startListening();
      if (started) {
        setState(() {
          _isListening = true;
          _statusText = 'J\'écoute...';
        });
      }
    }
  }

  Future<void> _handleResult(StileResult result) async {
    // Wait for user confirmation (simplified - in real app, show confirmation dialog)
    await Future.delayed(const Duration(seconds: 2));

    switch (result.intent) {
      case StileIntent.createClient:
        if (mounted) {
          context.pop();
          context.push('/clients/new', extra: result.data);
        }
        break;
      case StileIntent.createOrder:
        if (mounted) {
          context.pop();
          context.push('/orders/new', extra: result.data);
        }
        break;
      case StileIntent.addPayment:
        // Open payment sheet (would need implementation)
        break;
      case StileIntent.updateMeasures:
        // Open measures screen
        break;
      case StileIntent.queryOrder:
        // Search and show order
        break;
      case StileIntent.unknown:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag indicator
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF9CA3AF),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFFDB2777), Color(0xFF9D174D)],
                            ).createShader(bounds),
                            child: Text(
                              'Stilé IA',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dites ce que vous voulez faire',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Messages
              Expanded(
                child: _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFF472B6), Color(0xFFDB2777)],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.mic,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Commencez à parler',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E1B4B),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                'Dites "Nouveau client Jean" ou "Créer commande pour Marie"',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        reverse: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          return _MessageBubble(message: message);
                        },
                      ),
              ),

              // Audio zone
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    // Visualizer
                    AudioVisualizer(
                      amplitudeStream: _service.amplitudeStream,
                      isListening: _isListening,
                    ),
                    const SizedBox(height: 12),

                    // Status text
                    Text(
                      _statusText,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: _isListening 
                            ? const Color(0xFFDB2777) 
                            : const Color(0xFF6B7280),
                        fontWeight: _isListening ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Mic button
                    GestureDetector(
                      onTap: _isProcessing ? null : _toggleListening,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final scale = _isListening 
                              ? 1.0 + (_pulseController.value * 0.1)
                              : 1.0;
                          
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                gradient: _isListening
                                    ? const LinearGradient(
                                        colors: [Color(0xFFF472B6), Color(0xFFDB2777)],
                                      )
                                    : null,
                                color: _isListening ? null : const Color(0xFFDB2777),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFDB2777).withOpacity(0.3),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: _isProcessing
                                  ? const Center(
                                      child: SizedBox(
                                        width: 28,
                                        height: 28,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 3,
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      _isListening ? Icons.stop : Icons.mic,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Safe area bottom
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }
}

class _Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  _Message({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class _MessageBubble extends StatelessWidget {
  final _Message message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: message.isUser 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF472B6), Color(0xFFDB2777)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  'S',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser 
                    ? const Color(0xFFDB2777) 
                    : const Color(0xFFFDF2F8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message.text,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: message.isUser 
                      ? Colors.white 
                      : const Color(0xFF111827),
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (message.isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}
