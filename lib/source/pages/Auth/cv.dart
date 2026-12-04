part of '../index.dart';

class CVScreen extends StatefulWidget {
  const CVScreen({super.key});

  @override
  State<CVScreen> createState() => _CVScreenState();
}

class _CVScreenState extends State<CVScreen> {
  WebViewController? _controller;
  int _loadingProgress = 0;
  String? _errorMessage;

  Future<void> _initWebView() async {
    setState(() {
      _errorMessage = null;
      _loadingProgress = 0;
    });
    try {
      final pref = await SharedPreferences.getInstance();
      final idPegawai = pref.getString("id_pegawai");
      final token = pref.getString("token");
      if (idPegawai == null || idPegawai.isEmpty || token == null || token.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = "Data sesi pegawai tidak ditemukan.";
          });
        }
        return;
      }

      final uri = Uri.parse("https://hris.rsuumc.com/pegawai/$idPegawai?token=$token");
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.white)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (progress) {
              if (mounted) {
                setState(() {
                  _loadingProgress = progress;
                });
              }
            },
            onPageStarted: (_) {
              if (mounted) {
                setState(() {
                  _errorMessage = null;
                });
              }
            },
            onPageFinished: (_) {
              if (mounted) {
                setState(() {
                  _loadingProgress = 100;
                });
              }
            },
            onWebResourceError: (error) {
              if (error.isForMainFrame == true && mounted) {
                setState(() {
                  _errorMessage = "Gagal memuat halaman CV (${error.description}).";
                });
              }
            },
          ),
        )
        ..loadRequest(uri);

      if (mounted) {
        setState(() {
          _controller = controller;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Gagal membuka halaman CV: $e";
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_controller != null && await _controller!.canGoBack()) {
          await _controller!.goBack();
          return;
        }
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: synergyBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          title: const Text(
            "CV Saya",
            style: TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 18,
              color: synergyTextPrimary,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                onTap: () {
                  if (_controller != null) {
                    setState(() {
                      _errorMessage = null;
                      _loadingProgress = 0;
                    });
                    _controller!.reload();
                  } else {
                    _initWebView();
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: synergyPurpleLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.refresh_rounded, size: 20, color: synergyPurple),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: synergyBorder),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFEE2E2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.error_outline_rounded, size: 28, color: synergyRed),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'JakartaSansMedium',
                              fontSize: 13,
                              color: synergyTextMuted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _initWebView,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: hijau,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text(
                              "Muat Ulang",
                              style: TextStyle(fontFamily: 'JakartaSansBold'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : _controller == null
                  ? const Center(child: CupertinoActivityIndicator())
                  : Stack(
                      children: [
                        WebViewWidget(controller: _controller!),
                        if (_loadingProgress < 100)
                          LinearProgressIndicator(
                            value: _loadingProgress > 0 ? _loadingProgress / 100 : null,
                            color: hijau,
                            backgroundColor: synergyPurpleLight,
                          ),
                      ],
                    ),
        ),
      ),
    );
  }
}
