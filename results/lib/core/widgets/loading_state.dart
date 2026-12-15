import 'dart:async';

import 'package:flutter/material.dart';
import 'package:results/l10n/app_localizations.dart';

class LoadingState extends StatefulWidget {
  const LoadingState({super.key, required this.label, this.onRetry});

  final String label;
  final VoidCallback? onRetry;

  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _waitForData();
  }

  void _waitForData() {
    _timer?.cancel();
    _slow = false;
    if (widget.onRetry != null) {
      // Keep the subscription alive so late data still opens the page.
      _timer = Timer(const Duration(seconds: 15), () {
        setState(() => _slow = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_slow && widget.onRetry != null) {
      return Center(
        child: FilledButton.icon(
          onPressed: () {
            setState(_waitForData);
            widget.onRetry!();
          },
          icon: const Icon(Icons.refresh),
          label: Text(AppLocalizations.of(context).settingsRetry),
        ),
      );
    }
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Flexible(child: Text(widget.label)),
        ],
      ),
    );
  }
}
