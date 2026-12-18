
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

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
        scaffoldBackgroundColor: const Color(0xFF090713),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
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
  String config = 'Конфигурация не загружена';

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> importConfig() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['conf'],
    );

    if (result != null) {
      setState(() {
        config = result.files.single.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: StarsPainter(controller.value),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 25),
                const Text(
                  'OMNI VPN',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                    color: Color(0xFFBD83FF),
                  ),
                ),
                const Text(
                  'YOUR CONNECTION TO THE UNIVERSE',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 2,
                    color: Colors.white54,
                  ),
                ),
                const Spacer(),
                RotationTransition(
                  turns: controller,
                  child: Container(
                    width: 235,
                    height: 235,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF8B5CF6),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF8B5CF6)
                              .withOpacity(0.35),
                          blurRadius: 35,
                        )
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.public,
                        size: 105,
                        color: Color(0xFFBD83FF),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 35),
                Text(
                  connected ? 'CONNECTED' : 'DISCONNECTED',
                  style: const TextStyle(
                    fontSize: 20,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      connected = !connected;
                    });
                  },
                  child: Container(
                    width: 170,
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF8B5CF6),
                          Color(0xFFBD83FF),
                        ],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x668B5CF6),
                          blurRadius: 25,
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        connected ? 'ОТКЛЮЧИТЬ' : 'ПОДКЛЮЧИТЬ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 35),
                Text(
                  config,
                  style: const TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: importConfig,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Импорт конфигурации'),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'OMNI VPN • GALAXY EDITION',
                    style: TextStyle(
                      color: Colors.white30,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StarsPainter extends CustomPainter {
  final double animation;

  StarsPainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (int i = 0; i < 90; i++) {
      final x = (i * 73.7) % size.width;
      final y = ((i * 113.3) +
              animation * size.height * (1 + i % 3)) %
          size.height;

      paint.color = Colors.white.withOpacity(
        0.2 + ((i % 5) * 0.13),
      );

      canvas.drawCircle(
        Offset(x, y),
        0.7 + (i % 3) * 0.5,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant StarsPainter oldDelegate) {
    return true;
  }
}
