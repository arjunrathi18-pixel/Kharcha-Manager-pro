import 'package:flutter/material.dart';
import '../helpers.dart';

// The round profile picture is always the Kharcha Manager logo.
class ProfileAvatar extends StatelessWidget {
  final String? photoB64; // kept so existing callers still compile; the logo is always shown
  final String name;
  final double radius;

  const ProfileAvatar({super.key, required this.photoB64, required this.name, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'K' : name.trim()[0].toUpperCase();
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: goldColor, width: radius >= 30 ? 2.5 : 1.5),
      ),
      child: ClipOval(
        child: Image.asset(
          logoAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            alignment: Alignment.center,
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFF0CE85), goldDeep])),
            child: Text(initial, style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: radius * 0.95)),
          ),
        ),
      ),
    );
  }
}

// Change the name shown in the app.
class ProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String? photoB64;
  final void Function({String? name, String? photoB64, bool removePhoto}) onSave;

  const ProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.photoB64,
    required this.onSave,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController nameCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your name')));
      return;
    }
    widget.onSave(name: name);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Name')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: ProfileAvatar(photoB64: null, name: widget.name, radius: 56)),
          const SizedBox(height: 22),
          TextField(
            controller: nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Your name', prefixIcon: Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 12),
          TextField(
            readOnly: true,
            controller: TextEditingController(text: widget.email),
            decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: ElevatedButton(onPressed: _save, child: const Text('Save')),
          ),
        ],
      ),
    );
  }
}
