import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../bookings/models/booking.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../../models/chat_message.dart';

/// Demo chat screen for testing without Firebase
class DemoChatScreen extends StatefulWidget {
  final Booking booking;

  const DemoChatScreen({
    super.key,
    required this.booking,
  });

  @override
  State<DemoChatScreen> createState() => _DemoChatScreenState();
}

class _DemoChatScreenState extends State<DemoChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeDemoMessages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Initialize with demo messages
  void _initializeDemoMessages() {
    final now = DateTime.now();
    
    _messages.addAll([
      ChatMessage(
        id: '1',
        senderId: 'system',
        senderName: 'System',
        senderType: 'system',
        message: 'Chat started for ${widget.booking.serviceName} booking',
        timestamp: now.subtract(const Duration(minutes: 30)),
        type: MessageType.system,
      ),
      ChatMessage(
        id: '2',
        senderId: 'provider_${widget.booking.providerName?.replaceAll(' ', '_').toLowerCase()}',
        senderName: widget.booking.providerName ?? 'Provider',
        senderType: 'provider',
        message: 'Hello! I\'m ${widget.booking.providerName}, your service provider. I\'ll be there at the scheduled time.',
        timestamp: now.subtract(const Duration(minutes: 25)),
      ),
      ChatMessage(
        id: '3',
        senderId: 'customer_demo_123',
        senderName: 'You',
        senderType: 'customer',
        message: 'Great! Looking forward to it. Do you need any special access to the area?',
        timestamp: now.subtract(const Duration(minutes: 20)),
        isRead: true,
      ),
      ChatMessage(
        id: '4',
        senderId: 'provider_${widget.booking.providerName?.replaceAll(' ', '_').toLowerCase()}',
        senderName: widget.booking.providerName ?? 'Provider',
        senderType: 'provider',
        message: 'No special access needed. I have all the tools required for the job.',
        timestamp: now.subtract(const Duration(minutes: 15)),
      ),
      ChatMessage(
        id: '5',
        senderId: 'customer_demo_123',
        senderName: 'You',
        senderType: 'customer',
        message: 'Perfect! See you soon.',
        timestamp: now.subtract(const Duration(minutes: 10)),
        isRead: true,
      ),
    ]);
  }

  /// Send text message
  void _sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: 'customer_demo_123',
      senderName: 'You',
      senderType: 'customer',
      message: message.trim(),
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.insert(0, newMessage);
      _isLoading = false;
    });

    _scrollToBottom();

    // Simulate provider response
    _simulateProviderResponse(message);
  }

  /// Simulate provider auto-response
  void _simulateProviderResponse(String customerMessage) async {
    await Future.delayed(const Duration(seconds: 2));
    
    String response = 'Thanks for your message!';
    
    // Simple response logic based on customer message
    if (customerMessage.toLowerCase().contains('time') || 
        customerMessage.toLowerCase().contains('when')) {
      response = 'I\'ll be there at ${widget.booking.timeSlot} as scheduled.';
    } else if (customerMessage.toLowerCase().contains('address') || 
               customerMessage.toLowerCase().contains('location')) {
      response = 'I have your address: ${widget.booking.address}';
    } else if (customerMessage.toLowerCase().contains('call') || 
               customerMessage.toLowerCase().contains('phone')) {
      response = 'You can call me at ${widget.booking.providerPhone ?? '(555) 123-4567'} if needed.';
    } else if (customerMessage.toLowerCase().contains('price') || 
               customerMessage.toLowerCase().contains('cost')) {
      response = 'The service cost is ₹${widget.booking.price.toStringAsFixed(0)} as agreed.';
    }

    final providerMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: 'provider_${widget.booking.providerName?.replaceAll(' ', '_').toLowerCase()}',
      senderName: widget.booking.providerName ?? 'Provider',
      senderType: 'provider',
      message: response,
      timestamp: DateTime.now(),
    );

    if (mounted) {
      setState(() {
        _messages.insert(0, providerMessage);
      });
      _scrollToBottom();
    }
  }

  /// Send image message (demo functionality)
  void _sendImage(ImageSource source) async {
    setState(() {
      _isLoading = true;
    });

    // Simulate image picking and sending
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Image ${source == ImageSource.camera ? 'camera' : 'gallery'} feature in demo mode'),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  /// Scroll to bottom of chat
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState()
                : _buildMessagesList(),
          ),

          // Message input
          MessageInput(
            onSendMessage: _sendMessage,
            onSendImage: _sendImage,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }

  /// Build custom app bar with provider info
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back,
          color: AppColors.textOnPrimary,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          // Provider photo
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.textOnPrimary.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: widget.booking.providerPhoto != null
                ? ClipOval(
                    child: Image.network(
                      widget.booking.providerPhoto!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildProviderAvatar();
                      },
                    ),
                  )
                : _buildProviderAvatar(),
          ),

          const SizedBox(width: 12),

          // Provider info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.booking.providerName ?? 'Provider',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.booking.providerRating != null)
                  Text(
                    '⭐ ${widget.booking.providerRating!.toStringAsFixed(1)}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textOnPrimary.withValues(alpha: 0.9),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Call button
        IconButton(
          icon: const Icon(
            Icons.call,
            color: AppColors.textOnPrimary,
          ),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Call ${widget.booking.providerName ?? 'provider'} - Demo Mode'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
        // More options
        PopupMenuButton<String>(
          icon: const Icon(
            Icons.more_vert,
            color: AppColors.textOnPrimary,
          ),
          onSelected: (value) {
            switch (value) {
              case 'booking_details':
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Booking details - Demo Mode'),
                    duration: Duration(seconds: 2),
                  ),
                );
                break;
              case 'clear_chat':
                _showClearChatDialog();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'booking_details',
              child: ListTile(
                leading: Icon(Icons.receipt_long),
                title: Text('Booking Details'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'clear_chat',
              child: ListTile(
                leading: Icon(Icons.delete_outline, color: Colors.red),
                title: Text('Clear Chat', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build provider avatar fallback
  Widget _buildProviderAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.textOnPrimary.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        color: AppColors.textOnPrimary,
        size: 20,
      ),
    );
  }

  /// Build messages list
  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final isMe = message.senderId == 'customer_demo_123';
        final showTimestamp = _shouldShowTimestamp(index);

        return MessageBubble(
          message: message,
          isMe: isMe,
          showTimestamp: showTimestamp,
        );
      },
    );
  }

  /// Check if timestamp should be shown
  bool _shouldShowTimestamp(int index) {
    if (index == _messages.length - 1) return true; // First message
    
    final currentMessage = _messages[index];
    final nextMessage = _messages[index + 1];
    
    final timeDifference = nextMessage.timestamp.difference(currentMessage.timestamp);
    return timeDifference.inMinutes > 5;
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Start your conversation',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Send a message to ${widget.booking.providerName ?? 'your provider'}',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Show clear chat confirmation dialog
  void _showClearChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat'),
        content: const Text(
          'Are you sure you want to clear this chat? (Demo Mode)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Chat cleared - Demo Mode'),
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}