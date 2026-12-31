import 'package:flutter/material.dart';
import '../helpers.dart';
import '../biometric.dart';

class LockScreen extends StatefulWidget {
  final String pin;
  final VoidCallback onUnlock;
  final bool allowFingerprint;

  const LockScreen({super.key, required this.pin, required this.onUnlock, this.allowFingerprint = true});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final ctrl = TextEditingController();
  bool err = false;
  bool bioAvailable = false;

  @override
  void initState() {
    super.initState();
    if (widget.allowFingerprint) _tryFingerprint(auto: true);
  }

  Future<void> _tryFingerprint({bool auto = false}) async {
    final can = await BiometricGate.available();
    if (!mounted) return;
    setState(() => bioAvailable = can);
    if (!can) return;
    final ok = await BiometricGate.verify('Unlock Kharcha Manager');
    if (ok && mounted) widget.onUnlock();
  }

  void submit() {
    if (ctrl.text == widget.pin) {
      widget.onUnlock();
    } else {
      setState(() => err = true);
      ctrl.clear();
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => err = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: goldColor, borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.lock, color: Colors.black87, size: 26),
            ),
            const SizedBox(height: 18),
            const Text('Enter PIN', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 26),
            SizedBox(
              width: 160,
              child: TextField(
                controller: ctrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 4,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 8),
                decoration: InputDecoration(
                  counterText: '',
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: err ? expenseColor : Colors.white24),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: goldColor),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onSubmitted: (_) => submit(),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: submit,
              style: ElevatedButton.styleFrom(backgroundColor: goldColor, foregroundColor: Colors.black87),
              child: const Text('Unlock'),
            ),
            if (bioAvailable && widget.allowFingerprint)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: TextButton.icon(
                  onPressed: _tryFingerprint,
                  icon: const Icon(Icons.fingerprint, color: goldColor),
                  label: const Text('Use fingerprint', style: TextStyle(color: goldColor)),
                ),
              ),
            if (err)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text('Incorrect PIN', style: TextStyle(color: expenseColor)),
              ),
          ],
        ),
      ),
    );
  }
}
