
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_wireguard/flutter_wireguard.dart' as wg;

void main() {
  runApp(const OmniVPN());
}

class OmniVPN extends StatelessWidget {
  const OmniVPN({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Omni VPN',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080611),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B5CFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  bool connected = false;
  bool busy = false;
  bool importing = false;

  String configName = 'Конфигурация не загружена';
  String? configText;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    refreshStatus();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: const Color(0xFF342052),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> refreshStatus() async {
    try {
      final status = await wg.status('omni');

      if (!mounted) return;

      setState(() {
        connected = status.state == wg.TunnelState.up;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        connected = false;
      });
    }
  }

  Future<void> importConfig() async {
    if (busy || importing) return;

    setState(() {
      importing = true;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: true,
      );

      if (!mounted) return;

      if (result == null || result.files.isEmpty) {
        message('Файл не выбран');
        return;
      }

      final file = result.files.single;

      if (!file.name.toLowerCase().endsWith('.conf')) {
        message('Выбери файл .conf');
        return;
      }

      if (file.bytes == null || file.bytes!.isEmpty) {
        message('Не удалось прочитать файл');
        return;
      }

      final text = utf8.decode(file.bytes!);

      final hasInterface = RegExp(
        r'^\s*\[Interface\]\s*$',
        multiLine: true,
      ).hasMatch(text);

      final hasPeer = RegExp(
        r'^\s*\[Peer\]\s*$',
        multiLine: true,
      ).hasMatch(text);

      final hasPrivateKey = RegExp(
        r'^\s*PrivateKey\s*=',
        multiLine: true,
      ).hasMatch(text);

      final hasPublicKey = RegExp(
        r'^\s*PublicKey\s*=',
        multiLine: true,
      ).hasMatch(text);

      final hasEndpoint = RegExp(
        r'^\s*Endpoint\s*=',
        multiLine: true,
      ).hasMatch(text);

      if (!hasInterface ||
          !hasPeer ||
          !hasPrivateKey ||
          !hasPublicKey ||
          !hasEndpoint) {
        message('Некорректная конфигурация WireGuard');
        return;
      }

      // Проверяем конфигурацию до подключения.
      // Сам туннель здесь ещё не запускается.
      setState(() {
        configText = text;
        configName = file.name;
        connected = false;
      });

      message('Конфигурация импортирована');
    } catch (e) {
      message('Ошибка импорта: $e');
    } finally {
      if (mounted) {
        setState(() {
          importing = false;
        });
      }
    }
  }

  Future<void> toggleVPN() async {
    if (busy) return;

    if (!connected && configText == null) {
      message('Сначала импортируй конфигурацию');
      return;
    }

    setState(() {
      busy = true;
    });

    try {
      if (connected) {
        await wg.stop('omni');

        if (!mounted) return;

        setState(() {
          connected = false;
        });

        message('VPN отключён');
      } else {
        message('Запрашиваем разрешение Android...');

        // Запуск настоящего WireGuard-туннеля.
        await wg.start('omni', configText!);

        if (!mounted) return;

        setState(() {
          connected = true;
        });

        message('WireGuard запущен');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        connected = false;
      });

      message('Ошибка VPN: $e');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: SpacePainter(controller.value),
                );
              },
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final planetSize = (constraints.maxWidth * 0.76)
                    .clamp(230.0, 310.0)
                    .toDouble();

                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 18,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 12),

