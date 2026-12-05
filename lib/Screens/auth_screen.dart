import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import '../helpers.dart';
import '../biometric.dart';

/* ============================== SAVED ACCOUNTS ============================== */
// Remembered logins live in the phone's encrypted storage (Android Keystore),
// so one tap on an account signs in again.

class SavedAccount {
  final String email;
  final String password;
  final String name;

  const SavedAccount({required this.email, required this.password, required this.name});

  Map<String, dynamic> toJson() => {'email': email, 'password': password, 'name': name};

  factory SavedAccount.fromJson(Map<String, dynamic> j) {
    return SavedAccount(
      email: (j['email'] ?? '').toString(),
      password: (j['password'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
    );
  }
}

class AccountVault {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const String _key = 'saved_accounts_v1';

  static Future<List<SavedAccount>> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<dynamic, dynamic>>()
          .map((m) => SavedAccount.fromJson(Map<String, dynamic>.from(m)))
          .where((a) => a.email.isNotEmpty && a.password.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _write(List<SavedAccount> list) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(list.map((a) => a.toJson()).toList()));
    } catch (_) {}
  }

  // most recently used first
  static Future<void> save(SavedAccount a) async {
    final list = await load();
    list.removeWhere((x) => x.email.toLowerCase() == a.email.toLowerCase());
    list.insert(0, a);
    await _write(list.take(5).toList());
  }

  static Future<void> remove(String email) async {
    final list = await load();
    list.removeWhere((x) => x.email.toLowerCase() == email.toLowerCase());
    await _write(list);
  }
}

