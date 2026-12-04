import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../helpers.dart';

// Round profile picture (or the initial of the name when no picture is set).
class ProfileAvatar extends StatelessWidget {
  final String? photoB64;
  final String name;
  final double radius;

  const ProfileAvatar({super.key, required this.photoB64, required this.name, this.radius = 20});

  Uint8List? _bytes() {
    final p = photoB64;
    if (p == null || p.isEmpty) return null;
    try {
      return base64Decode(p);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes();
    final initial = name.trim().isEmpty ? '' : name.trim()[0].toUpperCase();
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFFF0CE85), goldDeep]),
        border: Border.all(color: goldColor, width: radius >= 30 ? 2.5 : 1.5),
      ),
      child: ClipOval(
        child: bytes != null
            ? Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true)
            : Center(
                child: initial.isEmpty
                    ? Icon(Icons.person, color: Colors.black87, size: radius * 1.1)
                    : Text(initial, style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: radius * 0.95)),
              ),
      ),
    );
  }
}

// Change the profile picture and the name shown in the app.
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
  String? photo;
  bool changed = false;
  bool busy = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.name);
    photo = widget.photoB64;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    try {
      // small square-ish picture keeps the saved profile light
      final x = await _picker.pickImage(source: source, maxWidth: 360, maxHeight: 360, imageQuality: 75);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (!mounted) return;
      setState(() {
        photo = base64Encode(bytes);
        changed = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open the picture: $e')));
      }
    }
  }

  void _save() {
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your name')));
      return;
    }
    setState(() => busy = true);
    final photoChanged = photo != widget.photoB64;
    widget.onSave(
      name: name,
      photoB64: photoChanged ? photo : null,
      removePhoto: photoChanged && (photo == null || photo!.isEmpty),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final shownName = nameCtrl.text.trim().isEmpty ? widget.name : nameCtrl.text.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                ProfileAvatar(photoB64: photo, name: shownName, radius: 56),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: goldColor,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _pick(ImageSource.gallery),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.camera_alt, size: 20, color: Colors.black87),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Take photo'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          if (photo != null && photo!.isNotEmpty)
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: () => setState(() {
                  photo = null;
                  changed = true;
                }),
                child: const Text('Remove picture'),
              ),
            ),
          const SizedBox(height: 18),
          TextField(
            controller: nameCtrl,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() => changed = true),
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
            child: ElevatedButton(
              onPressed: busy ? null : _save,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }
}
