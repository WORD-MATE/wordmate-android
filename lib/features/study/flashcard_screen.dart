import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'study_models.dart';

/// Figma App-학생 `플래시 카드`.
///
/// 카드를 누르면 뒤집혀 뜻과 예문이 보인다. `몰라요` · `알아요`로 다음 카드로 넘어간다.
class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.card,
    required this.onClose,
    required this.onKnown,
    required this.onUnknown,
    this.onSpeak,
    this.onRetry,
  });

  final ViewState<Flashcard> card;
  final VoidCallback onClose;
  final VoidCallback onKnown;
  final VoidCallback onUnknown;
  final VoidCallback? onSpeak;
  final VoidCallback? onRetry;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  bool _flipped = false;

  @override
  void didUpdateWidget(FlashcardScreen old) {
    super.didUpdateWidget(old);
    if (old.card.dataOrNull?.number != widget.card.dataOrNull?.number) _flipped = false;
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card.dataOrNull;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onClose();
      },
      child: Scaffold(
        appBar: AppStudyProgressBar(current: card?.number ?? 0, total: card?.total ?? 0, onClose: widget.onClose),
        body: ViewStateBuilder<Flashcard>(
          state: widget.card,
          onRetry: widget.onRetry,
          builder: (context, card) => Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(card.contextLabel, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                Align(
                  alignment: Alignment.centerRight,
                  child: widget.onSpeak == null
                      ? Gap.h(AppSpacing.s40)
                      : AppIconButton(icon: AppIcons.volume, tooltip: '발음 듣기', onPressed: widget.onSpeak),
                ),
                Flexible(
                  child: AspectRatio(
                    aspectRatio: 1.1,
                    child: Semantics(
                      button: true,
                      label: _flipped ? '앞면 보기' : '뒤집기',
                      child: Material(
                        color: AppColors.surface,
                        borderRadius: AppRadius.all(AppRadius.r8),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => _flipped = !_flipped),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: _flipped
                                ? _Back(key: const ValueKey('back'), card: card)
                                : _Front(key: const ValueKey('front'), card: card),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: card == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s12),
                  child: AppKnowButtons(onUnknown: widget.onUnknown, onKnown: widget.onKnown),
                ),
              ),
      ),
    );
  }
}

class _Front extends StatelessWidget {
  const _Front({super.key, required this.card});

  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s8,
          children: [
            Text(card.frontLabel, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            Text(card.front, textAlign: TextAlign.center, style: AppText.heading32),
            Text('눌러서 뒤집기', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({super.key, required this.card});

  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s8,
          children: [
            Text(card.front, style: AppText.body15.copyWith(color: AppColors.textSecondary)),
            Text(card.back, textAlign: TextAlign.center, style: AppText.heading24),
            if (card.example != null)
              Text(
                card.example!,
                textAlign: TextAlign.center,
                style: AppText.body13.copyWith(color: AppColors.textTertiary),
              ),
          ],
        ),
      ),
    );
  }
}