/* ============================== LOGIN SCREEN ============================== */

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final dobCtrl = TextEditingController();

  bool isSignup = false;
  bool loading = false;
  bool showPassword = false;
  bool rememberMe = true;
  bool useOtherAccount = false;
  String? error;
  String? info;
  List<SavedAccount> saved = [];
  String? busyEmail; // the saved account currently signing in

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    nameCtrl.dispose();
    phoneCtrl.dispose();
    dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final list = await AccountVault.load();
    if (!mounted) return;
    setState(() => saved = list);
  }

  String _friendly(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'This email is not registered. Please sign up.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'This email is already registered. Please log in.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a little and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please check and try again.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }

  Future<void> _afterSuccess(String email, String password, String name) async {
    if (rememberMe) {
      await AccountVault.save(SavedAccount(email: email, password: password, name: name));
    }
    TextInput.finishAutofillContext();
  }

  Future<void> submit() async {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      setState(() {
        error = 'Please enter both email and password';
        info = null;
      });
      return;
    }
    if (isSignup && (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty || dobCtrl.text.trim().isEmpty)) {
      setState(() {
        error = 'Please also enter your name, phone number and date of birth';
        info = null;
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
      info = null;
    });

    try {
      var name = nameCtrl.text.trim();
      if (isSignup) {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: pass);
        await cred.user?.updateDisplayName(name);
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'profile': {
            'name': name,
            'phone': phoneCtrl.text.trim(),
            'dob': dobCtrl.text.trim(),
            'email': email,
          },
        }, SetOptions(merge: true));
      } else {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);
        name = cred.user?.displayName ?? '';
      }
      await _afterSuccess(email, pass, name);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = _friendly(e));
    } catch (e) {
      if (mounted) setState(() => error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // One tap on a remembered account.
  Future<void> loginWith(SavedAccount a) async {
    setState(() {
      busyEmail = a.email;
      error = null;
      info = null;
    });
    // anyone holding an unlocked phone should not get in with one tap: check the fingerprint first
    final verified = await BiometricGate.confirm('Confirm it is you to log in');
    if (!verified) {
      if (mounted) {
        setState(() {
          busyEmail = null;
          error = 'Fingerprint check was not completed. Try again, or use another account.';
        });
      }
      return;
    }
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: a.email, password: a.password);
      final name = cred.user?.displayName ?? a.name;
      await AccountVault.save(SavedAccount(email: a.email, password: a.password, name: name));
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        final outdated = e.code == 'wrong-password' || e.code == 'invalid-credential';
        setState(() {
          error = outdated ? 'The saved password is out of date. Please enter your new password.' : _friendly(e);
          if (outdated) {
            emailCtrl.text = a.email;
            useOtherAccount = true;
            isSignup = false;
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => busyEmail = null);
    }
  }

  Future<void> forgotPassword() async {
    final email = emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() {
        error = 'Type your email above first, then tap "Forgot password?"';
        info = null;
      });
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        setState(() {
          info = 'A password reset link was sent to $email. Check your inbox (and spam folder).';
          error = null;
        });
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = _friendly(e));
    }
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) dobCtrl.text = DateFormat('dd MMM yyyy').format(picked);
  }

  InputDecoration fieldDecoration(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icon, color: goldColor.withOpacity(0.85), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.07),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: goldColor, width: 1.2)),
    );
  }

  /* ---------- pieces ---------- */

  Widget _hero() {
    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFF0CE85), goldDeep]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: goldColor.withOpacity(0.35), blurRadius: 32, offset: const Offset(0, 12))],
          ),
          child: const Icon(Icons.account_balance_wallet, color: Colors.black87, size: 36),
        ),
        const SizedBox(height: 18),
        const Text(
          appName,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 0.4),
        ),
        const SizedBox(height: 6),
        const Text(
          'Every rupee tracked. Every day planned.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.4),
        ),
        const SizedBox(height: 14),
        const Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            _FeaturePill(Icons.bolt, 'Auto tracking'),
            _FeaturePill(Icons.event_note, 'Panchang'),
            _FeaturePill(Icons.cloud_done_outlined, 'Synced'),
          ],
        ),
      ],
    );
  }

  Widget _savedAccounts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Welcome back', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Tap your account to log in', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12.5)),
        const SizedBox(height: 14),
        ...saved.map((a) {
          final busy = busyEmail == a.email;
          final initial = (a.name.trim().isNotEmpty ? a.name.trim() : a.email)[0].toUpperCase();
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: goldColor.withOpacity(0.25)),
            ),
            child: ListTile(
              onTap: busyEmail != null ? null : () => loginWith(a),
              leading: CircleAvatar(
                backgroundColor: goldColor,
                child: Text(initial, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
              ),
              title: Text(
                a.name.trim().isEmpty ? a.email : a.name.trim().toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.6),
              ),
              subtitle: Text(a.email, style: const TextStyle(color: Colors.white60, fontSize: 12)),
              trailing: busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: goldColor))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Forget this account',
                          icon: const Icon(Icons.close, color: Colors.white38, size: 18),
                          onPressed: () async {
                            await AccountVault.remove(a.email);
                            _loadSaved();
                          },
                        ),
                        const Icon(Icons.arrow_forward_ios, color: goldColor, size: 16),
                      ],
                    ),
            ),
          );
        }),
        TextButton(
          onPressed: () => setState(() => useOtherAccount = true),
          child: const Text('Use another account', style: TextStyle(color: goldColor)),
        ),
      ],
    );
  }

  Widget _modeSwitch() {
    Widget pill(String label, bool selected, VoidCallback onTap) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? goldColor : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: selected ? Colors.black87 : Colors.white70),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          pill('Log in', !isSignup, () => setState(() {
                isSignup = false;
                error = null;
                info = null;
              })),
          pill('Sign up', isSignup, () => setState(() {
                isSignup = true;
                error = null;
                info = null;
              })),
        ],
      ),
    );
  }

  Widget _banner(String text, Color color, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.35))),
        ],
      ),
    );
  }

  Widget _form() {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _modeSwitch(),
          const SizedBox(height: 18),
          if (error != null) _banner(error!, expenseColor, Icons.error_outline),
          if (info != null) _banner(info!, incomeColor, Icons.mark_email_read_outlined),
          if (isSignup) ...[
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              style: const TextStyle(color: Colors.white),
              decoration: fieldDecoration('Full name', Icons.person_outline),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              style: const TextStyle(color: Colors.white),
              decoration: fieldDecoration('Phone number', Icons.phone_outlined),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dobCtrl,
              readOnly: true,
              style: const TextStyle(color: Colors.white),
              decoration: fieldDecoration('Date of birth', Icons.cake_outlined),
              onTap: _pickDob,
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            style: const TextStyle(color: Colors.white),
            decoration: fieldDecoration('Email', Icons.mail_outline),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: passCtrl,
            obscureText: !showPassword,
            autofillHints: [isSignup ? AutofillHints.newPassword : AutofillHints.password],
            style: const TextStyle(color: Colors.white),
            onSubmitted: (_) => loading ? null : submit(),
            decoration: fieldDecoration(
              'Password',
              Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility, color: Colors.white54, size: 20),
                onPressed: () => setState(() => showPassword = !showPassword),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              SizedBox(
                height: 32,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: goldColor,
                  checkColor: Colors.black,
                  visualDensity: VisualDensity.compact,
                  onChanged: (v) => setState(() => rememberMe = v ?? true),
                ),
              ),
              const Expanded(child: Text('Remember me on this phone', style: TextStyle(color: Colors.white70, fontSize: 12.5))),
              if (!isSignup)
                TextButton(
                  onPressed: forgotPassword,
                  child: const Text('Forgot password?', style: TextStyle(color: goldColor, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: loading ? null : submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: goldColor,
                foregroundColor: Colors.black87,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.black87))
                  : Text(isSignup ? 'Create account' : 'Log in', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
          if (saved.isNotEmpty && useOtherAccount)
            TextButton(
              onPressed: () => setState(() {
                useOtherAccount = false;
                error = null;
                info = null;
              }),
              child: const Text('Back to saved accounts', style: TextStyle(color: Colors.white60)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showSaved = saved.isNotEmpty && !useOtherAccount;
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(center: Alignment(-0.6, -1.0), radius: 1.6, colors: [heroDark2, bgDark]),
            ),
          ),
          Positioned(
            top: -70,
            right: -50,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(shape: BoxShape.circle, color: goldColor.withOpacity(0.07)),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(shape: BoxShape.circle, color: goldColor.withOpacity(0.05)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hero(),
                    const SizedBox(height: 26),
                    if (showSaved) ...[
                      if (error != null) _banner(error!, expenseColor, Icons.error_outline),
                      _savedAccounts(),
                    ] else
                      _form(),
                    const SizedBox(height: 18),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline, size: 13, color: Colors.white38),
                        SizedBox(width: 6),
                        Text('Your login is kept encrypted on this phone', style: TextStyle(color: Colors.white38, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeaturePill(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: goldColor.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: goldColor),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }
}
