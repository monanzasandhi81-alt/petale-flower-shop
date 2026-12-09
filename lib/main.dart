
import 'package:flutter/material.dart';
import 'dart:async';
import 'login_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// =====================================================
// GLOBAL THEME CONTROLLER
// =====================================================

final ValueNotifier<ThemeMode> themeNotifier =
ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const FlowerShopApp());
}
class FlowerShopApp extends StatelessWidget {
  const FlowerShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "Flower Shop",

          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFFFF7FA),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFF48FB1),
            ),
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF171114),
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.pink,
              brightness: Brightness.dark,
            ),
          ),

          themeMode: themeMode,

          home: const SplashScreen(),
        );
      },
    );
  }
}

// =====================================================
// AESTHETIC SPLASH SCREEN
// =====================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _rotateController;

  late Animation<double> _logoScale;
  late Animation<double> _fadeText;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _logoScale = Tween<double>(
      begin: 0.6,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeText = CurvedAnimation(
      parent: _textController,
      curve: Curves.easeIn,
    );

    _logoController.forward();
    _textController.forward();
    _rotateController.repeat();

    Timer(const Duration(seconds: 4), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8FB),
              Color(0xFFFFE5EE),
              Color(0xFFFFF6FA),
            ],
          ),
        ),
        child: Stack(
          children: [
            // TOP FLOWERS

            Positioned(
              top: -20,
              left: -10,
              child: Opacity(
                opacity: 0.18,
                child: Text(
                  "🌸",
                  style: TextStyle(fontSize: size.width * 0.38),
                ),
              ),
            ),

            Positioned(
              top: 70,
              right: 15,
              child: Opacity(
                opacity: 0.25,
                child: const Text(
                  "🌷",
                  style: TextStyle(fontSize: 55),
                ),
              ),
            ),

            // BOTTOM FLOWERS

            Positioned(
              bottom: -10,
              right: -5,
              child: Opacity(
                opacity: 0.22,
                child: Text(
                  "🌺",
                  style: TextStyle(fontSize: size.width * 0.42),
                ),
              ),
            ),

            Positioned(
              bottom: 110,
              left: 20,
              child: Opacity(
                opacity: 0.18,
                child: const Text(
                  "🌸",
                  style: TextStyle(fontSize: 42),
                ),
              ),
            ),

            // FLOATING PETALS

            const Positioned(
              top: 180,
              left: 40,
              child: Text(
                "✦",
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFFF4B6C7),
                ),
              ),
            ),

            const Positioned(
              top: 250,
              right: 45,
              child: Text(
                "✧",
                style: TextStyle(
                  fontSize: 22,
                  color: Color(0xFFE8A1B5),
                ),
              ),
            ),

            const Positioned(
              bottom: 200,
              right: 70,
              child: Text(
                "✦",
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFFF3C2D0),
                ),
              ),
            ),

            // CENTER CONTENT

            Center(
              child: FadeTransition(
                opacity: _fadeText,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ROTATING OUTER FLOWER

                    RotationTransition(
                      turns: _rotateController,
                      child: Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFF8C8D8),
                            width: 1.5,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            "✿",
                            style: TextStyle(
                              fontSize: 180,
                              color: Color(0x33F48FB1),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // LOGO

                    Transform.translate(
                      offset: const Offset(0, -210),
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF48FB1)
                                    .withOpacity(0.25),
                                blurRadius: 30,
                                spreadRadius: 8,
                              ),
                            ],
                            border: Border.all(
                              color: const Color(0xFFFFD6E3),
                              width: 3,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              "💐",
                              style: TextStyle(fontSize: 70),
                            ),
                          ),
                        ),
                      ),
                    ),

                    Transform.translate(
                      offset: const Offset(0, -190),
                      child: Column(
                        children: [
                          const Text(
                            "Flower Shop",
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1,
                              color: Color(0xFFD85C7F),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              SizedBox(
                                width: 45,
                                child: Divider(
                                  color: Color(0xFFE7A5BA),
                                  thickness: 1,
                                ),
                              ),
                              Padding(
                                padding:
                                EdgeInsets.symmetric(horizontal: 10),
                                child: Icon(
                                  Icons.favorite,
                                  color: Color(0xFFE78AA7),
                                  size: 16,
                                ),
                              ),
                              SizedBox(
                                width: 45,
                                child: Divider(
                                  color: Color(0xFFE7A5BA),
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            "FRESH FLOWERS EVERYDAY",
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 3,
                              color: Color(0xFF9D6A79),
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 35),

                          Column(
                            children: [
                              const SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFE78AA7),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                "Loading...",
                                style: TextStyle(
                                  fontSize: 13,
                                  letterSpacing: 2,
                                  color: Color(0xFFB07A8C),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // BOTTOM TEXT

            const Positioned(
              bottom: 35,
              left: 0,
              right: 0,
              child: Text(
                "Made with love ♡",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFFB78393),
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}