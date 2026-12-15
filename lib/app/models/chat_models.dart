/// Single chat message inside a buyer-seller conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isMine,
    required this.timeLabel,
  });

  final String id;
  final String text;
  final bool isMine;
  final String timeLabel;
}

/// Conversation thread anchored to a marketplace listing.
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.productPrice,
    required this.productImageAsset,
    required this.peerName,
    required this.peerLocation,
    required this.messages,
    this.unreadCount = 0,
  });

  final String id;
  final String productId;
  final String productTitle;
  final int productPrice;
  final String productImageAsset;
  final String peerName;
  final String peerLocation;
  final List<ChatMessage> messages;
  final int unreadCount;

  String get lastMessage => messages.isEmpty ? '' : messages.last.text;

  String get lastTime => messages.isEmpty ? '' : messages.last.timeLabel;

  ChatConversation copyWith({
    List<ChatMessage>? messages,
    int? unreadCount,
  }) {
    return ChatConversation(
      id: id,
      productId: productId,
      productTitle: productTitle,
      productPrice: productPrice,
      productImageAsset: productImageAsset,
      peerName: peerName,
      peerLocation: peerLocation,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
