import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../helpers.dart';
import 'auth_screen.dart';

// Lets a person permanently delete the account and all of its data (required by Google Play).
class DeleteAccountScreen extends StatefulWidget {
  final String email;

  const DeleteAccountScreen({super.key, required this.email});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final passCtrl = TextEditingController();
  bool confirmed = false;
  bool busy = false;
  bool showPass = false;
  String? error;

  @override
  void dispose() {
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      setState(() => error = 'You are not signed in.');
      return;
    }
    if (passCtrl.text.isEmpty) {
      setState(() => error = 'Please enter your password to confirm.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      // proves it is really the owner (also needed by Firebase for this action)
      final cred = EmailAuthProvider.credential(email: user.email!, password: passCtrl.text);
      await user.reauthenticateWithCredential(cred);

      final db = FirebaseFirestore.instance;
      final userDoc = db.collection('users').doc(user.uid);
      try {
        final snap = await userDoc.get();
        final code = snap.data()?['myMilkLinkCode']?.toString();
        if (code != null && code.isNotEmpty) {
          await db.collection('milk_link_codes').doc(code).delete();
        }
      } catch (_) {
        // the link code is a small extra; never stop the deletion for it
      }
      await userDoc.delete();
      await AccountVault.remove(widget.email);
      await user.delete();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on FirebaseAuthException catch (e) {
      final wrong = e.code == 'wrong-password' || e.code == 'invalid-credential';
      if (mounted) {
        setState(() => error = wrong ? 'That password is not correct.' : (e.message ?? 'Could not delete the account. Please try again.'));
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Could not delete the account. Please check your internet and try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delete Account')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.warning_amber_rounded, size: 52, color: expenseColor),
          const SizedBox(height: 14),
          const Text('Delete this account and all its data?', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
            'This permanently removes ${widget.email} and everything saved in it: expenses, income, savings goals, milk records, Kundlis, reminders and settings. '
            'It cannot be undone. Bills already shared with a milkman or customer outside the app are not affected.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.grey),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: passCtrl,
            obscureText: !showPass,
            decoration: InputDecoration(
              labelText: 'Your password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(showPass ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => showPass = !showPass),
              ),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: confirmed,
            onChanged: (v) => setState(() => confirmed = v ?? false),
            title: const Text('I understand that my data will be deleted for good', style: TextStyle(fontSize: 13)),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(error!, style: const TextStyle(color: expenseColor)),
            ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: (busy || !confirmed) ? null : _delete,
              style: ElevatedButton.styleFrom(backgroundColor: expenseColor, foregroundColor: Colors.white),
              child: busy
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                  : const Text('Delete my account', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
