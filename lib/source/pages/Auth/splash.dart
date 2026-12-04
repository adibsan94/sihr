part of '../index.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<AuthCubit>(context).checkSession(context);
    // BlocProvider.of<AuthCubit>(context).session(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: synergyBg,
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: synergyPurpleLight2.withValues(alpha: 0.6),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: synergyPurpleLight.withValues(alpha: 0.9),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: synergyBorder),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF111126).withValues(alpha: 0.05),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Image.network(
                      "https://api.hris.rsuumc.com/storage/assets/img/logo_perusahaan/logo_e629cec4f652fd5211e5f7eeb4324a70.png",
                      height: 140,
                      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                        return Image.asset("assets/images/logoapk.png", height: 140);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Si - HR",
                    style: TextStyle(
                      fontFamily: 'JakartaSansBold',
                      fontSize: 22,
                      color: hijau,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Sistem Informasi Human Resource",
                    style: TextStyle(
                      fontFamily: 'JakartaSansMedium',
                      fontSize: 13,
                      color: synergyTextMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
