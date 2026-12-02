import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'battle_models.dart';

/// Figma App-학생 `만들기` · `만들기 - 대결 설정`.
///
/// 단어팩(눌러서 바꾸기) · 문제 방식 · 문항 수 · 문항당 시간 · 최대 인원 → `방 만들기`.
class BattleCreateScreen extends StatefulWidget {
  const BattleCreateScreen({
    super.key,
    required this.onBack,
    required this.onPickPack,
    required this.onCreate,
    this.pack,
    this.creating = false,
  });

  /// 고른 단어팩. 없으면 `단어팩 고르기` 안내.
  final BattlePackChoice? pack;
  final VoidCallback onBack;
  final VoidCallback onPickPack;
  final ValueChanged<BattleRoomSettings> onCreate;
  final bool creating;

  @override
  State<BattleCreateScreen> createState() => _BattleCreateScreenState();
}

class _BattleCreateScreenState extends State<BattleCreateScreen> {
  static const _counts = [10, 20, 30];
  static const _seconds = [5, 10, 15];
  static const _minPlayers = 2, _maxPlayers = 30;

  BattleQuestionType _type = BattleQuestionType.koToEn;
  int _count = _counts.first;
  int _sec = 10;
  double _players = 8;

  @override
  Widget build(BuildContext context) {
    final pack = widget.pack;
    return Scaffold(
      appBar: AppTopBar.back(title: '대결방 만들기', onBack: widget.onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
        children: [
          AppPackOption(
            title: pack?.title ?? '단어팩 고르기',
            subtitle: pack?.subtitle ?? '단어 10개 이상인 단어팩만 고를 수 있어요',
            selected: pack != null,
            onTap: widget.onPickPack,
          ),
          Gap.h(AppSpacing.s20),
          _Field(
            label: '문제 방식',
            child: _Seg<BattleQuestionType>(
              values: BattleQuestionType.values,
              selected: _type,
              label: (t) => t.label,
              onChanged: (t) => setState(() => _type = t),
            ),
          ),
          _Field(
            label: '문항 수',
            child: _Seg<int>(values: _counts, selected: _count, label: (c) => '$c문항', onChanged: (c) => setState(() => _count = c)),
          ),
          _Field(
            label: '문항당 시간',
            child: _Seg<int>(values: _seconds, selected: _sec, label: (s) => '$s초', onChanged: (s) => setState(() => _sec = s)),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('최대 인원', style: AppText.body14.bold),
                          Text('$_minPlayers명부터 $_maxPlayers명까지', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                        ],
                      ),
                    ),
                    Text('${_players.round()}명', style: AppText.title20.extraBold),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.border,
                    thumbColor: AppColors.background,
                    overlayColor: AppColors.primary.withValues(alpha: 0.12),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: _players,
                    min: _minPlayers.toDouble(),
                    max: _maxPlayers.toDouble(),
                    divisions: _maxPlayers - _minPlayers,
                    semanticFormatterCallback: (v) => '${v.round()}명',
                    onChanged: (v) => setState(() => _players = v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomCta(
        children: [
          AppButton(
            label: '방 만들기',
            expanded: true,
            onPressed: pack == null || widget.creating
                ? null
                : () => widget.onCreate(
                    BattleRoomSettings(
                      packId: pack.id,
                      questionType: _type,
                      questionCount: _count,
                      secondsPerQuestion: _sec,
                      maxPlayers: _players.round(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Text(label, style: AppText.body13.bold),
          child,
        ],
      ),
    );
  }
}

class _Seg<T> extends StatelessWidget {
  const _Seg({required this.values, required this.selected, required this.label, required this.onChanged});

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: AppSegmentedTab(
        labels: [for (final v in values) label(v)],
        selectedIndex: values.indexOf(selected),
        onChanged: (i) => onChanged(values[i]),
      ),
    );
  }
}

/// 단어팩 고르기 시트 분류.
enum BattlePackFilter { all, official, mine }

/// Figma App-학생 `다른 단어팩 고르기` 시트. 고른 단어팩을 돌려준다.
///
/// 목록은 [packs]로 받고, 검색어·분류가 바뀌면 [onQueryChanged]로 알린다.
Future<BattlePackChoice?> showBattlePackPicker(
  BuildContext context, {
  required ValueListenable<ViewState<List<BattlePackChoice>>> packs,
  required void Function(BattlePackFilter filter, String query) onQueryChanged,
  String? selectedId,
}) {
  return showAppSheet<BattlePackChoice>(
    context,
    builder: (context) => SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: _PackPicker(packs: packs, onQueryChanged: onQueryChanged, selectedId: selectedId),
    ),
  );
}

class _PackPicker extends StatefulWidget {
  const _PackPicker({required this.packs, required this.onQueryChanged, this.selectedId});

  final ValueListenable<ViewState<List<BattlePackChoice>>> packs;
  final void Function(BattlePackFilter filter, String query) onQueryChanged;
  final String? selectedId;

  @override
  State<_PackPicker> createState() => _PackPickerState();
}

class _PackPickerState extends State<_PackPicker> {
  BattlePackFilter _filter = BattlePackFilter.all;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _notify() => widget.onQueryChanged(_filter, _search.text.trim());

  @override
  Widget build(BuildContext context) {
    const labels = {BattlePackFilter.all: '전체', BattlePackFilter.official: '기본 단어팩', BattlePackFilter.mine: '내 단어팩'};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text('단어팩 고르기', style: AppText.title18)),
        Gap.h(AppSpacing.s12),
        AppSearchInput(controller: _search, hintText: '단어팩 이름으로 검색', onSubmitted: (_) => _notify()),
        Gap.h(AppSpacing.s8),
        AppFilterChipBar(
          children: [
            for (final f in BattlePackFilter.values)
              AppFilterChip(
                label: labels[f]!,
                selected: _filter == f,
                onTap: () {
                  setState(() => _filter = f);
                  _notify();
                },
              ),
          ],
        ),
        Gap.h(AppSpacing.s12),
        Expanded(
          child: ValueListenableBuilder<ViewState<List<BattlePackChoice>>>(
            valueListenable: widget.packs,
            builder: (context, state, _) => ViewStateBuilder<List<BattlePackChoice>>(
              state: state,
              isEmpty: (l) => l.isEmpty,
              empty: const AppEmptyView(title: '고를 수 있는 단어팩이 없어요'),
              builder: (context, list) => ListView.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => Gap.h(AppSpacing.s8),
                itemBuilder: (context, i) => AppPackOption(
                  title: list[i].title,
                  subtitle: list[i].subtitle,
                  selected: list[i].id == widget.selectedId,
                  onTap: () => Navigator.of(context).pop(list[i]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Figma App-학생 `코드 입력` — 6자리 참가 코드.
class JoinCodeScreen extends StatefulWidget {
  const JoinCodeScreen({super.key, required this.onBack, required this.onJoin, this.errorMessage, this.joining = false});

  final VoidCallback onBack;
  final ValueChanged<String> onJoin;

  /// 예: `없는 코드예요`.
  final String? errorMessage;
  final bool joining;

  @override
  State<JoinCodeScreen> createState() => _JoinCodeScreenState();
}

class _JoinCodeScreenState extends State<JoinCodeScreen> {
  static const length = 6;
  final _code = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _code.text;
    return Scaffold(
      appBar: AppTopBar.back(title: '코드로 참가', onBack: widget.onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
        children: [
          Text('참가 코드를 입력하세요', style: AppText.title20),
          Gap.h(AppSpacing.s4),
          Text('친구나 선생님이 알려준 6자리 코드', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
          Gap.h(AppSpacing.s20),
          Stack(
            children: [
              // 실제 입력은 보이지 않는 칸이 받고, 위에 글자 상자를 그린다.
              Opacity(
                opacity: 0,
                child: TextField(
                  controller: _code,
                  focusNode: _focus,
                  autofocus: true,
                  maxLength: length,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                    TextInputFormatter.withFunction((o, n) => n.copyWith(text: n.text.toUpperCase())),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Positioned.fill(
                child: GestureDetector(
                  onTap: _focus.requestFocus,
                  child: Semantics(
                    label: '참가 코드 ${text.split('').join(' ')}',
                    excludeSemantics: true,
                    child: Row(
                      spacing: AppSpacing.s6,
                      children: [
                        for (var i = 0; i < length; i++)
                          Expanded(
                            child: _CodeBox(char: i < text.length ? text[i] : null, active: i == text.length),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (widget.errorMessage != null) ...[
            Gap.h(AppSpacing.s12),
            Text(widget.errorMessage!, style: AppText.caption12.copyWith(color: AppColors.error)),
          ],
        ],
      ),
      bottomNavigationBar: AppBottomCta(
        children: [
          AppButton(label: '참가하기', expanded: true, onPressed: text.length == length && !widget.joining ? () => widget.onJoin(text) : null),
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.char, required this.active});

  final String? char;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.85,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: char == null ? AppColors.surfaceSubtle : AppColors.surface,
          borderRadius: AppRadius.all(AppRadius.r6),
          border: active ? Border.all(color: AppColors.textPrimary, width: 1.5) : null,
        ),
        child: Text(char ?? '', style: AppText.heading24),
      ),
    );
  }
}

/// Figma App-학생 `대기실` · `내가 방장이 아닐때 대기실`.
///
/// 초대 코드(복사·공유)와 방 정보, 참가자 자리. 방장은 참가자를 내보내고 `N명으로 시작하기`,
/// 참가자는 `방장을 기다리는 중`.
class BattleLobbyScreen extends StatelessWidget {
  const BattleLobbyScreen({
    super.key,
    required this.state,
    required this.onLeave,
    required this.onCopyCode,
    required this.onShare,
    required this.onKick,
    required this.onStart,
    this.starting = false,
    this.onRetry,
  });

  final ViewState<BattleLobby> state;
  final VoidCallback onLeave;
  final VoidCallback onCopyCode;
  final VoidCallback onShare;
  final ValueChanged<BattlePlayer> onKick;
  final VoidCallback onStart;
  final bool starting;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final lobby = state.dataOrNull;
    return Scaffold(
      appBar: AppTopBar.back(title: '대기실', onBack: onLeave),
      body: ViewStateBuilder<BattleLobby>(
        state: state,
        onRetry: onRetry,
        builder: (context, l) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
          children: [
            AppInvitePanel(
              code: l.code,
              onCopy: onCopyCode,
              onShare: onShare,
              details: [('단어팩', l.packTitle), ('문제 방식', l.questionTypeLabel), ('문항', l.questionSummary)],
            ),
            Gap.h(AppSpacing.s20),
            Row(
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '참가자 ${l.players.length}', style: AppText.body14.bold),
                      TextSpan(
                        text: ' / ${l.maxPlayers}명',
                        style: AppText.body14.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  l.amHost ? '참가자의 ×를 눌러 내보낼 수 있어요' : '방장이 시작하면 바로 시작돼요',
                  style: AppText.caption11.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
            Gap.h(AppSpacing.s8),
            AppProgressBar(value: l.maxPlayers == 0 ? 0 : l.players.length / l.maxPlayers),
            Gap.h(AppSpacing.s12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.s8,
              crossAxisSpacing: AppSpacing.s8,
              childAspectRatio: 1.3,
              children: [
                for (final p in l.players)
                  AppBattleSeat(
                    name: p.name,
                    subtitle: p.subtitle,
                    isMe: p.isMe,
                    isHost: p.isHost,
                    onKick: l.amHost && !p.isMe ? () => onKick(p) : null,
                  ),
                for (var i = l.players.length; i < l.maxPlayers && i < l.players.length + 2; i++) const AppBattleSeat(),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: lobby == null
          ? null
          : lobby.amHost
          ? AppBottomCta(
              children: [
                AppButton(
                  label: '${lobby.players.length}명으로 시작하기',
                  expanded: true,
                  onPressed: lobby.players.length < 2 || starting ? null : onStart,
                ),
              ],
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.s6,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    ),
                    Text('방장을 기다리는 중', style: AppText.body13.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
    );
  }
}

/// 대기실 나가기 확인. 나가면 true.
Future<bool> showLeaveLobbySheet(BuildContext context, {required bool amHost}) {
  return showAppConfirmSheet(
    context,
    title: '대기실에서 나갈까요?',
    message: amHost ? '방장이 나가면 다음 참가자가 방장이 돼요.' : '나가도 코드로 다시 들어올 수 있어요.',
    confirmLabel: '나가기',
    cancelLabel: '머무르기',
  );
}