                          const Text(
                            'OMNI VPN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 7,
                              color: Color(0xFFBD83FF),
                            ),
                          ),

                          const SizedBox(height: 7),

                          const Text(
                            'YOUR CONNECTION TO THE UNIVERSE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 2.5,
                              color: Colors.white54,
                            ),
                          ),

                          const SizedBox(height: 48),

                          GestureDetector(
                            onTap: busy ? null : toggleVPN,
                            child: SizedBox(
                              width: planetSize,
                              height: planetSize,
                              child: AnimatedBuilder(
                                animation: controller,
                                builder: (context, child) {
                                  return Transform.rotate(
                                    angle: connected
                                        ? controller.value *
                                            math.pi * 2
                                        : 0,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            const Color(0xFFBD83FF)
                                                .withOpacity(0.20),
                                            const Color(0xFF7135C9)
                                                .withOpacity(0.12),
                                            Colors.transparent,
                                          ],
                                        ),
                                        border: Border.all(
                                          color: connected
                                              ? const Color(0xFF54C8FF)
                                              : const Color(0xFF9255FF),
                                          width: 2.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: connected
                                                ? const Color(0xFF54C8FF)
                                                    .withOpacity(0.5)
                                                : const Color(0xFF8B5CF6)
                                                    .withOpacity(0.4),
                                            blurRadius: connected ? 55 : 38,
                                            spreadRadius: 5,
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: planetSize * 0.66,
                                            height: planetSize * 0.66,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient:
                                                  const RadialGradient(
                                                center: Alignment(-0.3, -0.4),
                                                colors: [
                                                  Color(0xFFE2B5FF),
                                                  Color(0xFF9B5CFF),
                                                  Color(0xFF54249B),
                                                  Color(0xFF160D35),
                                                ],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color:
                                                      const Color(0xFFB36BFF)
                                                          .withOpacity(0.5),
                                                  blurRadius: 35,
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.public,
                                              size: 105,
                                              color: Color(0xFFF0D7FF),
                                            ),
                                          ),

                                          Container(
                                            width: planetSize * 0.91,
                                            height: planetSize * 0.91,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white
                                                    .withOpacity(0.23),
                                              ),
                                            ),
                                          ),

                                          Positioned(
                                            top: planetSize * 0.12,
                                            right: planetSize * 0.19,
                                            child: const Icon(
                                              Icons.auto_awesome,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 35),

                          Text(
                            busy
                                ? 'PLEASE WAIT'
                                : connected
                                    ? 'VPN CONNECTED'
                                    : 'DISCONNECTED',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              color: connected
                                  ? const Color(0xFF54C8FF)
                                  : Colors.white,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            busy
                                ? 'Выполняется операция...'
                                : connected
                                    ? 'WireGuard-туннель запущен'
                                    : 'Нажми на планету для подключения',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 35),

                          Text(
                            configName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 15),

                          SizedBox(
                            width: 290,
                            height: 58,
                            child: OutlinedButton.icon(
                              onPressed: busy || importing
                                  ? null
                                  : importConfig,
                              icon: importing
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.upload_file,
                                      color: Color(0xFFBD83FF),
                                    ),
                              label: Text(
                                importing
                                    ? 'Загрузка...'
                                    : 'Импорт конфигурации',
                                style: const TextStyle(
                                  color: Color(0xFFD8B8FF),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFF9B75C9),
                                  width: 1.3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(35),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 35),

                          const Text(
                            'OMNI VPN • GALAXY EDITION',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white30,
                              letterSpacing: 2.5,
                              fontSize: 11,
                            ),
                          ),

                          const SizedBox(height: 15),
                        ],
                      ),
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
}

class SpacePainter extends CustomPainter {
  final double animation;

  SpacePainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    final nebulae = [
      Offset(size.width * 0.15, size.height * 0.28),
      Offset(size.width * 0.88, size.height * 0.52),
      Offset(size.width * 0.40, size.height * 0.83),
      Offset(size.width * 0.70, size.height * 0.15),
    ];

    for (int i = 0; i < nebulae.length; i++) {
      final pulse = 0.8 +
          0.2 * (1 + math.sin(animation * 6.28 + i)) / 2;

      final center = nebulae[i] +
          Offset(
            math.sin(animation * 6.28 + i) * 22,
            math.cos(animation * 6.28 + i) * 18,
          );

      final radius = size.width * 0.48 * pulse;

      paint.shader = RadialGradient(
        colors: [
          i.isEven
              ? const Color(0x668B5CF6)
              : const Color(0x5554C8FF),
          const Color(0x228B5CF6),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
      );

      canvas.drawCircle(center, radius, paint);
    }

    paint.shader = null;

    for (int i = 0; i < 125; i++) {
      final x = (i * 73.7) % size.width;
      final y = (i * 113.3) % size.height;

      final twinkle = 0.25 +
          0.75 * (1 + math.sin(animation * 12 + i)) / 2;

      paint.color = Colors.white.withOpacity(twinkle * 0.75);

      canvas.drawCircle(
        Offset(x, y),
        0.6 + (i % 3) * 0.55,
        paint,
      );
    }

    for (int i = 0; i < 3; i++) {
      final progress =
          (animation * 1.5 + i * 0.37) % 1.0;

      final x = progress * size.width;
      final y = ((i * 0.29 + progress * 0.65) % 0.8) *
          size.height;

      paint.color = Colors.white.withOpacity(
        progress > 0.85 ? 0 : 0.75,
      );

      paint.strokeWidth = 1.5;
      paint.strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(x, y),
        Offset(x - 42, y - 20),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SpacePainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}
