import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/database.dart';
import '../../../core/privacy/consents.dart';
import '../../outfits/data/advanced_context.dart';
import '../../outfits/domain/advanced_engine.dart';
import '../../outfits/presentation/v2/v2_widgets.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../data/ai_services.dart';
import '../domain/ai_models.dart';
import 'ai_widgets.dart';

/// /style-chat — yazılı/sesli stil isteği. AI yalnız açık rıza ile ve en az
/// veriyle çalışır; kullanılamazsa yerel motor öneri verir (nedeni yazılır).
class StyleChatScreen extends ConsumerStatefulWidget {
  const StyleChatScreen({super.key});

  @override
  ConsumerState<StyleChatScreen> createState() => _StyleChatScreenState();
}

class _StyleChatScreenState extends ConsumerState<StyleChatScreen> {
  final _ctrl = TextEditingController();
  bool _sending = false;
  bool _listening = false;
  ChatOutcome? _last;
  List<AdvancedCandidate> _local = const [];

  @override
  void dispose() {
    if (_listening) ref.read(speechInputProvider).stop();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    final speech = ref.read(speechInputProvider);
    if (_listening) {
      await speech.stop();
      setState(() => _listening = false);
      return;
    }
    final lang = Localizations.localeOf(context).languageCode;
    final ok = await speech.start(
      localeTag: lang,
      onText: (text, done) {
        if (!mounted) return;
        setState(() {
          // Metin gönderilmez; kullanıcı görür, düzenler ve kendisi gönderir.
          _ctrl.text = text;
          _ctrl.selection = TextSelection.collapsed(offset: text.length);
          if (done) _listening = false;
        });
      },
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('chat.mic.unavailable'))));
      return;
    }
    setState(() => _listening = true);
  }

  List<AdvancedCandidate> _localSuggest() {
    final inputs = ref.read(advancedInputsProvider).value;
    if (inputs == null || inputs.wardrobeEmpty) return const [];
    final now = ref.read(clockProvider)();
    return const AdvancedSuggestionEngine()
        .suggest(inputs.request(season: Season.ofMonth(now.month), max: 3))
        .candidates;
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    final lang = Localizations.localeOf(context).languageCode;
    if (_listening) {
      await ref.read(speechInputProvider).stop();
      _listening = false;
    }
    setState(() => _sending = true);
    final history = ref.read(chatHistoryRepositoryProvider);
    await history.add('user', text);
    final owned = {
      for (final g in ref.read(garmentsProvider).value ?? const <GarmentModel>[]) g.id,
    };
    final outcome = await ref
        .read(styleChatServiceProvider)
        .ask(text, locale: lang, owned: owned);
    if (!mounted) return;
    var local = const <AdvancedCandidate>[];
    if (outcome.kind == ChatOutcomeKind.remote) {
      final a = outcome.answer!;
      await history.add('assistant', a.reply,
          garmentIds: [for (final o in a.outfits) ...o.garmentIds]);
    } else {
      local = _localSuggest();
      if (!mounted) return;
      await history.add('assistant', context.tr(outcome.reason!.labelKey),
          garmentIds: [for (final c in local) ...c.garmentIds], status: 'fallback');
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _last = outcome;
      _local = local;
      _ctrl.clear();
    });
  }

  Future<void> _clear() async {
    final ok = await confirmDialog(
      context,
      title: context.tr('chat.clear.title'),
      message: context.tr('chat.clear.body'),
      confirmLabel: context.tr('chat.clear.confirm'),
      destructive: true,
    );
    if (!ok) return;
    await ref.read(chatHistoryRepositoryProvider).clear();
    if (mounted) setState(() => _last = null);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final consents = ref.watch(consentsProvider).value ?? const {};
    final aiOn = consents[ConsentKind.ai] ?? false;
    final history = ref.watch(chatHistoryProvider).value ?? const <AiChatMessage>[];
    final garments = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final byId = {for (final g in garments) g.id: g};

    return AppScaffold(
      title: context.tr('feature.style_chat'),
      actions: [
        if (history.isNotEmpty)
          IconButton(
            key: const Key('chat_clear'),
            tooltip: context.tr('chat.clear.title'),
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _clear,
          ),
      ],
      body: Column(
        children: [
          Expanded(
            child: ListView(
              key: const Key('chat_list'),
              children: [
                const BrandPhoto(BrandPhotos.homeStyleChat,
                    aspectRatio: 16 / 9, maxHeightFactor: 0.18),
                const SizedBox(height: AppSpacing.m),
                if (session.isGuest)
                  const SignInRequired(messageKey: 'chat.sign_in')
                else
                  ConsentCard(
                    switchKey: const Key('chat_consent_switch'),
                    titleKey: 'chat.consent.title',
                    pointKeys: const [
                      'chat.consent.sent',
                      'chat.consent.not_sent',
                      'chat.consent.voice',
                      'chat.consent.training',
                    ],
                    granted: aiOn,
                    onChanged: (v) =>
                        ref.read(cloudConsentControllerProvider).set(ConsentKind.ai, v),
                  ),
                const SizedBox(height: AppSpacing.s),
                NoteCard(text: context.tr('chat.local_note')),
                const SizedBox(height: AppSpacing.m),
                for (final m in history)
                  _Bubble(
                    message: m,
                    titles: [
                      for (final id in _ids(m))
                        if (byId[id] != null) garmentTitle(context, byId[id]!, cats),
                    ],
                  ),
                if (_last != null) ..._result(context, _last!, byId, cats),
                const SizedBox(height: AppSpacing.l),
              ],
            ),
          ),
          _InputRow(
            controller: _ctrl,
            sending: _sending,
            listening: _listening,
            onMic: _toggleMic,
            onSend: _send,
          ),
        ],
      ),
    );
  }

  static List<String> _ids(AiChatMessage m) {
    try {
      return (jsonDecode(m.garmentIds) as List).whereType<String>().toList();
    } catch (_) {
      return const [];
    }
  }

  List<Widget> _result(BuildContext context, ChatOutcome o,
      Map<String, GarmentModel> byId, List<CategoryInfo> cats) {
    final theme = Theme.of(context);
    if (o.kind == ChatOutcomeKind.localFallback) {
      return [
        NoteCard(
          key: const Key('chat_fallback_note'),
          text: context.tr(o.reason!.labelKey),
          warning: o.reason == FallbackReason.quotaExhausted,
        ),
        if (o.quota != null) ...[
          const SizedBox(height: AppSpacing.s),
          QuotaBadge(quota: o.quota),
        ],
        const SizedBox(height: AppSpacing.s),
        Text(context.tr('chat.local.title'), style: theme.textTheme.titleSmall),
        if (_local.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s),
            child: Text(context.tr('chat.local.empty')),
          ),
        for (var i = 0; i < _local.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s),
            child: AdvancedCandidateCard(index: i, candidate: _local[i]),
          ),
        if (o.reason == FallbackReason.noConsent || o.reason == FallbackReason.signedOut)
          const SizedBox.shrink()
        else
          TextButton(
            onPressed: () => context.push('/outfits/suggest/advanced'),
            child: Text(context.tr('chat.local.more')),
          ),
      ];
    }
    final a = o.answer!;
    // Son savunma: yalnız bu cihazdaki dolapta olan parçalar gösterilir.
    final shown = a.onlyOwned(byId.keys.toSet());
    return [
      if (o.quota != null) QuotaBadge(quota: o.quota),
      for (var i = 0; i < shown.outfits.length; i++)
        AppCard(
          key: Key('chat_outfit_$i'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('chat.outfit', {'n': i + 1}), style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final id in shown.outfits[i].garmentIds)
                    ActionChip(
                      avatar: const Icon(Icons.checkroom_rounded, size: 16),
                      label: Text(garmentTitle(context, byId[id]!, cats)),
                      onPressed: () => context.push('/wardrobe/item/$id'),
                    ),
                ],
              ),
              if (shown.outfits[i].reason.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(shown.outfits[i].reason, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      if (shown.missingSuggestions.isNotEmpty)
        AppCard(
          key: const Key('chat_missing'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('chat.missing.title'), style: theme.textTheme.titleSmall),
              Text(context.tr('chat.missing.note'), style: theme.textTheme.bodySmall),
              for (final m in shown.missingSuggestions)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lightbulb_outline_rounded),
                  title: Text(m),
                  trailing: Chip(label: Text(context.tr('chat.missing.badge'))),
                ),
            ],
          ),
        ),
      if (shown.droppedIds > 0)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s),
          child: Text(context.tr('chat.dropped', {'n': shown.droppedIds}),
              style: theme.textTheme.bodySmall),
        ),
    ];
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.titles});
  final AiChatMessage message;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final mine = message.role == 'user';
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.s),
        padding: const EdgeInsets.all(AppSpacing.s),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        decoration: BoxDecoration(
          color: mine ? cs.primaryContainer : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.status == 'fallback')
              Text(context.tr('chat.bubble.local'),
                  style: Theme.of(context).textTheme.labelSmall),
            Text(message.body),
            if (titles.isNotEmpty)
              Text(titles.join(' · '), style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.controller,
    required this.sending,
    required this.listening,
    required this.onMic,
    required this.onSend,
  });
  final TextEditingController controller;
  final bool sending;
  final bool listening;
  final VoidCallback onMic;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s),
        child: Row(
          children: [
            IconButton(
              key: const Key('chat_mic'),
              tooltip: context.tr(listening ? 'chat.mic.stop' : 'chat.mic.start'),
              icon: Icon(listening ? Icons.stop_circle_outlined : Icons.mic_none_rounded),
              onPressed: sending ? null : onMic,
            ),
            Expanded(
              child: TextField(
                key: const Key('chat_input'),
                controller: controller,
                minLines: 1,
                maxLines: 4,
                maxLength: StyleChatService.maxText,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: context.tr(listening ? 'chat.listening' : 'chat.hint'),
                  counterText: '',
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            IconButton(
              key: const Key('chat_send'),
              tooltip: context.tr('chat.send'),
              icon: sending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send_rounded),
              onPressed: sending ? null : onSend,
            ),
          ],
        ),
      ),
    );
  }
}
