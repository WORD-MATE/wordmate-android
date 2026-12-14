import '../../api/json_reader.dart';

/// 사용자 역할.
enum UserRole { student, teacher }

/// `GET /users/me`에서 화면 이동에 필요한 부분.
///
/// 프로필·레벨 등 나머지 값은 마이페이지를 연결할 때 더한다.
class Me {
  const Me({
    required this.userId,
    required this.name,
    required this.role,
    required this.isAdmin,
    required this.teacherClassIds,
  });

  factory Me.fromJson(Object? json) {
    final map = JsonReader.map(json, 'Me');
    return Me(
      userId: JsonReader.string(map, 'userId'),
      name: JsonReader.string(map, 'name'),
      role: JsonReader.enumValue(map, 'role', UserRole.values),
      isAdmin: JsonReader.boolean(map, 'isAdmin'),
      teacherClassIds: [
        for (final item in JsonReader.list(map, 'teacherClasses'))
          JsonReader.string(JsonReader.map(item, 'ClassSummary'), 'classId'),
      ],
    );
  }

  final String userId;
  final String name;
  final UserRole role;
  final bool isAdmin;

  /// 교사가 담당하는 반. 학생은 비어 있다.
  final List<String> teacherClassIds;

  bool get isTeacher => role == UserRole.teacher;
}
