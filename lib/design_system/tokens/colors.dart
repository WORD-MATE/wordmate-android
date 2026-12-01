import 'package:flutter/painting.dart';

/// Figma "Wordmate / 01 · Color" — 색상 계열별 팔레트.
///
/// 이름과 값은 Figma 변수와 1:1로 맞춘다. 화면 코드에서는 가능하면
/// [AppColors]의 역할별 색상을 쓰고, 팔레트는 역할이 없는 경우에만 쓴다.
abstract final class Palette {
  // 회색 · Gray
  static const gray01 = Color(0xFFFFFFFF);
  static const gray02 = Color(0xFFF8F9FA);
  static const gray03 = Color(0xFFEFF1F3);
  static const gray04 = Color(0xFFE8E9EA);
  static const gray05 = Color(0xFFE6E8EB);
  static const gray06 = Color(0xFFE5E7EA);
  static const gray07 = Color(0xFFE5E5E5);
  static const gray08 = Color(0xFFDFE3E6);
  static const gray09 = Color(0xFFCFD4D9);
  static const gray10 = Color(0xFFD1D3D6);
  static const gray11 = Color(0xFFC4C9CF);
  static const gray12 = Color(0xFF737A83);
  static const gray13 = Color(0xFF6F7477);
  static const gray14 = Color(0xFF5B626C);
  static const gray15 = Color(0xFF4E5968);
  static const gray16 = Color(0xFF3D3D3D);
  static const gray17 = Color(0xFF121417);
  static const gray18 = Color(0xFF0B0C0E);
  static const gray19 = Color(0xFF0A0C0E);
  static const gray20 = Color(0xFF000000);

  // 연두 · Lime
  static const lime01 = Color(0xFFB6E02A);
  static const lime02 = Color(0xFF96C814);

  // 노랑 · Yellow
  static const yellow01 = Color(0xFFFFCD58);
  static const yellow02 = Color(0xFFFFBF00);
  static const yellow03 = Color(0xFFC99000);

  // 주황 · Orange
  static const orange01 = Color(0xFFFFDFAF);
  static const orange02 = Color(0xFFFFB331);
  static const orange03 = Color(0xFFFFB131);
  static const orange04 = Color(0xFFFFA515);
  static const orange05 = Color(0xFFFA8700);
  static const orange06 = Color(0xFFFF8000);
  static const orange07 = Color(0xFFD48500);

  // 빨강 · Red
  static const red01 = Color(0xFFFF8A7A);
  static const red02 = Color(0xFFEF4452);
  static const red03 = Color(0xFFF03E3E);
  static const red04 = Color(0xFFC13D2C);
  static const red05 = Color(0xFFD01F26);
  static const red06 = Color(0xFFA41926);

  // 파랑 · Blue
  static const blue01 = Color(0xFF3182F6);
  static const blue02 = Color(0xFF3181F5);
  static const blue03 = Color(0xFF3180F3);
  static const blue04 = Color(0xFF007FF9);
  static const blue05 = Color(0xFF1F66E0);
  static const blue06 = Color(0xFF243D55);

  // 청록 · Teal
  static const teal01 = Color(0xFF00C9C7);
  static const teal02 = Color(0xFF30B4B4);
  static const teal03 = Color(0xFF109393);
}

/// Figma "반투명 색상" — 이름의 `aNN`은 불투명도(%)를 뜻한다.
abstract final class PaletteAlpha {
  static final gray01A90 = Palette.gray01.withValues(alpha: 0.90);
  static final gray01A60 = Palette.gray01.withValues(alpha: 0.60);
  static final gray01A50 = Palette.gray01.withValues(alpha: 0.50);
  static final gray01A35 = Palette.gray01.withValues(alpha: 0.35);
  static final gray02A50 = Palette.gray02.withValues(alpha: 0.50);
  static final gray14A60 = Palette.gray14.withValues(alpha: 0.60);
  static final gray17A3_5 = Palette.gray17.withValues(alpha: 0.035);
  static final gray17A7 = Palette.gray17.withValues(alpha: 0.07);
  static final gray17A60 = Palette.gray17.withValues(alpha: 0.60);
  static final gray18A8 = Palette.gray18.withValues(alpha: 0.08);
  static final gray18A40 = Palette.gray18.withValues(alpha: 0.40);
  static final gray18A65 = Palette.gray18.withValues(alpha: 0.65);
  static final lime02A18 = Palette.lime02.withValues(alpha: 0.18);
  static final red01A18 = Palette.red01.withValues(alpha: 0.18);
}

/// Figma "역할별 색상" — 화면 코드에서 기본으로 쓰는 색상.
abstract final class AppColors {
  // 배경
  static const background = Palette.gray01; // 기본배경
  static const surface = Palette.gray02; // 카드배경
  static const surfaceSubtle = Palette.gray03; // 보조배경
  static const surfaceDisabled = Palette.gray05; // 비활성배경

  // 테두리
  static const border = Palette.gray06; // 기본테두리
  static const borderInput = Palette.gray11; // 입력테두리

  // 문자
  static const textPrimary = Palette.gray17; // 기본문자
  static const textSecondary = Palette.gray14; // 보조문자
  static const textTertiary = Palette.gray12; // 흐린문자
  static const onPrimary = Palette.gray18; // 강조색위문자

  // 기타
  static const overlay = Palette.gray19; // 오버레이
  static const primary = Palette.lime01; // 대표색
  static const favorite = Palette.yellow03; // 즐겨찾기
  static const learning = Palette.orange07; // 학습중
  static const notification = Palette.red03; // 알림
  static const error = Palette.red04; // 오류
  static const info = Palette.blue05; // 안내
}

/// Figma "그라데이션 01~06"의 색 정지점.
///
/// 보기 전용 권한으로는 정지점 위치와 각도를 확인할 수 없어 균등 배치로 두었다.
/// 컴포넌트에 적용할 때 시안과 비교해 맞춘다.
abstract final class AppGradients {
  static const _clear = Color(0x00000000);

  /// 01 · 양 끝이 투명한 연두 띠.
  static const limeBand = LinearGradient(
    colors: [_clear, Palette.lime01, Palette.lime01, _clear],
  );

  /// 02 · 투명 → 연두.
  static const limeFadeIn = LinearGradient(colors: [_clear, Palette.lime01]);

  /// 03 · 연두 → 민트. 히어로 카드 배경.
  static const hero = LinearGradient(
    colors: [Palette.lime01, Color(0xFF5EE6C4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 04 · 투명 → 흰색 65%.
  static const whiteVeil = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_clear, Color(0xA6FFFFFF)],
  );

  /// 05 · 투명 → 흰색. 스크롤 끝 페이드.
  static const whiteFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00FFFFFF), Palette.gray01],
  );

  /// 06 · 투명 → 밝은 연두 45%.
  static const limeGlow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_clear, Color(0x73C8F04B)],
  );
}
