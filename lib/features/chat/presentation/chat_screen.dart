import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/features/chat/application/chat_controller.dart';
import 'package:nova_ai/features/chat/domain/chat_models.dart';
import 'package:nova_ai/features/chat/domain/markdown_lite.dart';
import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 7 - AI Chat. Real Gemini conversation through the AI Gateway
/// (streaming, stop, regenerate, copy, Firestore history). The visual design is
/// unchanged: all bubbles, chips and the composer below are the original widgets.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.conversationId});

  /// Set when re-opening an older conversation from Chat History.
  final String? conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final id = widget.conversationId;
    if (id != null) {
      Future.microtask(() => ref.read(chatControllerProvider.notifier).open(id));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _jumpToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    if (_input.text.trim().isEmpty) return;
    final accepted = await ref.read(chatControllerProvider.notifier).send(_input.text);
    if (accepted) _input.clear();
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showNotice(context, 'Copied');
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(chatControllerProvider);
    final controller = ref.read(chatControllerProvider.notifier);

    ref.listen<ChatState>(chatControllerProvider, (prev, next) {
      if (next.notice != null && next.notice != prev?.notice) {
        showNotice(context, next.notice!);
        Future.microtask(controller.clearNotice);
      }
      final grew = prev == null ||
          next.messages.length != prev.messages.length ||
          (next.messages.isNotEmpty && prev.messages.isNotEmpty && next.messages.last.content != prev.messages.last.content);
      if (grew) _jumpToEnd();
    });

    final messages = chat.messages;
    final children = <Widget>[];

    if (chat.loadingConversation) {
      children.add(const CosmicLoadingList(count: 3));
    } else if (chat.openError != null) {
      children.add(CosmicErrorState(onRetry: () => controller.open(chat.conversationId!)));
    }

    for (var i = 0; i < messages.length; i++) {
      final m = messages[i];
      if (i > 0) children.add(const SizedBox(height: 14));
      if (m.role == ChatRole.user) {
        children.add(_UserBubble(m.content));
      } else {
        children.add(_assistantBubble(m, isLast: i == messages.length - 1, busy: chat.busy, controller: controller));
      }
    }
    if (chat.busy) {
      children.add(const SizedBox(height: 14));
      children.add(_StopChip(onStop: controller.stop));
    }

    return CosmicScaffold(
      title: 'AI Chat',
      scrollController: _scroll,
      actions: [
        CosmicIconButton(icon: Icons.search_rounded, tooltip: 'Search chats', onPressed: () => context.push(Routes.history)),
        CosmicIconButton(icon: Icons.add_rounded, tooltip: 'New chat', onPressed: () {
          controller.newChat();
          _input.clear();
        }),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
      bottom: _Composer(controller: _input, onSend: _send),
    );
  }

  Widget _assistantBubble(ChatMessage m, {required bool isLast, required bool busy, required ChatController controller}) {
    final p = context.cosmic;
    final thinking = m.status == MessageStatus.streaming && m.content.isEmpty;
    final isError = m.status == MessageStatus.error;
    final finished = m.status == MessageStatus.complete || m.status == MessageStatus.stopped;

    final parts = <Widget>[];
    if (thinking) {
      parts.add(const Text('Thinking…'));
    } else {
      final blocks = parseBlocks(m.content);
      for (var i = 0; i < blocks.length; i++) {
        if (i > 0) parts.add(const SizedBox(height: 10));
        final b = blocks[i];
        parts.add(b.isCode
            ? _CodeBlock(language: b.language.isEmpty ? 'code' : b.language, code: b.text, onCopy: () => _copy(b.text))
            : Text.rich(_inline(b.text)));
      }
    }
    if (isError) {
      if (parts.isNotEmpty) parts.add(const SizedBox(height: 8));
      parts.add(Text(m.errorText ?? 'Something went wrong.', style: TextStyle(color: p.danger)));
    }
    if ((finished && m.content.isNotEmpty) || isError) {
      parts.add(const SizedBox(height: 10));
      parts.add(_MsgActions(
        showCopy: !isError,
        showRegenerate: isLast,
        onCopy: () => _copy(m.content),
        onRegenerate: busy ? null : controller.regenerate,
      ));
    }

    return _AiBubble(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: parts,
      ),
    );
  }

  TextSpan _inline(String text) => TextSpan(
        children: [
          for (final (s, bold) in parseBold(text))
            TextSpan(text: s, style: bold ? const TextStyle(fontWeight: FontWeight.w800) : null),
        ],
      );
}

class _UserBubble extends StatelessWidget {
  const _UserBubble(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [CosmicColors.primary.o(.9), CosmicColors.blue.o(.75)]),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(6),
            ),
            border: Border.all(color: Colors.white.o(.2)),
            boxShadow: [BoxShadow(color: CosmicColors.primary.o(.35), blurRadius: 20)],
          ),
          child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)),
        ),
      ),
    );
  }
}

class _AiBubble extends StatelessWidget {
  const _AiBubble({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .88),
        child: GlassCard(
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(colors: [Colors.white, CosmicColors.violet, CosmicColors.primary], stops: [.15, .45, 1]),
                      boxShadow: [BoxShadow(color: CosmicColors.violet.o(.9), blurRadius: 10)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('NOVA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .4, color: p.text3)),
                ],
              ),
              const SizedBox(height: 8),
              DefaultTextStyle.merge(style: const TextStyle(fontSize: 15, height: 1.55), child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.language, required this.code, required this.onCopy});
  final String language, code;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF120C2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CosmicColors.violet.o(.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              children: [
                Text(language, style: const TextStyle(fontSize: 12, color: Color(0xFFBDB2F5))),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onCopy,
                  child: const Icon(Icons.copy_rounded, size: 14, color: Color(0xFFBDB2F5)),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: CosmicColors.violet.o(.22)),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Text(code, style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, height: 1.55, color: Color(0xFFE8E4FF))),
          ),
        ],
      ),
    );
  }
}

class _MsgActions extends StatelessWidget {
  const _MsgActions({
    required this.onCopy,
    required this.onRegenerate,
    this.showCopy = true,
    this.showRegenerate = true,
  });

  final VoidCallback onCopy;
  final VoidCallback? onRegenerate;
  final bool showCopy;
  final bool showRegenerate;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        if (showCopy) CosmicChip('Copy', icon: Icons.copy_rounded, onTap: onCopy),
        if (showRegenerate) CosmicChip('Regenerate', icon: Icons.refresh_rounded, onTap: onRegenerate),
      ],
    );
  }
}

class _StopChip extends StatelessWidget {
  const _StopChip({required this.onStop});
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CosmicChip('Stop generating', icon: Icons.stop_rounded, onTap: onStop),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.onSend});
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: AskBox(hint: 'Message NOVA…', controller: controller, onSend: onSend),
    );
  }
}
