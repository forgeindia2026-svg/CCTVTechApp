import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../data/services/call_signaling_service.dart';
import '../widgets/incoming_call_dialog.dart';
import 'call_screen.dart';

class ChatRoomScreen extends StatefulWidget {
  final Map<String, dynamic> contact;
  final String myId;
  final String myName;
  final String myRole;
  const ChatRoomScreen({super.key,required this.contact,required this.myId,required this.myName,required this.myRole});
  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _audioPlayer = AudioPlayer();
  final _recorder = AudioRecorder();
  final _imagePicker = ImagePicker();
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  bool _isRecording = false;
  String? _playingAudioId;
  Timer? _pollTimer;
  StreamSubscription? _subIncomingCall;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) => _loadMessages(silent: true));

    CallSignalingService().init(
      userId: widget.myId,
      userName: widget.myName,
      userRole: widget.myRole,
    );
    _subIncomingCall = CallSignalingService().incomingCallStream.listen((callData) {
      if (mounted) {
        IncomingCallDialog.show(
          context,
          callData: callData,
          myId: widget.myId,
          myName: widget.myName,
          myRole: widget.myRole,
        );
      }
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    _audioPlayer.dispose();
    _recorder.dispose();
    _pollTimer?.cancel();
    _subIncomingCall?.cancel();
    super.dispose();
  }

  String get _baseUrl {
    final url = AppConfig.apiBaseUrl;
    return url.endsWith('/api') ? url.substring(0, url.length - 4) : url;
  }

  bool get _isGroup => widget.contact['isGroup'] == true;

  String get _roomId {
    if (_isGroup) return widget.contact['_id'] as String;
    final ids = [widget.myId, widget.contact['_id'] as String]..sort();
    return ids.join('_');
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent && mounted) setState(() => _isLoading = true);
    try {
      final res = await http.get(Uri.parse('$_baseUrl/api/messages/$_roomId?myId=${widget.myId}')).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && mounted) {
          final List raw = data['data'] ?? [];
          setState(() { _messages = raw.map<Map<String, dynamic>>((m) => Map<String, dynamic>.from(m)).toList(); _isLoading = false; });
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        }
      }
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  Future<void> _sendText() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty || _isSending) return;
    _textCtrl.clear();
    setState(() {});
    await _sendMessage(text: text);
  }

  Future<void> _sendMessage({String? text, String? attachmentUrl, String? attachmentType}) async {
    setState(() => _isSending = true);
    final body = {
      'senderId': widget.myId, 'senderName': widget.myName, 'senderRole': widget.myRole,
      'recipientId': widget.contact['_id'], 'recipientName': widget.contact['name'],
      'isGroupMessage': _isGroup,
      if (text != null) 'text': text,
      if (attachmentUrl != null) 'attachmentUrl': attachmentUrl,
      if (attachmentType != null) 'attachmentType': attachmentType,
    };
    final optimistic = {...body, '_id': 'opt_${DateTime.now().millisecondsSinceEpoch}', 'roomId': _roomId, 'readBy': [widget.myId], 'createdAt': DateTime.now().toIso8601String()};
    setState(() => _messages = [..._messages, optimistic]);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    try {
      final res = await http.post(Uri.parse('$_baseUrl/api/messages'), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body)).timeout(const Duration(seconds: 15));
      if (res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && mounted) setState(() { _messages = _messages.map((m) => m['_id'] == optimistic['_id'] ? Map<String, dynamic>.from(data['data']) : m).toList(); });
      }
    } catch (_) {} finally { if (mounted) setState(() => _isSending = false); }
  }

  Future<String?> _uploadFile(List<int> bytes, String fileName, String mimeType) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/api/upload'));
      request.fields['folder'] = 'chat';
      request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: fileName, contentType: MediaType.parse(mimeType)));
      final streamedRes = await request.send().timeout(const Duration(seconds: 30));
      final res = await http.Response.fromStream(streamedRes);
      if (res.statusCode == 200) { final data = jsonDecode(res.body); if (data['success'] == true) return data['url'] as String?; }
    } catch (_) {}
    return null;
  }

  Future<void> _pickImage() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (picked == null) return;
      setState(() => _isSending = true);
      final bytes = await picked.readAsBytes();
      final url = await _uploadFile(bytes, picked.name, 'image/jpeg');
      if (url != null) await _sendMessage(attachmentUrl: url, attachmentType: 'image');
      if (mounted) setState(() => _isSending = false);
    } catch (_) { if (mounted) setState(() => _isSending = false); }
  }

  Future<void> _pickDocument() async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx']);
      if (files.isEmpty) return;
      setState(() => _isSending = true);
      final file = files.first;
      final bytes = await file.readAsBytes();
      final url = await _uploadFile(bytes, file.name, 'application/pdf');
      if (url != null) await _sendMessage(attachmentUrl: url, attachmentType: 'document');
      if (mounted) setState(() => _isSending = false);
    } catch (_) { if (mounted) setState(() => _isSending = false); }
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Microphone permission denied')));
      return;
    }
    try {
      if (kIsWeb) { await _recorder.start(const RecordConfig(), path: 'voice_note.webm'); } 
      else { final dir = await getTemporaryDirectory(); final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a'; await _recorder.start(const RecordConfig(), path: path); }
      setState(() => _isRecording = true);
    } catch (_) {}
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _recorder.stop();
      setState(() => _isRecording = false);
      if (path == null || kIsWeb) return;
      setState(() => _isSending = true);
      final bytes = await File(path).readAsBytes();
      final url = await _uploadFile(bytes, 'voice_note.m4a', 'audio/m4a');
      if (url != null) await _sendMessage(attachmentUrl: url, attachmentType: 'audio');
      if (mounted) setState(() => _isSending = false);
    } catch (_) { if (mounted) setState(() => _isSending = false); }
  }

  void _showAttachMenu() {
    showModalBottomSheet(
      context: context, backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _attachOption(icon: Icons.image_rounded, label: 'Photo', color: const Color(0xFF3B82F6), onTap: () { Navigator.pop(context); _pickImage(); }),
            _attachOption(icon: Icons.description_rounded, label: 'Document', color: const Color(0xFFF59E0B), onTap: () { Navigator.pop(context); _pickDocument(); }),
            _attachOption(icon: Icons.camera_alt_rounded, label: 'Camera', color: const Color(0xFF10B981), onTap: () async {
              Navigator.pop(context);
              final picked = await _imagePicker.pickImage(
                source: ImageSource.camera,
                maxWidth: 1280,
                maxHeight: 1280,
                imageQuality: 80,
              );
              if (picked == null) return;
              setState(() => _isSending = true);
              final bytes = await picked.readAsBytes();
              final url = await _uploadFile(bytes, picked.name, 'image/jpeg');
              if (url != null) await _sendMessage(attachmentUrl: url, attachmentType: 'image');
              if (mounted) setState(() => _isSending = false);
            }),
          ]),
          const SizedBox(height: 8),
        ]),
      )),
    );
  }

  Widget _attachOption({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(onTap: onTap, child: Column(children: [
      Container(width: 64, height: 64, decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: 0.3))), child: Icon(icon, color: color, size: 28)),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]));
  }

  bool _isMe(Map<String, dynamic> msg) => msg['senderId'] == widget.myId;

  Color _roleColor(String? role) {
    switch ((role ?? '').toUpperCase()) {
      case 'ADMIN': return const Color(0xFF3B82F6);
      case 'HR': return const Color(0xFFA855F7);
      default: return const Color(0xFF10B981);
    }
  }

  String _formatTime(dynamic createdAt) {
    try { final dt = DateTime.parse(createdAt.toString()).toLocal(); return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}'; } catch (_) { return ''; }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _startCall({required bool withVideo}) {
    final contactId = widget.contact['_id']?.toString() ?? '';
    if (contactId.isEmpty) return;

    final sorted = [widget.myId, contactId]..sort();
    final id1 = sorted[0].length > 12 ? sorted[0].substring(sorted[0].length - 12) : sorted[0];
    final id2 = sorted[1].length > 12 ? sorted[1].substring(sorted[1].length - 12) : sorted[1];
    final channel = 'call_${id1}_${id2}_${DateTime.now().millisecondsSinceEpoch}';

    CallSignalingService().initiateCall(
      to: contactId,
      channel: channel,
      withVideo: withVideo,
      isGroup: _isGroup,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CallScreen(
          channel: channel,
          contact: widget.contact,
          myId: widget.myId,
          myName: widget.myName,
          myRole: widget.myRole,
          withVideo: withVideo,
          isCaller: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.contact;
    final name = contact['name'] as String;
    final role = contact['role'] as String;
    final isGroup = contact['isGroup'] == true;
    final avatarUrl = contact['avatar'] as String?;
    final color = _roleColor(role);
    final hasValidAvatar = avatarUrl != null && avatarUrl.isNotEmpty && avatarUrl.startsWith('http');
    return Scaffold(
      backgroundColor: SkColors.background,
      appBar: AppBar(
        backgroundColor: SkColors.surface, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
        title: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color, color.withValues(alpha: 0.6)])),
              child: hasValidAvatar
                  ? Image.network(
                      avatarUrl,
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(isGroup ? '👥' : _initials(name), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    )
                  : Center(child: Text(isGroup ? '👥' : _initials(name), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(isGroup ? 'Group Chat' : role, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          ])),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_rounded, color: Colors.white, size: 22),
            tooltip: 'Voice Call',
            onPressed: () => _startCall(withVideo: false),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_rounded, color: Colors.white, size: 24),
            tooltip: 'Video Call',
            onPressed: () => _startCall(withVideo: true),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: _isLoading ? const Center(child: CircularProgressIndicator(color: SkColors.primary))
              : _messages.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                  const SizedBox(height: 12), Text('No messages yet', style: TextStyle(color: Colors.white.withValues(alpha: 0.4))),
                  const SizedBox(height: 8), Text('Say hi! 👋', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13))]))
              : ListView.builder(controller: _scrollCtrl, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), itemCount: _messages.length, itemBuilder: (_, i) => _buildBubble(_messages[i])),
        ),
        _buildInputBar(),
      ]),
    );
  }

  Widget _buildBubble(Map<String, dynamic> msg) {
    final isMe = _isMe(msg);
    final attachmentType = msg['attachmentType'] as String?;
    final attachmentUrl = msg['attachmentUrl'] as String?;
    final text = msg['text'] as String?;
    final senderName = msg['senderName'] as String? ?? '';
    final senderRole = msg['senderRole'] as String? ?? '';
    final time = _formatTime(msg['createdAt']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.end, children: [
        if (!isMe) Container(width: 28, height: 28, margin: const EdgeInsets.only(right: 6, bottom: 2),
          decoration: BoxDecoration(shape: BoxShape.circle, color: _roleColor(senderRole).withValues(alpha: 0.2)),
          child: Center(child: Text(_initials(senderName), style: TextStyle(color: _roleColor(senderRole), fontSize: 11, fontWeight: FontWeight.bold)))),
        Flexible(child: Column(crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
          if (!isMe && _isGroup) Padding(padding: const EdgeInsets.only(left: 4, bottom: 2),
            child: Text(senderName, style: TextStyle(color: _roleColor(senderRole), fontSize: 11, fontWeight: FontWeight.w600))),
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
            padding: attachmentType == 'image' ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isMe ? SkColors.primary.withValues(alpha: 0.85) : const Color(0xFF1E293B),
              borderRadius: BorderRadius.only(topLeft: const Radius.circular(18), topRight: const Radius.circular(18), bottomLeft: Radius.circular(isMe ? 18 : 4), bottomRight: Radius.circular(isMe ? 4 : 18)),
              border: isMe ? null : Border.all(color: Colors.white.withValues(alpha: 0.07), width: 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (attachmentType == 'image' && attachmentUrl != null) _buildImageBubble(attachmentUrl),
              if (attachmentType == 'audio' && attachmentUrl != null) _buildAudioBubble(msg, attachmentUrl),
              if (attachmentType == 'document' && attachmentUrl != null) _buildDocumentBubble(attachmentUrl),
              if (attachmentType == 'video' && attachmentUrl != null) _buildVideoBubble(attachmentUrl),
              if (text != null && text.isNotEmpty) Padding(padding: attachmentType != null ? const EdgeInsets.only(top: 6) : EdgeInsets.zero,
                child: Text(text, style: TextStyle(color: isMe ? Colors.white : Colors.white.withValues(alpha: 0.92), fontSize: 14))),
            ]),
          ),
          Padding(padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
            child: Text(time, style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 10))),
        ])),
      ]),
    );
  }

  Widget _buildImageBubble(String url) {
    return ClipRRect(borderRadius: BorderRadius.circular(16),
      child: GestureDetector(onTap: () => _openUrl(url),
        child: Image.network(url, width: 220, height: 200, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(width: 220, height: 120, color: Colors.grey.shade800, child: const Center(child: Icon(Icons.broken_image_rounded, color: Colors.white54))))));
  }

  Widget _buildAudioBubble(Map<String, dynamic> msg, String url) {
    final msgId = msg['_id'] as String? ?? '';
    final isPlaying = _playingAudioId == msgId;
    return GestureDetector(onTap: () async {
      if (isPlaying) { await _audioPlayer.pause(); setState(() => _playingAudioId = null); }
      else {
        setState(() => _playingAudioId = msgId);
        await _audioPlayer.play(UrlSource(url));
        _audioPlayer.onPlayerComplete.listen((_) { if (mounted) setState(() => _playingAudioId = null); });
      }
    }, child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: isPlaying ? SkColors.primary : Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
        child: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 20)),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: List.generate(20, (i) => Container(width: 2, height: (i % 4 == 0 ? 18.0 : i % 3 == 0 ? 14.0 : 10.0), margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(color: isPlaying ? SkColors.primary : Colors.white.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(2))))),
        const SizedBox(height: 4),
        Text(isPlaying ? 'Playing...' : 'Voice message', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
      ]),
    ]));
  }

  Widget _buildDocumentBubble(String url) {
    final fileName = url.split('/').last.split('?').first;
    return GestureDetector(onTap: () => _openUrl(url),
      child: Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.description_rounded, color: Color(0xFFF59E0B), size: 32), const SizedBox(width: 10),
          Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(fileName.length > 25 ? '${fileName.substring(0, 25)}...' : fileName, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2), Text('Tap to open', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
          ])),
          const SizedBox(width: 8), const Icon(Icons.download_rounded, color: Colors.white54, size: 20),
        ])));
  }

  Widget _buildVideoBubble(String url) {
    return GestureDetector(onTap: () => _openUrl(url),
      child: Container(width: 220, height: 140, decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(16)),
        child: Stack(alignment: Alignment.center, children: [
          const Icon(Icons.movie_rounded, size: 64, color: Colors.white38),
          Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: SkColors.primary.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(24)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20), SizedBox(width: 4), Text('Play Video', style: TextStyle(color: Colors.white, fontSize: 13))])),
        ])));
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(color: SkColors.surface, border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08), width: 1))),
      padding: const EdgeInsets.only(left: 12, right: 12, top: 8, bottom: 8),
      child: SafeArea(child: Row(children: [
        IconButton(icon: Icon(Icons.attach_file_rounded, color: Colors.white.withValues(alpha: 0.6)), onPressed: _showAttachMenu, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36)),
        const SizedBox(width: 4),
        Expanded(child: Container(
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
          child: TextField(
            controller: _textCtrl, onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            maxLines: 4, minLines: 1, textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: _isRecording ? '🎙️ Recording...' : 'Type a message...',
              hintStyle: TextStyle(color: _isRecording ? const Color(0xFFEF4444) : Colors.white.withValues(alpha: 0.35)),
              border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        )),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () { if (_textCtrl.text.trim().isNotEmpty) _sendText(); },
          onLongPressStart: (_) => _startRecording(),
          onLongPressEnd: (_) => _stopRecording(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44, height: 44,
            decoration: BoxDecoration(color: _isRecording ? const Color(0xFFEF4444) : _isSending ? SkColors.primary.withValues(alpha: 0.6) : SkColors.primary, shape: BoxShape.circle),
            child: _isSending ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
              : Icon(_isRecording ? Icons.stop_rounded : _textCtrl.text.trim().isNotEmpty ? Icons.send_rounded : Icons.mic_rounded, color: Colors.white, size: 22)),
        ),
      ])),
    );
  }
}
