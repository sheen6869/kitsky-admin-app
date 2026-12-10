import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

// The live KitSky admin panel. The app only wraps this page —
// admin updates on the website need no new APK.
// No login credentials are stored here; the admin signs in on the page.
const String kAdminUrl = 'https://kitsky.xyz/teacher-test/admin.html';

/// Hosts that stay inside the WebView. Anything else (Google Analytics,
/// Vercel dashboard, WhatsApp links, ...) opens in the system browser —
/// Google sign-in is blocked inside WebViews.
bool _isInAppHost(String host) {
  return host == 'kitsky.xyz' || host.endsWith('.kitsky.xyz');
}

void main() {
  runApp(const KitSkyAdminApp());
}

class KitSkyAdminApp extends StatelessWidget {
  const KitSkyAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KitSky Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFD23F),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F1B2D),
        useMaterial3: true,
      ),
      home: const AdminWebViewPage(),
    );
  }
}

class AdminWebViewPage extends StatefulWidget {
  const AdminWebViewPage({super.key});

  @override
  State<AdminWebViewPage> createState() => _AdminWebViewPageState();
}

class _AdminWebViewPageState extends State<AdminWebViewPage> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0F1B2D))
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri == null || _isInAppHost(uri.host)) {
              return NavigationDecision.navigate;
            }
            // External domain: open in the system browser, not the WebView.
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loading = true;
                _loadError = false;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loading = false);
            }
          },
          onWebResourceError: (error) {
            if (mounted) {
              setState(() {
                _loading = false;
                _loadError = true;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(kAdminUrl));
  }

  Future<void> _reload() async {
    setState(() => _loadError = false);
    await _controller.reload();
  }

  // Android back button: go back in WebView history; exit only at the top.
  Future<bool> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _handleBack()) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_loading && !_loadError) _loadingScreen(),
              if (_loadError) _errorScreen(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadingScreen() {
    return Container(
      color: const Color(0xFF0F1B2D),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/icon-512.png', width: 120, height: 120),
          const SizedBox(height: 20),
          const Text(
            'KitSky Admin',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          const CircularProgressIndicator(color: Color(0xFFFFD23F)),
        ],
      ),
    );
  }

  Widget _errorScreen() {
    return Container(
      color: const Color(0xFF0F1B2D),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/icon-512.png', width: 96, height: 96),
          const SizedBox(height: 20),
          const Text(
            'No internet connection',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Check the internet and try again.',
            style: TextStyle(color: Colors.white70, fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _reload,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD23F),
              foregroundColor: Colors.black,
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
