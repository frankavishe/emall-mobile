import 'package:flutter/material.dart';

/// Full-width filled button that shows a spinner while [onPressed]'s future
/// runs and ignores taps until it completes (no double submits).
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;

  /// May return a Future; the button stays busy until it completes.
  final Future<void> Function()? onPressed;

  /// Forces the loading state, e.g. from a controller.
  final bool loading;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _busy = false;

  Future<void> _handle() async {
    if (_busy || widget.loading) return;
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _busy || widget.loading;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: widget.onPressed == null || busy ? null : _handle,
        child: busy
            ? Semantics(
                label: '${widget.label}, in progress',
                child: const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              )
            : Text(widget.label),
      ),
    );
  }
}
