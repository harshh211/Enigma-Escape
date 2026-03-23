import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/hint_overlay.dart';
import '../widgets/timer_widget.dart';


// Goal: Dteramin the numeric value of EYE (Yellow)
class MathScreen extends StatefulWidget {
  const MathScreen({super.key});

  @override
  State<MathScreen> createState() => _MathScreenState();
}

class _MathScreenState extends State<MathScreen> {
  final TextEditingController _yellowController = TextEditingController();

  String _message = '';
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameProvider>().startTimer();
    });
  }
// Alawys disoise cintrolers to prevent memery leak 
  @override
  void dispose() {
    _yellowController.dispose();
    super.dispose();
  }

  void _checkAnswer() {
    final yellowText = _yellowController.text.trim();
// Validate entry 
    if (yellowText.isEmpty) {
      setState(() {
        _message = 'Please enter a value.';
      });
      return;
    }

    final yellow = int.tryParse(yellowText);

    if (yellow == null) {
      setState(() {
        _message = 'Only digits from 0 to 9 are allowed.';
      });
      return;
    }

    if (yellow < 0 || yellow > 9) {
      setState(() {
        _message = 'Use a single digit only.';
      });
      return;
    }

    final isCorrect = (yellow == 5);

    if (isCorrect) {
      setState(() {
        _solved = true;
        _message = 'Correct! Eye = $yellow';
      });
      context.read<GameProvider>().completeLevel('Key');
    } else {
      setState(() {
        _message = 'That answer is not correct. Try again.';
      });
    }
  }

  void _clearInputs() {
    _yellowController.clear();
    setState(() {
      _message = '';
      _solved = false;
    });
  }

  void _showHintDialog() {
    final game = context.read<GameProvider>();
    try {
      game.requestHint();
    } catch (_) {}

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.psychology, color: AppColors.accent),
            SizedBox(width: 8),
            Text(
              'AI Hint',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          ' The Alarm (white) = 1'
          ' The Leaser (red) = 8'
          ' The Eye (yellow) = 5',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
// FOr icon  to color (viusla clue )
  IconData _iconForColor(Color color) {
    if (color == Colors.white) {
      return Icons.notifications_active;
    } else if (color == Colors.red) {
      return Icons.gps_fixed; 
    } else {
      return Icons.remove_red_eye; 
    }
  }

  Color _iconColorForCircle(Color color) {
    if (color == Colors.white) {
      return Colors.black87;
    }
    return Colors.white;
  }

  Widget _circle(Color color, {double size = 48}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          _iconForColor(color),
          color: _iconColorForCircle(color),
          size: size * 0.5,
        ),
      ),
    );
  }

  Widget _buildPuzzleRow(List<Color> colors) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: colors
          .map(
            (c) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _circle(c),
            ),
          )
          .toList(),
    );
  }

  Widget _legendItem({
    required Color color,
    required String label,
  }) {
    return Column(
      children: [
        _circle(color, size: 34),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
// Legend item explaining what each color represent 
  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(color: Colors.white, label: 'Alarm'),
        const SizedBox(width: 20),
        _legendItem(color: Colors.red, label: 'Laser'),
        const SizedBox(width: 20),
        _legendItem(color: Colors.yellow.shade700, label: 'Eye'),
      ],
    );
  }

  Widget _digitInput({
    required String label,
    required Color color,
    required TextEditingController controller,
  }) {
    return Column(
      children: [
        _circle(color, size: 54),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 88,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    const Color white = Colors.white;
    const Color red = Colors.red;
    final Color yellow = Colors.yellow.shade700;

    final double hintProgress = game.hintAvailable
        ? 1.0
        : ((30 - game.hintCooldownRemaining) / 30).clamp(0.0, 1.0);

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('LEVEL 6 — FIND THE EYE'),
            automaticallyImplyLeading: false,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pushNamed(context, '/mission'),
            ),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Text(
                    'EYE',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              const LevelTimerBar(),

              Container(
                color: AppColors.surface,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.psychology,
                      color: AppColors.accent,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      game.hintAvailable
                          ? '🤖 AI Hint ready!'
                          : '🤖 AI Hint in ${game.hintCooldownRemaining}s',
                      style: TextStyle(
                        color: game.hintAvailable
                            ? AppColors.accent
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: game.hintAvailable
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: hintProgress,
                          backgroundColor: AppColors.surfaceLight,
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.accent,
                          ),
                          minHeight: 4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: game.hintAvailable ? _showHintDialog : null,
                    icon: const Icon(Icons.psychology),
                    label: Text(
                      game.hintAvailable
                          ? 'GET AI HINT'
                          : 'WAIT ${game.hintCooldownRemaining}s',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.surfaceLight,
                      disabledForegroundColor: Colors.white54,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 28,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A2A2A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.accent.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'ALARM + LASER + EYE\nWHAT NUMBER IS THE EYE?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildLegend(),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 60, right: 12),
                                  child: Text(
                                    '+',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Column(
                                  children: [
                                    _buildPuzzleRow([white, red, yellow]),
                                    const SizedBox(height: 10),
                                    _buildPuzzleRow([white, red, yellow]),
                                    const SizedBox(height: 10),
                                    _buildPuzzleRow([white, red, yellow]),
                                    const SizedBox(height: 8),
                                    Container(
                                      width: 180,
                                      height: 3,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(height: 12),
                                    _buildPuzzleRow([yellow, yellow, yellow]),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'ENTER ONLY THE EYE DIGIT',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      _digitInput(
                        label: 'EYE',
                        color: yellow,
                        controller: _yellowController,
                      ),

                      const SizedBox(height: 28),

                      if (_message.isNotEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _solved
                                ? AppColors.success.withOpacity(0.12)
                                : AppColors.error.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _solved
                                  ? AppColors.success.withOpacity(0.4)
                                  : AppColors.error.withOpacity(0.4),
                            ),
                          ),
                          child: Text(
                            _message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color:
                                  _solved ? AppColors.success : AppColors.error,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _clearInputs,
                              child: const Text('CLEAR'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _solved ? null : _checkAnswer,
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('CHECK ANSWER'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (game.showHint) const Positioned.fill(child: HintOverlay()),
      ],
    );
  }
}
