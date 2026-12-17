import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'exit_dialog.dart';

/// Bọc màn hình gốc: bấm Back thì hiện hộp thoại thoát, đồng ý thì thoát app.
/// Đặt [enabled] = false (ví dụ trên iOS) để không chặn Back.
class ExitDialogScope extends StatefulWidget {
  const ExitDialogScope({
    super.key,
    required this.child,
    this.enabled = true,
    this.config = const ExitDialogConfig(),
  });

  final Widget child;
  final bool enabled;
  final ExitDialogConfig config;

  @override
  State<ExitDialogScope> createState() => _ExitDialogScopeState();
}

class _ExitDialogScopeState extends State<ExitDialogScope> {
  bool _showing = false;

  Future<void> _confirm() async {
    if (_showing) return;
    _showing = true;
    try {
      final exit = await showExitDialog(context, config: widget.config);
      if (exit && mounted) await SystemNavigator.pop();
    } finally {
      _showing = false;
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.enabled,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && widget.enabled) _confirm();
    },
    child: widget.child,
  );
}
