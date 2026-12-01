import 'package:flutter/rendering.dart';

import 'colors.dart';

/// Figma "그라데이션 01~06".
///
/// 정지점 위치와 방향은 디자인 시스템 페이지의 시안 캡처에서 픽셀을 재서 맞췄다.
/// 01·02·06은 시안에서 경계가 흐려지지 않고 딱 끊기므로 같은 위치에 정지점 두 개를 둔다.
abstract final class AppGradients {
  static const _clear = Color(0x00000000);

  /// 01 · 세로 60~80% 구간만 칠한 연두 띠.
  static const limeBand = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_clear, Palette.lime01, Palette.lime01, _clear],
    stops: [0.6, 0.6, 0.8, 0.8],
  );

  /// 02 · 세로 60%부터 아래를 연두로 칠한다.
  static const limeFadeIn = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_clear, Palette.lime01],
    stops: [0.6, 0.6],
  );

  /// 03 · 연두 → 민트. 히어로 카드 배경.
  ///
  /// Figma 핸들 (0, 0.27) → (1, 0.73). Figma처럼 상자 비율이 달라져도 같은 모양이 되도록
  /// [FigmaGradientHandles]로 그린다.
  static const hero = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Palette.lime01, Color(0xFF5EE6C4)],
    transform: FigmaGradientHandles(Offset(0, 0.27), Offset(1, 0.73)),
  );

  /// 04 · 투명 → 흰색 65%. 흰 배경 시안이라 정지점은 확인하지 못했다.
  static const whiteVeil = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_clear, Color(0xA6FFFFFF)],
  );

  /// 05 · 투명 → 흰색. 스크롤 끝 페이드. 흰 배경 시안이라 정지점은 확인하지 못했다.
  static const whiteFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00FFFFFF), Palette.gray01],
  );

  /// 06 · 세로 60%부터 아래를 밝은 연두 45%로 칠한다.
  static const limeGlow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_clear, Color(0x73C8F04B)],
    stops: [0.6, 0.6],
  );
}

/// Figma 그라데이션 핸들(상자 기준 0~1 좌표)을 그대로 쓰기 위한 변환.
///
/// Flutter의 [LinearGradient]는 화면 픽셀 기준으로 수직선을 긋기 때문에 상자가 길쭉하면
/// 방향이 Figma와 달라진다. Figma는 상자를 0~1로 정규화한 공간에서 그라데이션을 정의하므로,
/// 이 변환과 함께 `begin: Alignment.centerLeft, end: Alignment.centerRight`를 쓰면
/// 어떤 크기의 상자에서도 Figma와 같은 결과가 나온다.
class FigmaGradientHandles extends GradientTransform {
  const FigmaGradientHandles(this.start, this.end);

  /// 색 정지점 0의 위치. (0, 0)은 왼쪽 위, (1, 1)은 오른쪽 아래.
  final Offset start;

  /// 색 정지점 1의 위치.
  final Offset end;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final d = end - start;
    final len2 = d.distanceSquared;
    assert(len2 > 0, 'FigmaGradientHandles: 시작점과 끝점이 같으면 방향을 정할 수 없다');
    if (len2 == 0 || bounds.isEmpty) return null;

    // 화면 좌표 p를, centerLeft→centerRight 그라데이션에서 같은 색이 나오는 x' 로 보낸다.
    //   t  = ((p - 상자 좌상단) / 상자 크기 - start) · d / |d|²
    //   x' = left + width · t
    // 색은 x' 에만 달려 있으므로 y' 는 행렬이 역행렬을 갖게만 고른다.
    //   y' = -b·x + a·y  →  행렬식 a² + b² > 0 (세로 핸들처럼 a = 0 이어도 성립)
    final a = d.dx / len2;
    final b = d.dy * bounds.width / (bounds.height * len2);
    final c = bounds.left - a * bounds.left - b * bounds.top - bounds.width * (start.dx * d.dx + start.dy * d.dy) / len2;
    final toGradient = Matrix4.identity()
      ..setEntry(0, 0, a)
      ..setEntry(0, 1, b)
      ..setEntry(0, 3, c)
      ..setEntry(1, 0, -b)
      ..setEntry(1, 1, a);
    return Matrix4.inverted(toGradient);
  }
}
