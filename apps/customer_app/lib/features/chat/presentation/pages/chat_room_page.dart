import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../shared/theme/design_tokens.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../application/job_chat_providers.dart';
import '../../data/job_chat_repository.dart';
import '../../models/chat_message.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/message_input.dart';

class ChatRoomPageArgs {
  const ChatRoomPageArgs({
    required this.jobId,
    required this.jobTitle,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserRole,
    required this.currentUserRole,
    this.otherUserAvatar,
    this.otherUserPhone,
    this.otherUserRating,
    this.serviceIcon,
  });

  final String jobId;
  final String jobTitle;
  final String otherUserId;
  final String otherUserName;
  final ChatParticipantRole otherUserRole;
  final ChatParticipantRole currentUserRole;
  final String? otherUserAvatar;
  final String? otherUserPhone;
  final double? otherUserRating;
  final IconData? serviceIcon;
}

class ChatRoomPage extends ConsumerStatefulWidget {
  const ChatRoomPage({super.key, required this.args});

  final ChatRoomPageArgs args;

  @override
  ConsumerState<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends ConsumerState<ChatRoomPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        await _markMessagesAsRead(user.uid);
      }
    });

    ref.listen<AsyncValue<List<ChatMessage>>>(
      jobChatMessagesProvider(widget.args.jobId),
      (previous, next) {
        next.whenData((messages) {
          if (messages.isEmpty) {
            return;
          }
          _scrollToBottom();
          final currentUser = ref.read(currentUserProvider);
          if (currentUser != null) {
            _markMessagesAsRead(currentUser.uid);
          }
        });
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _markMessagesAsRead(String userId) async {
    try {
      await ref.read(jobChatRepositoryProvider).markMessagesAsRead(
            jobId: widget.args.jobId,
            userId: userId,
          );
    } catch (error) {
      debugPrint('⚠️ Failed to mark messages as read: $error');
    }
  }

  Future<void> _sendTextMessage(String text) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      _showNotSignedInMessage();
      return;
    }

    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    setState(() => _isSending = true);

    final repository = ref.read(jobChatRepositoryProvider);
    final sender = ChatParticipant(
      id: currentUser.uid,
      name: currentUser.displayName ?? 'You',
      role: widget.args.currentUserRole,
      avatarUrl: currentUser.photoUrl,
    );
    final recipient = ChatParticipant(
      id: widget.args.otherUserId,
      name: widget.args.otherUserName,
      role: widget.args.otherUserRole,
      avatarUrl: widget.args.otherUserAvatar,
    );

    try {
      await repository.sendTextMessage(
        jobId: widget.args.jobId,
        sender: sender,
        recipient: recipient,
        jobTitle: widget.args.jobTitle,
        text: trimmed,
      );
      _scrollToBottom();
    } catch (error) {
      _showErrorSnackBar('Failed to send message: $error');
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<void> _sendImage(ImageSource source) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      _showNotSignedInMessage();
      return;
    }

    setState(() => _isSending = true);

    final repository = ref.read(jobChatRepositoryProvider);
    final sender = ChatParticipant(
      id: currentUser.uid,
      name: currentUser.displayName ?? 'You',
      role: widget.args.currentUserRole,
      avatarUrl: currentUser.photoUrl,
    );
    final recipient = ChatParticipant(
      id: widget.args.otherUserId,
      name: widget.args.otherUserName,
      role: widget.args.otherUserRole,
      avatarUrl: widget.args.otherUserAvatar,
    );

    try {
      await repository.pickAndSendImage(
        jobId: widget.args.jobId,
        sender: sender,
        recipient: recipient,
        jobTitle: widget.args.jobTitle,
        source: source,
      );
      _scrollToBottom();
    } catch (error) {
      _showErrorSnackBar('Failed to send image: $error');
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _showNotSignedInMessage() {
    _showErrorSnackBar('Please sign in to send messages.');
    Navigator.of(context)
        .pushNamedAndRemoveUntil(RouteConstants.login, (route) => false);
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chat'),
        ),
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, RouteConstants.login),
            child: const Text('Sign in to chat'),
          ),
        ),
      );
    }

    final messagesAsync = ref.watch(
      jobChatMessagesProvider(widget.args.jobId),
    );

    return Scaffold(
      backgroundColor: DesignTokens.surface,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildJobHeader(),
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return _buildEmptyState();
                }
                return _buildMessagesList(messages, currentUser.uid);
              },
              error: (error, stackTrace) => _buildErrorState(error),
              loading: _buildLoadingState,
            ),
          ),
          MessageInput(
            onSendMessage: _sendTextMessage,
            onSendImage: _sendImage,
            isLoading: _isSending,
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: DesignTokens.primary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.args.otherUserName,
                  style: DesignTokens.bodyLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.args.jobTitle,
                  style: DesignTokens.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.call, color: Colors.white),
          onPressed: () async {
            final phone = widget.args.otherUserPhone;
            if (phone == null || phone.isEmpty) {
              _showErrorSnackBar('Phone number not available for this provider');
              return;
            }

            final uri = Uri(scheme: 'tel', path: phone);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri);
            } else {
              _showErrorSnackBar('Unable to start a call right now.');
            }
          },
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    final imageUrl = widget.args.otherUserAvatar;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: Colors.white.withValues(alpha: 0.15),
        backgroundImage: NetworkImage(imageUrl),
      );
    }
    return CircleAvatar(
      radius: 20,
      backgroundColor: Colors.white.withValues(alpha: 0.15),
      child: const Icon(Icons.person, color: Colors.white),
    );
  }

  Widget _buildJobHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              widget.args.serviceIcon ?? Icons.work_outline,
              color: DesignTokens.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.args.jobTitle,
                  style: DesignTokens.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (widget.args.otherUserRating != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        widget.args.otherUserRating!.toStringAsFixed(1),
                        style: DesignTokens.bodySmall.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList(List<ChatMessage> messages, String currentUserId) {
    final orderedMessages = List<ChatMessage>.from(messages)
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      itemCount: orderedMessages.length,
      itemBuilder: (context, index) {
        final message = orderedMessages[index];
        final isMe = message.senderId == currentUserId;
        final showTimestamp = _shouldShowTimestamp(orderedMessages, index);

        return ChatMessageBubble(
          message: message,
          isMe: isMe,
          showTimestamp: showTimestamp,
          readReceiptUserId: widget.args.otherUserId,
          onImageTap: message.imageUrl != null
              ? () => _showImageFullScreen(message.imageUrl!)
              : null,
        );
      },
    );
  }

  bool _shouldShowTimestamp(List<ChatMessage> messages, int index) {
    if (index == messages.length - 1) {
      return true;
    }
    final current = messages[index];
    final next = messages[index + 1];
    final difference = next.sentAt.difference(current.sentAt).abs();
    return difference.inMinutes >= 5;
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(
            'Failed to load messages',
            style: DesignTokens.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: DesignTokens.bodySmall.copyWith(
              color: DesignTokens.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: DesignTokens.textMuted.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 12),
          Text(
            'Start the conversation',
            style: DesignTokens.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Send a message to ${widget.args.otherUserName} about ${widget.args.jobTitle}.',
            textAlign: TextAlign.center,
            style: DesignTokens.bodySmall.copyWith(
              color: DesignTokens.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showImageFullScreen(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ImagePreviewScreen(imageUrl: url),
      ),
    );
  }
}

class _ImagePreviewScreen extends StatelessWidget {
  const _ImagePreviewScreen({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 64,
            ),
          ),
        ),
      ),
    );
  }
}
