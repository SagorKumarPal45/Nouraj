import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../core/constants/app_config.dart';
import '../../../l10n/app_strings.dart';

/// AgriVision WebView inside the app shell (bottom nav stays).
/// No Good Morning / profile header — only the scan site + pull-to-refresh.
class DiseaseScanScreen extends StatefulWidget {
  const DiseaseScanScreen({super.key});

  @override
  State<DiseaseScanScreen> createState() => _DiseaseScanScreenState();
}

class _DiseaseScanScreenState extends State<DiseaseScanScreen> {
  static const _refreshChannel = 'NourojRefresh';

  WebViewController? _controller;
  var _loading = true;
  var _progress = 0;
  var _pulling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  Future<void> _initWebView() async {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    late final WebViewController controller;
    controller = WebViewController.fromPlatformCreationParams(params);
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setBackgroundColor(const Color(0xFFF5F7F4));
    await controller.addJavaScriptChannel(
      _refreshChannel,
      onMessageReceived: (_) {
        if (!_pulling) _reload();
      },
    );
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onProgress: (p) {
          if (!mounted) return;
          setState(() => _progress = p);
        },
        onPageStarted: (_) {
          if (!mounted) return;
          setState(() {
            _loading = true;
            _error = null;
          });
        },
        onPageFinished: (_) async {
          if (!mounted) return;
          setState(() {
            _loading = false;
            _pulling = false;
          });
          await _injectPullToRefresh(controller);
        },
        onWebResourceError: (err) {
          if (!mounted) return;
          if (err.isForMainFrame ?? true) {
            setState(() {
              _loading = false;
              _pulling = false;
              _error = 'Could not load AgriVision. Check your internet.';
            });
          }
        },
      ),
    );
    await controller.loadRequest(Uri.parse(AppConfig.agriVisionWebUrl));
    await _enableAndroidFileUpload(controller);

    if (!mounted) return;
    setState(() => _controller = controller);
  }

  /// Chrome-like: pull down at page top → refresh.
  Future<void> _injectPullToRefresh(WebViewController controller) async {
    await controller.runJavaScript('''
(function () {
  if (window.__nourojPullInit) return;
  window.__nourojPullInit = true;
  var startY = 0;
  var armed = false;
  document.addEventListener('touchstart', function (e) {
    startY = e.touches[0].clientY;
    var sy = window.scrollY || document.documentElement.scrollTop || 0;
    armed = sy <= 2;
  }, { passive: true });
  document.addEventListener('touchend', function (e) {
    if (!armed) return;
    var dy = e.changedTouches[0].clientY - startY;
    var sy = window.scrollY || document.documentElement.scrollTop || 0;
    if (sy <= 2 && dy > 90) {
      try { $_refreshChannel.postMessage('1'); } catch (err) {}
    }
    armed = false;
  }, { passive: true });
})();
''');
  }

  Future<void> _enableAndroidFileUpload(WebViewController controller) async {
    final platform = controller.platform;
    if (platform is! AndroidWebViewController) return;

    await platform.setMediaPlaybackRequiresUserGesture(false);
    await platform.setOnShowFileSelector((params) async {
      final source = await _pickSource();
      if (source == null) return <String>[];

      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 92,
        maxWidth: 2048,
      );
      if (file == null) return <String>[];
      return <String>[Uri.file(file.path).toString()];
    });
  }

  Future<ImageSource?> _pickSource() async {
    if (!mounted) return ImageSource.gallery;
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text(AppStrings.takePhoto),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.chooseGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reload() async {
    if (_pulling) return;
    final c = _controller;
    setState(() {
      _pulling = true;
      _error = null;
      _loading = true;
    });
    if (c != null) {
      await c.reload();
    } else {
      await _initWebView();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final theme = Theme.of(context);

    return PopScope(
      canPop: true,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
            : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text(AppStrings.diseaseScanFab),
            centerTitle: false,
            automaticallyImplyLeading: false,
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          body: Stack(
            children: [
              if (_error != null)
                _ErrorPane(message: _error!, onRetry: _reload)
              else if (controller == null)
                const Center(child: CircularProgressIndicator())
              else
                WebViewWidget(controller: controller),
              if (_loading && _error == null)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(minHeight: 2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorPane extends StatelessWidget {
  const _ErrorPane({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text(AppStrings.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
