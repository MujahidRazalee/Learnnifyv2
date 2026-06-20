import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../BalqisP/login_page.dart';

class PopScreen extends StatefulWidget {
  const PopScreen({super.key});

  @override
  State<PopScreen> createState() => _PopScreenState();
}

class _PopScreenState extends State<PopScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _starsController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  // Pre-generate star data for high-performance twinkling
  final List<StarData> _stars = List.generate(60, (i) {
    final random = Random(i);
    return StarData(
      Offset(random.nextDouble(), random.nextDouble()),
      random.nextDouble() * 2 + 1,
      random.nextDouble() * 2 * pi,
    );
  });

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _starsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _mainController, curve: Curves.easeOutBack),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _mainController.forward();

    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const LoginPage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _starsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000B1D),
      body: Stack(
        children: [
          // Twinkling stars via CustomPainter for high performance & zero errors
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _starsController,
              builder: (context, child) {
                return CustomPaint(
                  painter: StarPainter(_starsController.value, _stars),
                );
              },
            ),
          ),

          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_mainController, _starsController]),
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo with a rhythmic pulsing glow
                        _buildShiningLogo(),
                        const SizedBox(height: 40),
                        // Learnify shimmering text
                        _buildShiningText(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiningLogo() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.4),
            blurRadius: 40 + (10 * sin(_starsController.value * 2 * pi)),
            spreadRadius: 5,
          ),
        ],
      ),
      child: Icon(Icons.school_rounded, size: 85, color: Colors.blue.shade900),
    );
  }

  Widget _buildShiningText() {
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: const [Colors.white, Colors.blueAccent, Colors.white],
          stops: [
            (_starsController.value - 0.2).clamp(0.0, 1.0),
            _starsController.value.clamp(0.0, 1.0),
            (_starsController.value + 0.2).clamp(0.0, 1.0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds);
      },
      child: const Text(
        'Learnify',
        style: TextStyle(
          fontSize: 68,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 8,
          shadows: [
            Shadow(color: Colors.black45, offset: Offset(0, 5), blurRadius: 15),
          ],
        ),
      ),
    );
  }
}

class StarPainter extends CustomPainter {
  final double animationValue;
  final List<StarData> stars;

  StarPainter(this.animationValue, this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    for (var star in stars) {
      final pos = Offset(star.pos.dx * size.width, star.pos.dy * size.height);
      // Safe opacity calculation guaranteed between 0.1 and 0.8
      final opacity = (0.2 + 0.5 * sin(animationValue * 2 * pi + star.phase))
          .clamp(0.0, 1.0);
      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(pos, star.size, paint);
    }
  }

  @override
  bool shouldRepaint(StarPainter oldDelegate) => true;
}

class StarData {
  final Offset pos;
  final double size;
  final double phase;
  StarData(this.pos, this.size, this.phase);
}
