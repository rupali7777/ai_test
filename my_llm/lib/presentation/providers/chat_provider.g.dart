// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$allChatsHash() => r'122d4ff63a48ffd58d89df78de7db15ba863ab65';

/// Provider for all chats (stream)
///
/// Copied from [allChats].
@ProviderFor(allChats)
final allChatsProvider = AutoDisposeStreamProvider<List<Chat>>.internal(
  allChats,
  name: r'allChatsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$allChatsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllChatsRef = AutoDisposeStreamProviderRef<List<Chat>>;
String _$chatMessagesHash() => r'44c9a1731e878ecc9c7feff86122cf2e7472f3d2';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Provider for messages in a specific chat (stream)
///
/// Copied from [chatMessages].
@ProviderFor(chatMessages)
const chatMessagesProvider = ChatMessagesFamily();

/// Provider for messages in a specific chat (stream)
///
/// Copied from [chatMessages].
class ChatMessagesFamily extends Family<AsyncValue<List<Message>>> {
  /// Provider for messages in a specific chat (stream)
  ///
  /// Copied from [chatMessages].
  const ChatMessagesFamily();

  /// Provider for messages in a specific chat (stream)
  ///
  /// Copied from [chatMessages].
  ChatMessagesProvider call(String chatId) {
    return ChatMessagesProvider(chatId);
  }

  @override
  ChatMessagesProvider getProviderOverride(
    covariant ChatMessagesProvider provider,
  ) {
    return call(provider.chatId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'chatMessagesProvider';
}

/// Provider for messages in a specific chat (stream)
///
/// Copied from [chatMessages].
class ChatMessagesProvider extends AutoDisposeStreamProvider<List<Message>> {
  /// Provider for messages in a specific chat (stream)
  ///
  /// Copied from [chatMessages].
  ChatMessagesProvider(String chatId)
    : this._internal(
        (ref) => chatMessages(ref as ChatMessagesRef, chatId),
        from: chatMessagesProvider,
        name: r'chatMessagesProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$chatMessagesHash,
        dependencies: ChatMessagesFamily._dependencies,
        allTransitiveDependencies:
            ChatMessagesFamily._allTransitiveDependencies,
        chatId: chatId,
      );

  ChatMessagesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.chatId,
  }) : super.internal();

  final String chatId;

  @override
  Override overrideWith(
    Stream<List<Message>> Function(ChatMessagesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ChatMessagesProvider._internal(
        (ref) => create(ref as ChatMessagesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        chatId: chatId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<Message>> createElement() {
    return _ChatMessagesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatMessagesProvider && other.chatId == chatId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, chatId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ChatMessagesRef on AutoDisposeStreamProviderRef<List<Message>> {
  /// The parameter `chatId` of this provider.
  String get chatId;
}

class _ChatMessagesProviderElement
    extends AutoDisposeStreamProviderElement<List<Message>>
    with ChatMessagesRef {
  _ChatMessagesProviderElement(super.provider);

  @override
  String get chatId => (origin as ChatMessagesProvider).chatId;
}

String _$currentChatNotifierHash() =>
    r'22d7ae08a0cd21d304c37aa2c322615cabbc05ca';

/// Current active chat notifier
///
/// Copied from [CurrentChatNotifier].
@ProviderFor(CurrentChatNotifier)
final currentChatNotifierProvider =
    AutoDisposeAsyncNotifierProvider<CurrentChatNotifier, Chat?>.internal(
      CurrentChatNotifier.new,
      name: r'currentChatNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$currentChatNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CurrentChatNotifier = AutoDisposeAsyncNotifier<Chat?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
