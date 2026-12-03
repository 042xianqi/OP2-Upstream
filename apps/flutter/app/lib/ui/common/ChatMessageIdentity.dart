// ignore_for_file: file_names

import '../../core/proxy/generated/CoreProxyModels.g.dart' as core_proxy;

/// Holds the immutable display identity saved on the selected message revision.
class ChatMessageIdentity {
  /// Creates the exact saved title and avatar without consulting the current chat.
  const ChatMessageIdentity({required this.title, required this.avatarUri});

  final String title;
  final String? avatarUri;

  /// Identifies an explicit provider-logo avatar through its declared URI scheme.
  bool get usesProviderLogo =>
      avatarUri != null && Uri.parse(avatarUri!).scheme == 'provider-logo';
}

/// Reads assistant display metadata; the execution participant never names user input.
///
/// Historical rows may carry an incomplete identity payload because older builds
/// stored the raw model id (or an empty string) as the participant name. A single
/// malformed row must never abort rendering of the whole conversation, so this
/// reader degrades to "no identity" instead of throwing and lets the caller fall
/// back to the provider/model label it already has.
ChatMessageIdentity? readChatMessageIdentity(core_proxy.ChatMessage message) {
  if (message.sender != 'ai') return null;
  final value = message.pluginExtensions['host.chat.identity'];
  if (value == null) return null;
  if (value is! Map) return null;
  final title = value['title'];
  if (title is! String) return null;
  final trimmed = title.trim();
  if (trimmed.isEmpty) return null;
  final avatar = value['avatarUri'];
  if (avatar != null && avatar is! String) return null;
  return ChatMessageIdentity(title: trimmed, avatarUri: avatar as String?);
}

/// Reports whether a stored identity payload is structurally usable.
///
/// Diagnostics and migration tooling use this to flag legacy rows without
/// risking an exception on the rendering path.
bool hasUsableChatMessageIdentity(core_proxy.ChatMessage message) =>
    readChatMessageIdentity(message) != null;
