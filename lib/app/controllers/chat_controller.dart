import 'dart:async';

import 'package:get/get.dart';

import '../models/chat_models.dart';
import '../models/product.dart';
import '../services/revora_api_client.dart';

/// GetX MVC controller managing marketplace conversations and message threads.
class ChatController extends GetxController {
  ChatController({
    required List<Product> seedProducts,
    this._apiClient,
  }) {
    _seedInitialConversations(seedProducts);
  }

  final RevoraApiClient? _apiClient;
  final RxList<ChatConversation> _conversations = <ChatConversation>[].obs;
  final RxString searchQuery = ''.obs;
  final Map<String, Future<String?>> _pendingConversationCreations =
      <String, Future<String?>>{};
  final Map<String, String> _idAliases = <String, String>{};
  int? _activeUserId;

  String _resolveId(String conversationId) =>
      _idAliases[conversationId] ?? conversationId;

  /// Clears in-memory conversations and pending state when signing out.
  void resetForLogout() {
    _activeUserId = null;
    _conversations.clear();
    _pendingConversationCreations.clear();
    _idAliases.clear();
    searchQuery.value = '';
  }

  int get totalUnreadCount => _conversations.fold<int>(
        0,
        (sum, conv) => sum + conv.unreadCount,
      );

  List<ChatConversation> get conversations {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) {
      return _conversations.toList();
    }
    return _conversations
        .where(
          (conv) =>
              conv.peerName.toLowerCase().contains(query) ||
              conv.productTitle.toLowerCase().contains(query) ||
              conv.lastMessage.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<void> syncFromApi({int? currentUserId}) async {
    if (currentUserId != null && currentUserId != _activeUserId) {
      _activeUserId = currentUserId;
      _conversations.clear();
      _pendingConversationCreations.clear();
      _idAliases.clear();
    }

    final client = _apiClient;
    if (client == null || (client.authToken?.isEmpty ?? true)) {
      return;
    }

    try {
      final response = await client.get('/conversations');
      final raw = response['data'];
      if (raw is! List) {
        return;
      }

      final synced = <ChatConversation>[];
      for (final row in raw.whereType<Map<String, dynamic>>()) {
        final convId = (row['id'] ?? '').toString();
        final buyerId = (row['buyer_id'] as num?)?.toInt();
        final isBuyer = currentUserId == null || buyerId == currentUserId;
        final peerName = (isBuyer ? row['seller_name'] : row['buyer_name'])
                ?.toString() ??
            'Pengguna Revora';

        final messages = <ChatMessage>[];
        try {
          final msgRes = await client.get('/conversations/$convId/messages');
          final rawMsgs = msgRes['data'];
          if (rawMsgs is List) {
            for (final msg in rawMsgs.whereType<Map<String, dynamic>>()) {
              final senderId = (msg['sender_id'] as num?)?.toInt();
              messages.add(
                ChatMessage(
                  id: (msg['id'] ?? '').toString(),
                  text: (msg['content'] ?? '').toString(),
                  isMine: currentUserId != null && senderId == currentUserId,
                  timeLabel: _formatTimestamp(msg['created_at']?.toString()),
                ),
              );
            }
          }
        } catch (_) {
          // Leave messages empty on failure.
        }

        synced.add(
          ChatConversation(
            id: convId,
            productId: (row['product_id'] ?? '').toString(),
            productTitle: (row['product_title'] ?? '').toString(),
            productPrice: (row['product_price'] as num?)?.toInt() ?? 0,
            productImageAsset:
                (row['product_image_url'] ?? 'assets/images/headphones.jpg')
                    .toString(),
            peerName: peerName,
            peerLocation: (row['seller_city'] ?? 'Banjarmasin').toString(),
            messages: messages,
          ),
        );
      }

      if (_activeUserId != currentUserId) {
        return;
      }
      _conversations.assignAll(synced);
    } catch (_) {
      // Keep local seed conversations when offline.
    }
  }

  /// Refreshes messages for a single conversation from CI4 so incoming replies appear live.
  Future<void> syncConversationMessages(
    String conversationId, {
    int? currentUserId,
  }) async {
    final client = _apiClient;
    if (client == null || (client.authToken?.isEmpty ?? true)) {
      return;
    }

    final resolvedId = _resolveId(conversationId);
    if (int.tryParse(resolvedId) == null) {
      return;
    }

    try {
      final msgRes = await client.get('/conversations/$resolvedId/messages');
      if (currentUserId != null && _activeUserId != currentUserId) {
        return;
      }
      final rawMsgs = msgRes['data'];
      if (rawMsgs is! List) {
        return;
      }

      final fetched = rawMsgs.whereType<Map<String, dynamic>>().map((msg) {
        final senderId = (msg['sender_id'] as num?)?.toInt();
        return ChatMessage(
          id: (msg['id'] ?? '').toString(),
          text: (msg['content'] ?? '').toString(),
          isMine: currentUserId != null && senderId == currentUserId,
          timeLabel: _formatTimestamp(msg['created_at']?.toString()),
        );
      }).toList();

      _conversations.assignAll(
        _conversations.map((conv) {
          if (conv.id != resolvedId) {
            return conv;
          }
          return conv.copyWith(messages: fetched);
        }).toList(),
      );
    } catch (_) {
      // Keep existing messages if offline.
    }
  }

  String _formatTimestamp(String? raw) {
    if (raw == null || raw.length < 16) {
      return _currentTimeLabel();
    }
    return raw.substring(11, 16);
  }

  void _seedInitialConversations(List<Product> products) {
    if (products.isEmpty) {
      return;
    }

    final first = products.first;
    final initialList = <ChatConversation>[
      ChatConversation(
        id: 'conv-${first.id}',
        productId: first.id,
        productTitle: first.title,
        productPrice: first.price,
        productImageAsset: first.imageAsset,
        peerName: first.sellerName,
        peerLocation: first.location,
        unreadCount: 1,
        messages: const <ChatMessage>[
          ChatMessage(
            id: 'm-1',
            text: 'Halo kak, headphone Sony WH-1000XM4 nya masih ada?',
            isMine: true,
            timeLabel: '10:12',
          ),
          ChatMessage(
            id: 'm-2',
            text:
                'Masih ready kak! Kondisi mulus lengkap dengan hard case dan kabel ori.',
            isMine: false,
            timeLabel: '10:14',
          ),
          ChatMessage(
            id: 'm-3',
            text: 'Bisa ketemuan sore ini jam 4 di area Banjarmasin Tengah?',
            isMine: true,
            timeLabel: '10:16',
          ),
          ChatMessage(
            id: 'm-4',
            text:
                'Bisa kak, nanti kita scan QR serah terima di aplikasi ya biar aman.',
            isMine: false,
            timeLabel: '10:18',
          ),
        ],
      ),
    ];

    if (products.length > 1) {
      final second = products[1];
      initialList.add(
        ChatConversation(
          id: 'conv-${second.id}',
          productId: second.id,
          productTitle: second.title,
          productPrice: second.price,
          productImageAsset: second.imageAsset,
          peerName: second.sellerName,
          peerLocation: second.location,
          messages: const <ChatMessage>[
            ChatMessage(
              id: 'm-5',
              text: 'Kak, shutter count kamera mirrorless-nya sekitar berapa ya?',
              isMine: true,
              timeLabel: 'Kemarin',
            ),
            ChatMessage(
              id: 'm-6',
              text: 'Sekitar 4 ribuan kak, jarang dipakai dan lensa aman.',
              isMine: false,
              timeLabel: 'Kemarin',
            ),
          ],
        ),
      );
    }

    _conversations.assignAll(initialList);
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  ChatConversation? findById(String conversationId) {
    final targetId = _resolveId(conversationId);
    for (final conv in _conversations) {
      if (conv.id == targetId || conv.id == conversationId) {
        return conv;
      }
    }
    return null;
  }

  ChatConversation openOrCreateConversation(Product product) {
    for (final conv in _conversations) {
      if (conv.productId == product.id) {
        markAsRead(conv.id);
        return conv;
      }
    }

    final localId = 'conv-${product.id}-${DateTime.now().millisecondsSinceEpoch}';
    final created = ChatConversation(
      id: localId,
      productId: product.id,
      productTitle: product.title,
      productPrice: product.price,
      productImageAsset: product.imageAsset,
      peerName: product.sellerName,
      peerLocation: product.location,
      messages: <ChatMessage>[
        ChatMessage(
          id: 'm-${DateTime.now().millisecondsSinceEpoch}',
          text:
              'Halo ${product.sellerName}, apakah ${product.title} masih tersedia?',
          isMine: true,
          timeLabel: _currentTimeLabel(),
        ),
      ],
    );

    _conversations.insert(0, created);

    final numericProductId = int.tryParse(product.id);
    final client = _apiClient;
    if (numericProductId != null &&
        client != null &&
        (client.authToken?.isNotEmpty ?? false)) {
      _pendingConversationCreations[localId] = _syncCreatedConversation(
        client,
        localId,
        numericProductId,
      );
    }
    return created;
  }

  Future<String?> _syncCreatedConversation(
    RevoraApiClient client,
    String localId,
    int productId,
  ) async {
    try {
      final res = await client.post(
        '/conversations',
        body: <String, dynamic>{'product_id': productId},
      );
      final data = res['data'];
      if (data is Map<String, dynamic>) {
        final serverId = (data['id'] ?? '').toString();
        if (serverId.isNotEmpty) {
          _idAliases[localId] = serverId;
          final existingConv = findById(localId);
          final initialMessage = existingConv?.messages.firstOrNull;
          if (initialMessage != null) {
            try {
              final existingMsgsRes = await client.get(
                '/conversations/$serverId/messages',
              );
              final existingMsgs = existingMsgsRes['data'];
              if (existingMsgs is List && existingMsgs.isEmpty) {
                await client.post(
                  '/conversations/$serverId/messages',
                  body: <String, dynamic>{'content': initialMessage.text},
                );
              }
            } catch (_) {
              // Ignore if initial greeting sync fails.
            }
          }
          _conversations.assignAll(
            _conversations
                .map((conv) {
                  if (conv.id != localId) {
                    return conv;
                  }
                  return ChatConversation(
                    id: serverId,
                    productId: conv.productId,
                    productTitle: conv.productTitle,
                    productPrice: conv.productPrice,
                    productImageAsset: conv.productImageAsset,
                    peerName: conv.peerName,
                    peerLocation: conv.peerLocation,
                    messages: conv.messages,
                    unreadCount: conv.unreadCount,
                  );
                })
                .toList(),
          );
          return serverId;
        }
      }
    } catch (_) {
      // Keep local conversation when offline.
    } finally {
      _pendingConversationCreations.remove(localId);
    }
    return null;
  }

  void markAsRead(String conversationId) {
    final targetId = _resolveId(conversationId);
    var changed = false;
    final updated = _conversations.map((conv) {
      if (conv.id == targetId && conv.unreadCount > 0) {
        changed = true;
        return conv.copyWith(unreadCount: 0);
      }
      return conv;
    }).toList();
    if (changed) {
      _conversations.assignAll(updated);
    }
  }

  void sendMessage(String conversationId, String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) {
      return;
    }

    final targetId = _resolveId(conversationId);
    final newMessage = ChatMessage(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      isMine: true,
      timeLabel: _currentTimeLabel(),
    );

    _conversations.assignAll(
      _conversations
          .map((conv) {
            if (conv.id != targetId) {
              return conv;
            }
            return conv.copyWith(
              unreadCount: 0,
              messages: <ChatMessage>[...conv.messages, newMessage],
            );
          })
          .toList(),
    );

    final client = _apiClient;
    if (client != null && (client.authToken?.isNotEmpty ?? false)) {
      unawaited(_sendMessageRemote(client, conversationId, text));
    }
  }

  Future<void> _sendMessageRemote(
    RevoraApiClient client,
    String conversationId,
    String text,
  ) async {
    var targetId = int.tryParse(_resolveId(conversationId));
    if (targetId == null) {
      final pending = _pendingConversationCreations[conversationId];
      if (pending != null) {
        final resolvedId = await pending;
        targetId = resolvedId != null ? int.tryParse(resolvedId) : null;
      } else {
        targetId = int.tryParse(_resolveId(conversationId));
      }
    }
    if (targetId == null) {
      return;
    }
    try {
      await client.post(
        '/conversations/$targetId/messages',
        body: <String, dynamic>{'content': text},
      );
    } catch (_) {
      // Keep optimistic local message if offline.
    }
  }

  String _currentTimeLabel() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
