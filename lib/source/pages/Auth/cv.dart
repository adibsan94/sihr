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
        appBar: AppBar(
          title: const Text("CV Saya"),
          actions: [
            IconButton(
              onPressed: () {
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
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: merah),
                        const SizedBox(height: 12),
                        Text(_errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _initWebView,
                          child: const Text("Muat Ulang"),
                        ),
                      ],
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
