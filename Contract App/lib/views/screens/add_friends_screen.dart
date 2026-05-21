import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/friend_model.dart';
import '../widgets/custom_form_field.dart';

class AddFriendsScreen extends StatefulWidget {
  final dynamic editKey;

  AddFriendsScreen({super.key, this.editKey});

  @override
  State<AddFriendsScreen> createState() => _AddFriendsScreenState();
}

class _AddFriendsScreenState extends State<AddFriendsScreen> {
  Uint8List? _userImage;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  bool get _isEdit => widget.editKey != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final friend =
          Hive.box<FriendModel>('friends').get(widget.editKey);
      if (friend != null) {
        _userImage = friend.friendImage;
        _nameCtrl.text = friend.friendName ?? '';
        _phoneCtrl.text = friend.friendNumber ?? '';
        _descCtrl.text = friend.desc ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked =
        await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() => _userImage = bytes);
  }

  Future<void> _openImageSheet() async {
    final scheme = Theme.of(context).colorScheme;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.10),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: scheme.outline.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  _isEdit ? 'Change photo' : 'Choose a photo',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pick from camera or gallery',
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _SourceTile(
                        icon: Icons.photo_camera_rounded,
                        label: 'Camera',
                        accent: scheme.primary,
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          await _pickImage(ImageSource.camera);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SourceTile(
                        icon: Icons.photo_library_rounded,
                        label: 'Gallery',
                        accent: scheme.tertiary,
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          await _pickImage(ImageSource.gallery);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    if (_userImage == null) {
      _toast('Please add a photo', isError: true);
      return;
    }
    if (_formKey.currentState?.validate() != true) return;

    setState(() => _saving = true);
    try {
      final box = Hive.box<FriendModel>('friends');
      if (_isEdit) {
        final friend = box.get(widget.editKey);
        if (friend != null) {
          friend.friendImage = _userImage;
          friend.friendName = _nameCtrl.text.trim();
          friend.friendNumber = _phoneCtrl.text.trim();
          friend.desc = _descCtrl.text.trim();
          await friend.save();
        }
      } else {
        await box.add(
          FriendModel(
            _userImage!,
            _nameCtrl.text.trim(),
            _phoneCtrl.text.trim(),
            _descCtrl.text.trim(),
          ),
        );
      }
      if (!mounted) return;
      _toast(_isEdit ? 'Changes saved!' : 'Friend saved!',
          isError: false);
      Get.back();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toast(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Get.back(),
        ),
        title: Text(_isEdit ? 'Edit friend' : 'Add a friend'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: _PhotoPicker(
                    image: _userImage,
                    onTap: _openImageSheet,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    _userImage == null
                        ? 'Tap to add a photo'
                        : 'Tap to change',
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _Label('Name', icon: Icons.person_outline_rounded),
                const SizedBox(height: 8),
                CustomFormField(
                  controller: _nameCtrl,
                  hint: 'Friend\'s name',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _Label('Phone number', icon: Icons.phone_outlined),
                const SizedBox(height: 8),
                CustomFormField(
                  controller: _phoneCtrl,
                  hint: 'e.g. +92 300 1234567',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a number';
                    }
                    if (val.trim().length < 7) {
                      return 'Number looks too short';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _Label('Notes',
                    icon: Icons.notes_rounded, optional: true),
                const SizedBox(height: 8),
                CustomFormField(
                  controller: _descCtrl,
                  hint: 'How do you know them? Add a small note…',
                  prefixIcon: Icons.notes_rounded,
                  maxLines: 4,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.4, color: Colors.white),
                          )
                        : const Icon(Icons.check_rounded, size: 20),
                    label: Text(
                      _saving
                          ? 'Saving…'
                          : (_isEdit ? 'Save changes' : 'Save friend'),
                      style: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  final Uint8List? image;
  final VoidCallback onTap;

  const _PhotoPicker({required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  scheme.primary.withValues(alpha: 0.7),
                  scheme.tertiary.withValues(alpha: 0.7),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            padding: const EdgeInsets.all(3.5),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.surface,
              ),
              padding: const EdgeInsets.all(3),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: scheme.surfaceContainerHighest
                    .withValues(alpha: 0.6),
                backgroundImage:
                    image != null ? MemoryImage(image!) : null,
                child: image == null
                    ? Icon(
                        Icons.person_rounded,
                        size: 56,
                        color: scheme.primary.withValues(alpha: 0.6),
                      )
                    : null,
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.camera_alt_rounded,
                  size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool optional;
  const _Label(this.text, {required this.icon, this.optional = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: scheme.primary),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        if (optional) ...[
          const SizedBox(width: 6),
          Text(
            '(optional)',
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ],
    );
  }
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
