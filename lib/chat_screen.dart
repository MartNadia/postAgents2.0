import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'supabase_service.dart';

class ChatScreen extends StatefulWidget {
  final String orderId;
  final String orderName;
  final String otherPersonName;
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const ChatScreen({
    super.key,
    required this.orderId,
    required this.orderName,
    required this.otherPersonName,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    required this.patronymic,
    required this.country,
    required this.city,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  final ScrollController _scrollController = ScrollController();
  String? _receiverId;
  late final SupabaseService _supabaseService;
  RealtimeChannel? _channel;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _supabaseService = SupabaseService();
    _loadReceiverId();
    _loadMessages();
    _setupRealtimeSubscription();
  }

  Future<void> _loadReceiverId() async {
    final order = await _supabaseService.getOrderById(widget.orderId);
    if (order != null && mounted) {
      setState(() {
        if (order['user_id'].toString() == widget.userId.toString()) {
          _receiverId = order['selected_traveler_id']?.toString();
        } else {
          _receiverId = order['user_id']?.toString();
        }
      });
      _markMessagesAsRead();
    }
  }

  void _setupRealtimeSubscription() {
    _channel = Supabase.instance.client
        .channel('messages_order_${widget.orderId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final newRecord = payload.newRecord as Map<String, dynamic>?;
            if (newRecord != null && 
                newRecord['order_id'].toString() == widget.orderId) {
              if (mounted) {
                setState(() {
                  _messages.add(newRecord);
                });
                _scrollToBottom();
                
                if (newRecord['sender_id'].toString() != widget.userId.toString()) {
                  _markMessageAsRead(newRecord['id']);
                }
              }
            }
          },
        )
        .subscribe();
  }

  Future<void> _markMessagesAsRead() async {
    if (_receiverId == null) return;
    
    for (var message in _messages) {
      if (message['sender_id'].toString() == _receiverId && 
          message['is_read'] == false) {
        await _supabaseService.markMessageAsRead(message['id']);
      }
    }
  }

  Future<void> _markMessageAsRead(String messageId) async {
    await _supabaseService.markMessageAsRead(messageId);
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    
    final messages = await _supabaseService.getMessages(widget.orderId);
    
    if (mounted) {
      setState(() {
        _messages = messages;
        _isLoading = false;
      });
      _scrollToBottom();
      
      if (_receiverId != null) {
        _markMessagesAsRead();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage({String? imageUrl}) async {
    if (_messageController.text.trim().isEmpty && imageUrl == null) return;
    if (_receiverId == null) return;

    setState(() => _isSending = true);

    final success = await _supabaseService.sendMessage(
      orderId: widget.orderId,
      senderId: widget.userId.toString(),
      receiverId: _receiverId!,
      message: imageUrl == null ? _messageController.text.trim() : null,
      fileUrl: imageUrl,
      fileType: imageUrl != null ? 'image' : null,
    );

    if (success) {
      _messageController.clear();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка отправки'), backgroundColor: Colors.red),
      );
    }

    setState(() => _isSending = false);
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() => _isSending = true);
      
      final fileName = 'chat_${widget.orderId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      try {
        String bucketName = 'chats';
        
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          await Supabase.instance.client.storage
              .from(bucketName)
              .uploadBinary(fileName, bytes);
        } else {
          final file = File(image.path);
          await Supabase.instance.client.storage
              .from(bucketName)
              .upload(fileName, file);
        }
        
        final publicUrl = Supabase.instance.client.storage
            .from(bucketName)
            .getPublicUrl(fileName);
        
        await _sendMessage(imageUrl: publicUrl);
      } catch (e) {
        print('Ошибка загрузки фото: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ошибка загрузки фото'), backgroundColor: Colors.red),
          );
        }
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.otherPersonName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.orderName,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isMe = message['sender_id'].toString() == widget.userId.toString();
                      return _buildMessageBubble(message, isMe);
                    },
                  ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message, bool isMe) {
    final isImage = message['file_type'] == 'image' && message['file_url'] != null;
    final hasText = message['message'] != null && message['message'].isNotEmpty;
    final isRead = message['is_read'] ?? false;
    
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue[700] : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isImage)
              GestureDetector(
                onTap: () => _showFullScreenImage(message['file_url']),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    message['file_url'],
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 150,
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 150,
                      color: Colors.grey[200],
                      child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                    ),
                  ),
                ),
              ),
            if (hasText) ...[
              if (isImage) const SizedBox(height: 8),
              Text(
                message['message'],
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black87,
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message['created_at']),
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white70 : Colors.grey,
                  ),
                ),
                if (isMe && isRead) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.check_circle,
                    size: 12,
                    color: Colors.green[300],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _isSending ? null : _pickImage,
            icon: Icon(Icons.image_outlined, color: Colors.blue[700]),
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Сообщение...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _isSending ? null : () => _sendMessage(),
            icon: Icon(Icons.send, color: Colors.blue[700]),
          ),
        ],
      ),
    );
  }

  void _showFullScreenImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: InteractiveViewer(
          child: Image.network(imageUrl),
        ),
      ),
    );
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return '';
    final time = DateTime.tryParse(timestamp);
    if (time == null) return '';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _channel?.unsubscribe();
    super.dispose();
  }
}