import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InactivityWatcher extends StatefulWidget {
  final Widget child;
  final VoidCallback onTimeout;
  final Duration timeout;

  const InactivityWatcher({
    super.key,
    required this.child,
    required this.onTimeout,
    this.timeout = const Duration(minutes: 3),
  });

  @override
  State<InactivityWatcher> createState() => _InactivityWatcherState();
}

class _InactivityWatcherState extends State<InactivityWatcher> {
  Timer? _timer;
  Timer? _warning;
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _restart();
  }

  bool _onKey(KeyEvent event) {
    _restart();
    return false;
  }

  void _restart() {
    _timer?.cancel();
    _warning?.cancel();
    _warning = Timer(
      widget.timeout - const Duration(seconds: 30),
      _showWarning,
    );
    _timer = Timer(widget.timeout, widget.onTimeout);
  }

  void _showWarning() {
    if (!mounted || _dialogShown) return;
    _dialogShown = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Сессия скоро завершится'),
        content: const Text('Подтвердите, что вы продолжаете работу.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Продолжить работу'),
          ),
        ],
      ),
    ).then((_) {
      _dialogShown = false;
      _restart();
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _timer?.cancel();
    _warning?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _restart(),
    onPointerMove: (_) => _restart(),
    onPointerSignal: (_) => _restart(),
    child: widget.child,
  );
}
