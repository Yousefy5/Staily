import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/profile_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/logic/services/image_storage.dart';
import 'package:staily_app/ui/widgets/item_image.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _avatarPath;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>().profile;
    _name = TextEditingController(text: profile.name);
    _avatarPath = profile.avatarPath;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Runs one slow action and shows a friendly message if it fails.
  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(friendlyMessage(error))));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _changePhoto() => _run(() async {
        final storage = context.read<ImageStorage?>();
        if (storage == null) return;
        final picked = await storage.pick(fromCamera: false);
        if (picked == null) return;
        final stored = await storage.save(picked, 'profile');
        if (mounted) setState(() => _avatarPath = stored);
      });

  Future<void> _save() => _run(() async {
        if (!_formKey.currentState!.validate()) return;
        await context
            .read<ProfileProvider>()
            .update(name: _name.text.trim(), avatarPath: _avatarPath);
        if (mounted) Navigator.pop(context);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ClipOval(
                child: SizedBox(
                  width: 108,
                  height: 108,
                  child: ItemImage(_avatarPath,
                      fallback: const Icon(Icons.person_outline, size: 48)),
                ),
              ),
            ),
            TextButton(
              onPressed: _busy ? null : _changePhoto,
              child: const Text('Change photo'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter your name.'
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
