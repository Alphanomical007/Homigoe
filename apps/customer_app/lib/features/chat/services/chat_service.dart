/// Legacy chat service kept for backwards compatibility.
///
/// The real-time job chat feature now uses [JobChatRepository]. This class
/// remains only to avoid breaking imports in older code paths while the new
/// implementation rolls out.
@Deprecated('Use JobChatRepository instead')
class ChatService {
  const ChatService();
}