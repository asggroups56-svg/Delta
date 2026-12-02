import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

enum _WebViewRequestError { untrustedOrigin }

class InAppWebView extends StatefulWidget {
  const InAppWebView({super.key, required this.uri, this.headers = const {}});

  final Uri uri;
  final Map<String, String> headers;

  @override
  State<InAppWebView> createState() => _InAppWebViewState();
}

class _InAppWebViewState extends State<InAppWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  int _progress = 0;
  _WebViewRequestError? _requestError;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() => _progress = progress);
          },
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _hasError = false;
              _progress = 0;
              _requestError = null;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = false;
              _hasError = false;
              _progress = 100;
            });
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == false || !mounted) return;
            setState(() {
              _isLoading = false;
              _hasError = true;
              _requestError = null;
            });
          },
        ),
      );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadRequest();
    });
  }

  Map<String, String>? _requestHeaders() {
    _requestError = null;
    final containsAuthorizationHeader = widget.headers.keys.any(
      (key) => key.toLowerCase() == 'authorization',
    );
    if (!containsAuthorizationHeader) return widget.headers;

    final isTrustedOrigin =
        widget.uri.scheme == 'https' &&
        widget.uri.host == 'delta-icloud.com' &&
        widget.uri.port == 5002;
    if (!isTrustedOrigin) {
      _requestError = _WebViewRequestError.untrustedOrigin;
      return null;
    }

    return widget.headers;
  }

  Future<void> _loadRequest() async {
    final headers = _requestHeaders();
    if (headers == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      } else {
        _isLoading = false;
        _hasError = true;
      }
      return;
    }

    await _controller.loadRequest(widget.uri, headers: headers);
  }

  Future<void> _retry() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _progress = 0;
      _requestError = null;
    });
    await _loadRequest();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final requestErrorMessage = switch (_requestError) {
      _WebViewRequestError.untrustedOrigin =>
        isArabic
            ? 'لم يتم إرسال رمز الدخول إلى نطاق غير موثوق'
            : 'The sign-in token was not sent to an untrusted domain',
      null => null,
    };

    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading)
          Align(
            alignment: Alignment.topCenter,
            child: LinearProgressIndicator(
              value: _progress == 0 ? null : _progress / 100,
              minHeight: 3,
            ),
          ),
        if (_hasError)
          ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    requestErrorMessage ??
                        (isArabic
                            ? 'تعذر تحميل الصفحة'
                            : 'Could not load this page'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
