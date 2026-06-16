import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'dart:developer' as developer;

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final String reference;
  final Map<String, dynamic> orderData;
  final Function(String reference, Map<String, dynamic> orderData)
      onPaymentComplete;
  final VoidCallback onPaymentCancel;

  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.reference,
    required this.orderData,
    required this.onPaymentComplete,
    required this.onPaymentCancel,
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final InAppWebViewController _controller;
  bool _isLoading = true;
  String _currentUrl = '';
  bool _paymentCompleted = false;
  bool _isNavigatingBack = false;
  Timer? _paymentTimeout;
  double _progress = 0;
  final GlobalKey webViewKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _paymentTimeout = Timer(const Duration(minutes: 10), () {
      if (!_paymentCompleted && mounted) {
        _showErrorDialog('Payment timed out. Please try again.', fatal: true);
      }
    });
  }

  @override
  void dispose() {
    _paymentTimeout?.cancel();
    super.dispose();
  }

  Future<void> _injectJavaScriptMonitor() async {
    try {
      await _controller.evaluateJavascript(source: '''
      // Enhanced success detection
      function detectSuccess() {
        try {
          // Check URL parameters
          const urlParams = new URLSearchParams(window.location.search);
          if (urlParams.has('status') && ['success', 'completed'].includes(urlParams.get('status').toLowerCase())) {
            return true;
          }
          
          // Check for common success elements
          const successElements = [
            '.success', '.payment-success', '.status-success',
            '.success-message', '.thank-you', '.order-confirmation'
          ];
          
          for (const selector of successElements) {
            if (document.querySelector(selector)) {
              return true;
            }
          }
          
          // Check page content
          const bodyText = document.body.innerText.toLowerCase();
          const successIndicators = [
            'payment successful', 'thank you for your payment',
            'transaction completed', 'order confirmed', 'transaction successful',
            'your order has been received', 'payment complete'
          ];
          
          return successIndicators.some(indicator => bodyText.includes(indicator));
        } catch (e) {
          console.log('Error in success detection:', e);
          return false;
        }
      }

      // Listen for messages from payment gateway
      window.addEventListener('message', function(event) {
        try {
          const data = typeof event.data === 'string' ? JSON.parse(event.data) : event.data;
          if (data.status === 'success' || data.type === 'paymentComplete') {
            window.flutter_inappwebview.callHandler('paymentComplete', '${widget.reference}');
          }
        } catch (e) {
          console.log('Error handling message:', e);
        }
      });

      // Periodically check for success
      const checkInterval = setInterval(function() {
        if (detectSuccess()) {
          clearInterval(checkInterval);
          window.flutter_inappwebview.callHandler('paymentComplete', '${widget.reference}');
        }
      }, 2000);

      // Initial check
      if (detectSuccess()) {
        window.flutter_inappwebview.callHandler('paymentComplete', '${widget.reference}');
      }
    ''');
    } catch (e) {
      if (kDebugMode) developer.log('JavaScript injection error: $e');
    }
  }

  bool _isPaymentCompletionUrl(String url) {
    if (url.isEmpty) return false;

    final uri = Uri.parse(url);
    final path = uri.path.toLowerCase();
    final query = uri.query.toLowerCase();

    // Paystack and backend callback patterns
    if (uri.host.contains('paystack.com') ||
        uri.host.contains('micromatechnologies.com')) {
      if (path.contains('/success') ||
          path.contains('/complete') ||
          path.contains('/callback') ||
          query.contains('status=success') ||
          query.contains('transaction_id=') ||
          query.contains('reference=')) {
        return true;
      }
    }

    // Common success patterns
    const successPaths = [
      '/payment/success',
      '/payment/complete',
      '/thank-you',
      '/order-confirmation',
      '/success',
      '/complete',
    ];

    const successQueries = [
      'status=success',
      'status=completed',
      'payment_status=success',
      'transaction_id=',
      'reference=',
    ];

    return successPaths.any((pattern) => path.contains(pattern)) ||
        successQueries.any((pattern) => query.contains(pattern));
  }

  void _checkPaymentCompletion(String url) {
    if (_isPaymentCompletionUrl(url) && !_paymentCompleted) {
      if (kDebugMode) {
        developer.log('Payment completion detected via URL: $url');
      }
      _handlePaymentCompletion();
    }
  }

  Future<void> _handlePaymentCompletion() async {
    if (_paymentCompleted || !mounted) return;

    setState(() {
      _paymentCompleted = true;
    });

    if (kDebugMode) {
      developer.log(
          'Payment completed successfully for reference: ${widget.reference}');
    }

    // Immediately notify parent of completion
    widget.onPaymentComplete(widget.reference, widget.orderData);

    // Close the webview
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _navigateBackWithSuccess() {
    if (_isNavigatingBack) return;
    _isNavigatingBack = true;

    if (mounted) {
      Navigator.of(context).pop();
      widget.onPaymentComplete(widget.reference, widget.orderData);
    }
  }

  void _showErrorDialog(String message, {bool fatal = false}) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: !fatal,
      builder: (context) => AlertDialog(
        title: const Text('Payment Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (fatal) {
                widget.onPaymentCancel();
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        if (_paymentCompleted) {
          _navigateBackWithSuccess();
          return;
        }

        final shouldClose = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Cancel Payment?'),
                content:
                    const Text('Are you sure you want to cancel this payment?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('No'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Yes'),
                  ),
                ],
              ),
            ) ??
            false;

        if (shouldClose && context.mounted) {
          widget.onPaymentCancel();
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Complete Payment'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (_paymentCompleted) {
                _navigateBackWithSuccess();
              } else {
                final shouldClose = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Cancel Payment?'),
                        content: const Text(
                            'Are you sure you want to cancel this payment?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('No'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Yes'),
                          ),
                        ],
                      ),
                    ) ??
                    false;

                if (shouldClose && mounted) {
                  Navigator.of(context).pop();
                  widget.onPaymentCancel();
                }
              }
            },
          ),
        ),
        body: Column(
          children: [
            if (_isLoading || _progress < 1)
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).primaryColor,
                ),
              ),
            Expanded(
              child: InAppWebView(
                key: webViewKey,
                initialUrlRequest: URLRequest(url: WebUri(widget.paymentUrl)),
                onWebViewCreated: (controller) {
                  _controller = controller;
                  // Add JavaScript handler for payment completion
                  controller.addJavaScriptHandler(
                    handlerName: 'paymentComplete',
                    callback: (args) {
                      if (!_paymentCompleted) {
                        _handlePaymentCompletion();
                      }
                      return null;
                    },
                  );
                },
                onLoadStart: (controller, url) async {
                  setState(() {
                    _isLoading = true;
                    _currentUrl = url?.toString() ?? '';
                  });
                  if (kDebugMode) {
                    developer.log('Page started loading: $_currentUrl');
                  }

                  if (!_paymentCompleted) {
                    _checkPaymentCompletion(_currentUrl);
                  }
                },
                onLoadStop: (controller, url) async {
                  setState(() {
                    _isLoading = false;
                    _currentUrl = url?.toString() ?? '';
                  });
                  if (kDebugMode) {
                    developer.log('Page finished loading: $_currentUrl');
                  }

                  if (!_paymentCompleted) {
                    _checkPaymentCompletion(_currentUrl);
                    await _injectJavaScriptMonitor();
                  }
                },
                onReceivedError: (InAppWebViewController controller,
                    WebResourceRequest request, WebResourceError error) {
                  if (kDebugMode) {
                    developer.log('WebView error: ${error.description}');
                  }
                  _showErrorDialog(
                      'Payment page failed to load. Please try again.');
                },
                onProgressChanged: (controller, progress) {
                  setState(() {
                    _progress = progress / 100;
                  });
                },
                onUpdateVisitedHistory: (controller, url, androidIsReload) {
                  _checkPaymentCompletion(url?.toString() ?? '');
                },
              ),
            ),
          ],
        ),
        floatingActionButton: _paymentCompleted
            ? FloatingActionButton.extended(
                onPressed: _navigateBackWithSuccess,
                icon: const Icon(Icons.check_circle),
                label: const Text('Return to App'),
                backgroundColor: Colors.green,
              )
            : null,
      ),
    );
  }
}
