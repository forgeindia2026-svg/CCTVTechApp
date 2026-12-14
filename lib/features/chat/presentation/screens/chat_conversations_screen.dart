import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';
import '../../data/services/call_signaling_service.dart';
import '../widgets/incoming_call_dialog.dart';
import '../widgets/create_group_dialog.dart';

class ChatConversationsScreen extends StatefulWidget {
  const ChatConversationsScreen({super.key});

  @override
  State<ChatConversationsScreen> createState() => _ChatConversationsScreenState();
}

class _ChatConversationsScreenState extends State<ChatConversationsScreen> {
  final _storage = const FlutterSecureStorage();
  final _searchCtrl = TextEditingController();
  
  String _myId = '';
  String _myName = '';
  String _myRole = '';

  List<Map<String, dynamic>> _contacts = [];
  List<Map<String, dynamic>> _groups = [];
  Map<String, int> _unreadCounts = {};
  bool _isLoading = true;
  String _search = '';
  Timer? _pollTimer;
  StreamSubscription? _subIncomingCall;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _pollTimer?.cancel();
    _subIncomingCall?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    _myId = await _storage.read(key: AppConstants.userIdKey) ??
        await _storage.read(key: 'user_id') ?? '';
    _myName = await _storage.read(key: AppConstants.userNameKey) ??
        await _storage.read(key: 'user_name') ?? 'Technician';
    _myRole = await _storage.read(key: 'user_role') ?? 'TECHNICIAN';
    await _loadAll();
    _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) => _loadUnreadCounts());

    CallSignalingService().init(
      userId: _myId,
      userName: _myName,
      userRole: _myRole,
    );
    _subIncomingCall = CallSignalingService().incomingCallStream.listen((callData) {
      if (mounted) {
        IncomingCallDialog.show(
          context,
          callData: callData,
          myId: _myId,
          myName: _myName,
          myRole: _myRole,
        );
      }
    });
  }

  String get _baseUrl {
    final url = AppConfig.apiBaseUrl;
    return url.endsWith('/api') ? url.substring(0, url.length - 4) : url;
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadContacts(), _loadGroups(), _loadUnreadCounts()]);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadContacts() async {
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/api/messages?roles=TECHNICIAN,ADMIN,HR'),
      ).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          final List raw = data['data'] ?? [];
          final filtered = raw
              .where((u) {
                final uId = (u['_id'] ?? u['id'] ?? '').toString();
                final uName = (u['name'] ?? '').toString().trim().toLowerCase();
                final myNameNorm = _myName.trim().toLowerCase();
                if (_myId.isNotEmpty && uId == _myId) return false;
                if (myNameNorm.isNotEmpty && uName == myNameNorm) return false;
                return true;
              })
              .map<Map<String, dynamic>>((u) => {
                    '_id': (u['_id'] ?? u['id'] ?? '').toString(),
                    'name': u['name'] ?? '',
                    'email': u['email'] ?? '',
                    'role': (u['role'] ?? 'TECHNICIAN').toString().toUpperCase(),
                    'avatar': u['avatar'] ?? '',
                    'isGroup': false,
                  })
              .toList();
          if (mounted) setState(() => _contacts = filtered);
        }
      }
    } catch (_) {}
  }

  Future<void> _loadGroups() async {
    if (_myId.isEmpty) return;
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/api/groups/$_myId'),
      ).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          final List raw = data['data'] ?? [];
          final groups = raw
              .map<Map<String, dynamic>>((g) => {
                    '_id': g['_id'] ?? '',
                    'name': g['name'] ?? '',
                    'role': 'GROUP',
                    'avatar': g['avatar'] ?? '',
                    'members': g['members'] ?? [],
                    'isGroup': true,
                  })
              .toList();
          if (mounted) setState(() => _groups = groups);
        }
      }
    } catch (_) {}
  }

  Future<void> _loadUnreadCounts() async {
    if (_myId.isEmpty) return;
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/api/messages/unread-counts/$_myId'),
      ).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && mounted) {
          setState(() {
            _unreadCounts = Map<String, int>.from(data['data'] ?? {});
          });
        }
      }
    } catch (_) {}
  }

  void _showCreateGroupModal() {
    CreateGroupDialog.show(
      context,
      contacts: _contacts,
      myId: _myId,
      myName: _myName,
      myRole: _myRole,
      onGroupCreated: (newGroup) {
        setState(() {
          _groups.insert(0, newGroup);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Group "${newGroup['name']}" created successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _openChat(newGroup);
      },
    );
  }

  String _makeRoomId(String a, String b) {
    final sorted = [a, b]..sort();
    return sorted.join('_');
  }

  Color _getRoleColor(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN': return const Color(0xFF3B82F6);
      case 'HR': return const Color(0xFFA855F7);
      case 'GROUP': return const Color(0xFFF59E0B);
      default: return const Color(0xFF10B981);
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  List<Map<String, dynamic>> get _allContacts => [..._groups, ..._contacts];

  List<Map<String, dynamic>> get _filtered {
    if (_search.isEmpty) return _allContacts;
    return _allContacts
        .where((c) => (c['name'] as String).toLowerCase().contains(_search.toLowerCase()))
        .toList();
  }

  int _getUnread(Map<String, dynamic> contact) {
    final roomId = contact['isGroup'] == true
        ? contact['_id'] as String
        : _makeRoomId(_myId, contact['_id'] as String);
    return _unreadCounts[roomId] ?? 0;
  }

  int get _totalUnread => _unreadCounts.values.fold(0, (a, b) => a + b);

  void _openChat(Map<String, dynamic> contact) {
    context.push('${AppRoutes.chat}/room', extra: {
      'contact': contact,
      'myId': _myId,
      'myName': _myName,
      'myRole': _myRole,
    });
  }

  void _onBottomNavTapped(int index) {
    switch (index) {
      case 0: context.go(AppRoutes.home); break;
      case 1: context.go(AppRoutes.jobs); break;
      case 2: break;
      case 3: context.go(AppRoutes.reports); break;
      case 4: context.go(AppRoutes.profile); break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? SkColors.background : const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E2638) : Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.chat_bubble_rounded, color: SkColors.primary, size: 22),
            const SizedBox(width: 8),
            Text('Messages',
                style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            if (_totalUnread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: SkColors.primary, borderRadius: BorderRadius.circular(10)),
                child: Text('$_totalUnread',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ]
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.group_add_rounded, color: isDark ? Colors.white : const Color(0xFF0F172A)),
            tooltip: 'New Group',
            onPressed: _showCreateGroupModal,
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: isDark ? Colors.white70 : const Color(0xFF64748B)),
            tooltip: 'Refresh',
            onPressed: () { setState(() => _isLoading = true); _loadAll(); },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: isDark ? const Color(0xFF1E2638) : Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _search = v),
              style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: 'Search people or groups...',
                hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.4) : const Color(0xFF94A3B8)),
                prefixIcon: Icon(Icons.search, color: isDark ? Colors.white.withValues(alpha: 0.5) : const Color(0xFF64748B)),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close, color: isDark ? Colors.white.withValues(alpha: 0.5) : const Color(0xFF64748B)),
                        onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: SkColors.primary))
                : _filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline_rounded,
                                size: 72,
                                color: isDark ? Colors.white.withValues(alpha: 0.2) : const Color(0xFFCBD5E1)),
                            const SizedBox(height: 16),
                            Text(_search.isEmpty ? 'No contacts found' : 'No results',
                                style: TextStyle(
                                    color: isDark ? Colors.white.withValues(alpha: 0.4) : const Color(0xFF64748B),
                                    fontSize: 16)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: SkColors.primary,
                        onRefresh: _loadAll,
                        child: ListView.separated(
                          itemCount: _filtered.length,
                          separatorBuilder: (_, __) =>
                              Divider(color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFE2E8F0), height: 1, indent: 72),
                          itemBuilder: (_, i) => _buildTile(_filtered[i], isDark),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateGroupModal,
        backgroundColor: SkColors.primary,
        elevation: 4,
        icon: const Icon(Icons.group_add_rounded, color: Colors.white),
        label: const Text(
          'New Group',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.3),
        ),
      ),
      bottomNavigationBar: TechnicianBottomNavigation(
        currentIndex: 2,
        onTap: _onBottomNavTapped,
      ),
    );
  }

  Widget _buildTile(Map<String, dynamic> contact, bool isDark) {
    final name = contact['name'] as String;
    final role = contact['role'] as String;
    final isGroup = contact['isGroup'] == true;
    final avatarUrl = contact['avatar'] as String?;
    final unread = _getUnread(contact);
    final color = _getRoleColor(role);
    final hasValidAvatar = avatarUrl != null && avatarUrl.isNotEmpty && avatarUrl.startsWith('http');

    return InkWell(
      onTap: () => _openChat(contact),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withValues(alpha: 0.6)],
                      ),
                    ),
                    child: hasValidAvatar
                        ? Image.network(
                            avatarUrl,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                isGroup ? '👥' : _getInitials(name),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isGroup ? 22 : 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              isGroup ? '👥' : _getInitials(name),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isGroup ? 22 : 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                  ),
                ),
                if (!isGroup)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        border: Border.all(color: isDark ? SkColors.background : Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          fontSize: 15,
                          fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: color.withValues(alpha: 0.3), width: 0.8),
                    ),
                    child: Text(
                      isGroup ? 'Group' : role,
                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (unread > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: SkColors.primary, borderRadius: BorderRadius.circular(12)),
                    child: Text(unread > 99 ? '99+' : '$unread',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                const SizedBox(height: 4),
                Icon(Icons.chevron_right_rounded,
                    color: isDark ? Colors.white.withValues(alpha: 0.3) : const Color(0xFF94A3B8),
                    size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
