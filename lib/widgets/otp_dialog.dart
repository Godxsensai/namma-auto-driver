import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class OtpDialog extends StatefulWidget {
  final String demoHintOtp;
  final Future<bool> Function(String otp) onVerify;

  const OtpDialog({
    super.key,
    required this.demoHintOtp,
    required this.onVerify,
  });

  @override
  State<OtpDialog> createState() => _OtpDialogState();
}

class _OtpDialogState extends State<OtpDialog> {
  final _controller = TextEditingController();
  String? _errorText;
  bool _verifying = false;

  Future<void> _submit() async {
    setState(() {
      _verifying = true;
      _errorText = null;
    });
    final ok = await widget.onVerify(_controller.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _verifying = false;
        _errorText = 'Invalid OTP. Ask customer for 4-digit PIN.';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surfaceDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Enter Start Trip OTP',
        style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Demo OTP: ${widget.demoHintOtp}',
            style: const TextStyle(color: AppTheme.neonBlue, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              letterSpacing: 12,
              fontWeight: FontWeight.w900,
              color: AppTheme.neonYellow,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppTheme.cardDark,
              errorText: _errorText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
        ),
        ElevatedButton(
          onPressed: _verifying ? null : _submit,
          child: _verifying
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                )
              : const Text('START TRIP'),
        ),
      ],
    );
  }
}
