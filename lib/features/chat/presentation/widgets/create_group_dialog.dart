import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/theme/sk_colors.dart';

class CreateGroupDialog extends StatefulWidget {
  final List<Map<String, dynamic>> contacts;
  final String myId;
  final String myName;
  final String myRole;
  final Function(Map<String, dynamic> newGroup) onGroupCreated;

  const CreateGroupDialog({
    super.key,
    required this.contacts,
    required this.myId,
    required this.myName,
    required this.myRole,
    required this.onGroupCreated,
  });

  static Future<void> show(
    BuildContext context, {
    required List<Map<String, dynamic>> contacts,
    required String myId,
    required String myName,
    required String myRole,
    required Function(Map<String, dynamic> newGroup) onGroupCreated,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateGroupDialog(
        contacts: contacts,
        myId: myId,
        myName: myName,
        myRole: myRole,
        onGroupCreated: onGroupCreated,
      ),
    );
  }

  @override
  State<CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<CreateGroupDialog> {
  final _nameCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final Set<String> _selectedIds = {};
  bool _isSubmitting = false;
  String _search = '';
  String? _groupAvatarUrl;
  bool _isUploadingPhoto = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String get _baseUrl {
    final url = AppConfig.apiBaseUrl;
    return url.endsWith('/api') ? url.substring(0, url.length - 4) : url;
  }

  Future<void> _pickGroupPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70, maxWidth: 512, maxHeight: 512);
      if (picked == null) return;

      setState(() => _isUploadingPhoto = true);
      final bytes = await picked.readAsBytes();
      final uri = Uri.parse('$_baseUrl/api/upload');
      final req = http.MultipartRequest('POST', uri);
      req.files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'group_avatar.jpg'));
      final streamed = await req.send().timeout(const Duration(seconds: 15));
      final res = await http.Response.fromStream(streamed);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final url = data['url'] ?? data['fileUrl'] ?? data['path'];
        if (url != null && mounted) {
          setState(() {
            _groupAvatarUrl = url;
            _isUploadingPhoto = false;
          });
        }
      } else {
        if (mounted) setState(() => _isUploadingPhoto = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  List<Map<String, dynamic>> get _filteredContacts {
    if (_search.trim().isEmpty) return widget.contacts;
    final q = _search.trim().toLowerCase();
    return widget.contacts.where((c) {
      final name = (c['name'] ?? '').toString().toLowerCase();
      final role = (c['role'] ?? '').toString().toLowerCase();
      return name.contains(q) || role.contains(q);
    }).toList();
  }

  Future<void> _handleCreateGroup() async {
    final groupName = _nameCtrl.text.trim();
    if (groupName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a group name'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one member'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/api/groups'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': groupName,
          'adminId': widget.myId,
          'members': _selectedIds.toList(),
          'avatar': _groupAvatarUrl ?? '',
        }),
      ).timeout(const Duration(seconds: 12));

      if (res.statusCode == 201 || res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          final group = data['data'] ?? {};
          final formatted = <String, dynamic>{
            '_id': (group['_id'] ?? '').toString(),
            'name': group['name'] ?? groupName,
            'role': 'GROUP',
            'avatar': group['avatar'] ?? '',
            'members': group['members'] ?? _selectedIds.toList(),
            'isGroup': true,
          };
          if (mounted) {
            Navigator.of(context).pop();
            widget.onGroupCreated(formatted);
          }
          return;
        }
      }

      final errorMsg = jsonDecode(res.body)['message'] ?? 'Failed to create group';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating group: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Color _getRoleColor(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN': return const Color(0xFF3B82F6);
      case 'HR': return const Color(0xFFA855F7);
      default: return const Color(0xFF10B981);
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;

    return Container(
      height: mediaQuery.size.height * 0.85,
      decoration: const BoxDecoration(
        color: SkColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: SkColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.group_add_rounded, color: SkColors.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Create New Group',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Group Icon / DP Picker (WhatsApp style)
                Center(
                  child: Stack(
                    children: [
                      GestureDetector(
                        onTap: _isUploadingPhoto ? null : _pickGroupPhoto,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: SkColors.primary, width: 2),
                          ),
                          child: _isUploadingPhoto
                              ? const Center(child: CircularProgressIndicator(color: SkColors.primary, strokeWidth: 2.5))
                              : _groupAvatarUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(40),
                                      child: Image.network(
                                        _groupAvatarUrl!,
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.group_rounded, color: Colors.white, size: 40),
                                      ),
                                    )
                                  : const Icon(Icons.camera_alt_rounded, color: Colors.white70, size: 36),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: SkColors.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    _groupAvatarUrl != null ? 'Change Group DP' : 'Set Group Icon / DP',
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 16),

                // Group Name Input
                const Text(
                  'Group Name',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'e.g. Service Team A, CCTV Installers...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.35)),
                    prefixIcon: const Icon(Icons.group_rounded, color: SkColors.primary),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: SkColors.primary, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 20),

                // Selected Members Chips (WhatsApp style)
                if (_selectedIds.isNotEmpty) ...[
                  Row(
                    children: [
                      const Text(
                        'Selected Members',
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: SkColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_selectedIds.length}',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedIds.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final id = _selectedIds.elementAt(i);
                        final contact = widget.contacts.firstWhere(
                          (c) => c['_id'] == id,
                          orElse: () => {'name': 'User', 'role': 'TECH'},
                        );
                        final name = contact['name'] as String? ?? 'User';
                        final role = contact['role'] as String? ?? 'TECH';
                        final color = _getRoleColor(role);

                        return Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: color,
                                  child: Text(
                                    _getInitials(name),
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Positioned(
                                  top: -4,
                                  right: -4,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selectedIds.remove(id)),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.redAccent,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close, color: Colors.white, size: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 50,
                              child: Text(
                                name.split(' ').first,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, fontSize: 10),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Search Contacts
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search contacts...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.35)),
                    prefixIcon: Icon(Icons.search, color: Colors.white.withValues(alpha: 0.4), size: 20),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.04),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),

                // Contact list header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Contacts (${_filteredContacts.length})',
                      style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    if (_selectedIds.length < widget.contacts.length)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedIds.addAll(widget.contacts.map((c) => c['_id'].toString()));
                          });
                        },
                        child: const Text('Select All', style: TextStyle(color: SkColors.primary, fontSize: 12)),
                      )
                    else
                      TextButton(
                        onPressed: () => setState(() => _selectedIds.clear()),
                        child: const Text('Clear All', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 6),

                // Contact Checkbox List
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredContacts.length,
                    separatorBuilder: (_, __) => Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
                    itemBuilder: (_, i) {
                      final c = _filteredContacts[i];
                      final id = c['_id'].toString();
                      final isSelected = _selectedIds.contains(id);
                      final name = c['name'] as String? ?? 'User';
                      final role = c['role'] as String? ?? 'TECHNICIAN';
                      final color = _getRoleColor(role);

                      return CheckboxListTile(
                        value: isSelected,
                        activeColor: SkColors.primary,
                        checkColor: Colors.white,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedIds.add(id);
                            } else {
                              _selectedIds.remove(id);
                            }
                          });
                        },
                        secondary: CircleAvatar(
                          radius: 18,
                          backgroundColor: color,
                          child: Text(
                            _getInitials(name),
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          name,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          role,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // Bottom Create Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _handleCreateGroup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SkColors.primary,
                  disabledBackgroundColor: SkColors.primary.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Icon(Icons.check_circle_rounded, color: Colors.white),
                label: Text(
                  _isSubmitting
                      ? 'Creating Group...'
                      : 'Create Group (${_selectedIds.length} members)',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
