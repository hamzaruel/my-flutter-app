import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/friend_model.dart';
import 'add_friends_screen.dart';

class FriendDetails extends StatelessWidget {
  const FriendDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map;
    final dynamic friendKey = args['key'];
    final box = Hive.box<FriendModel>('friends');

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: ValueListenableBuilder(
        valueListenable: box.listenable(keys: [friendKey]),
        builder: (context, _, __) {
          final friend = box.get(friendKey);
          if (friend == null) {
            return Center(
              child: TextButton.icon(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Friend not found'),
              ),
            );
          }
          return _FriendDetailsView(friend: friend, friendKey: friendKey);
        },
      ),
    );
  }
}

class _FriendDetailsView extends StatelessWidget {
  final FriendModel friend;
  final dynamic friendKey;
  const _FriendDetailsView(
      {required this.friend, required this.friendKey});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = friend.friendName ?? '';
    final phone = friend.friendNumber ?? '';
    final desc = friend.desc ?? '';
    final memories = friend.memories ?? const <Uint8List>[];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 360,
          pinned: true,
          stretch: true,
          backgroundColor: scheme.surface,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: _CircleIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => Get.back(),
          ),
          actions: [
            _CircleIconButton(
              icon: Icons.edit_rounded,
              onTap: () => Get.to(() => AddFriendsScreen(editKey: friendKey)),
            ),
            _CircleIconButton(
              icon: Icons.delete_outline_rounded,
              onTap: () => _confirmDelete(context, friend, name),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [
              StretchMode.zoomBackground,
              StretchMode.fadeTitle,
            ],
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (friend.friendImage != null)
                  Image.memory(friend.friendImage!, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.35),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name.isEmpty ? 'Unnamed' : name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone_rounded,
                              size: 14, color: Colors.white70),
                          const SizedBox(width: 6),
                          Text(
                            phone,
                            style: const TextStyle(
                                fontSize: 14, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Transform.translate(
            offset: const Offset(0, -24),
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ActionRow(
                    onCall: () =>
                        _toast(context, 'Calling works on mobile'),
                    onMessage: () =>
                        _toast(context, 'Messaging works on mobile'),
                    onCopy: () async {
                      await Clipboard.setData(
                          ClipboardData(text: phone));
                      if (!context.mounted) return;
                      _toast(context, 'Number copied');
                    },
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(label: 'Contact'),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.phone_rounded,
                    label: 'Phone number',
                    value: phone,
                    accent: scheme.primary,
                    onAction: () async {
                      await Clipboard.setData(
                          ClipboardData(text: phone));
                      if (!context.mounted) return;
                      _toast(context, 'Number copied');
                    },
                    actionIcon: Icons.copy_rounded,
                  ),
                  if (desc.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _SectionLabel(label: 'Notes'),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest
                            .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: scheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        desc,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.55,
                          color: scheme.onSurface.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _MemoriesSection(friend: friend, memories: memories),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  static Future<void> _confirmDelete(
      BuildContext context, FriendModel friend, String name) async {
    final scheme = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove friend?'),
        content: Text(
            '${name.isEmpty ? "This friend" : name} will be removed from your circle.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: scheme.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await friend.delete();
      if (context.mounted) Get.back();
    }
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: scheme.onSurface.withValues(alpha: 0.55),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final VoidCallback onCopy;

  const _ActionRow({
    required this.onCall,
    required this.onMessage,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.call_rounded,
            label: 'Call',
            accent: scheme.primary,
            onTap: onCall,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Message',
            accent: const Color(0xFF9BD0C2),
            onTap: onMessage,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            icon: Icons.copy_rounded,
            label: 'Copy',
            accent: const Color(0xFFFFB59B),
            onTap: onCopy,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: accent, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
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

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    this.onAction,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: scheme.outline.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '—' : value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onAction != null && actionIcon != null)
            IconButton(
              onPressed: onAction,
              icon: Icon(actionIcon, color: accent, size: 20),
            ),
        ],
      ),
    );
  }
}

class _MemoriesSection extends StatelessWidget {
  final FriendModel friend;
  final List<Uint8List> memories;

  const _MemoriesSection({required this.friend, required this.memories});

  Future<void> _addMemory(BuildContext context, ImageSource source) async {
    final XFile? picked =
        await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final list = List<Uint8List>.from(friend.memories ?? []);
    list.add(bytes);
    friend.memories = list;
    await friend.save();
  }

  Future<void> _openSourceSheet(BuildContext context) async {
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
                const Text('Add a memory',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'Save a moment with ${friend.friendName ?? 'this friend'}',
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _MemorySourceTile(
                        icon: Icons.photo_camera_rounded,
                        label: 'Camera',
                        accent: scheme.primary,
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          await _addMemory(context, ImageSource.camera);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MemorySourceTile(
                        icon: Icons.photo_library_rounded,
                        label: 'Gallery',
                        accent: scheme.tertiary,
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          await _addMemory(context, ImageSource.gallery);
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _SectionLabel(label: 'Memories  •  ${memories.length}'),
            TextButton.icon(
              onPressed: () => _openSourceSheet(context),
              icon: const Icon(Icons.add_a_photo_outlined, size: 18),
              label: const Text('Add'),
              style: TextButton.styleFrom(
                foregroundColor: scheme.primary,
                textStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (memories.isEmpty)
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest
                  .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: scheme.outline.withValues(alpha: 0.18),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 38,
                  color: scheme.primary.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 10),
                Text(
                  'No memories yet',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap "Add" to save a moment together',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: scheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: memories.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              return _MemoryTile(
                bytes: memories[index],
                onTap: () => _openViewer(context, index),
              );
            },
          ),
      ],
    );
  }

  void _openViewer(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _MemoryViewer(
          friend: friend,
          initialIndex: index,
        ),
        fullscreenDialog: true,
      ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  final Uint8List bytes;
  final VoidCallback onTap;

  const _MemoryTile({required this.bytes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.memory(
          bytes,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _MemorySourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _MemorySourceTile({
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

class _MemoryViewer extends StatefulWidget {
  final FriendModel friend;
  final int initialIndex;

  const _MemoryViewer({required this.friend, required this.initialIndex});

  @override
  State<_MemoryViewer> createState() => _MemoryViewerState();
}

class _MemoryViewerState extends State<_MemoryViewer> {
  late PageController _controller;
  late int _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _deleteCurrent() async {
    final list = List<Uint8List>.from(widget.friend.memories ?? []);
    if (_current < 0 || _current >= list.length) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete this memory?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    list.removeAt(_current);
    widget.friend.memories = list;
    await widget.friend.save();
    if (!mounted) return;
    if (list.isEmpty) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        if (_current >= list.length) _current = list.length - 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final memories = widget.friend.memories ?? const <Uint8List>[];
    if (memories.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: SizedBox.shrink(),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${_current + 1} / ${memories.length}',
          style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Delete',
            onPressed: _deleteCurrent,
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.white),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: memories.length,
        onPageChanged: (i) => setState(() => _current = i),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.memory(memories[index]),
            ),
          );
        },
      ),
    );
  }
}
