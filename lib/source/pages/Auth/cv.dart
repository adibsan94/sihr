part of '../index.dart';

class CVScreen extends StatefulWidget {
  const CVScreen({super.key});

  @override
  State<CVScreen> createState() => _CVScreenState();
}

class _CVScreenState extends State<CVScreen> {
  bool _isLaunching = true;
  String? _errorMessage;

  Future<void> _openCv() async {
    setState(() {
      _isLaunching = true;
      _errorMessage = null;
    });
    try {
      final pref = await SharedPreferences.getInstance();
      final idPegawai = pref.getString("id_pegawai");
      final token = pref.getString("token");
      final uri = Uri.parse("https://hris.rsuumc.com/pegawai/$idPegawai?token=$token");
      final launched = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      if (!launched && mounted) {
        setState(() {
          _errorMessage = "Tidak dapat membuka halaman CV.";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Gagal membuka halaman CV: $e";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLaunching = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _openCv();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CV Saya"),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _isLaunching
                ? const CupertinoActivityIndicator()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_errorMessage != null) ...[
                        Text(_errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                      ],
                      ElevatedButton(
                        onPressed: _openCv,
                        child: const Text("Buka CV Saya"),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
