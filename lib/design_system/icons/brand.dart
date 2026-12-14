import 'package:flutter/widgets.dart';

import '../tokens/colors.dart';
import '../tokens/typography.dart';

/// Figma "Wordmate/Brand/Lockup" — 홈 상단 바 왼쪽의 `wordmate` 워드마크.
///
/// Figma 파일은 내보내기가 막혀 있어 로고 벡터 대신 Pretendard ExtraBold 글자로 그린다.
/// 원본 SVG를 받으면 이 위젯 안쪽만 바꾸면 된다.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.height = 26, this.color = AppColors.textPrimary});

  /// 워드마크 높이. Figma 심볼 높이(26px)가 기본.
  final double height;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'WORD MATE',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: FittedBox(
          fit: BoxFit.fitHeight,
          child: Text(
            'wordmate',
            style: AppText.title22.extraBold.copyWith(color: color, height: 1, letterSpacing: -0.66),
          ),
        ),
      ),
    );
  }
}
