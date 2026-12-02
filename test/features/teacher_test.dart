import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/teacher/class_select_screen.dart';
import 'package:wordmate/features/teacher/teacher_models.dart';
import 'package:wordmate/features/teacher/teacher_screens.dart';
import 'package:wordmate/features/teacher/teacher_shell.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

ClassDashboardActions _actions({ValueChanged<StudentStat>? onOpen}) => ClassDashboardActions(
      onClassChanged: (_) {},
      onPeriodChanged: (_) {},
      onCreateBattle: () {},
      onOpenStudent: onOpen ?? (_) {},
      onSettings: () {},
      onNotifications: () {},
    );

void main() {
  testWidgets('ClassSelectScreen은 고른 반 수를 버튼에 보여 주고 저장한다', (tester) async {
    Set<String>? saved;
    await tester.pumpWidget(_app(ClassSelectScreen(
      state: const ViewState.data(ClassSelectData(teacherName: '김선주', classes: [
        SchoolClass(id: '13', label: '1학년 3반'),
        SchoolClass(id: '22', label: '2학년 2반'),
      ])),
      onSave: (s) => saved = s,
    )));
    expect(find.text('반을 선택해 주세요'), findsOneWidget);
    await tester.tap(find.text('1학년 3반'));
    await tester.pump();
    await tester.tap(find.text('1개 반 저장'));
    expect(saved, {'13'});
    await tester.tap(find.text('전체 선택'));
    await tester.pump();
    expect(find.text('2개 반 저장'), findsOneWidget);
  });

  testWidgets('ClassDashboardScreen은 미참여 학생만 거른다', (tester) async {
    StudentStat? opened;
    await tester.pumpWidget(_app(ClassDashboardScreen(
      classes: const ViewState.data([SchoolClass(id: '13', label: '1학년 3반')]),
      selectedClassId: '13',
      period: DashboardPeriod.weekly,
      state: const ViewState.data(ClassDashboardData(
        participation: 50,
        participatedCount: 1,
        studentCount: 2,
        accuracy: 76,
        accuracyDelta: 2,
        wordsPerStudent: 187,
        todayStudied: 1,
        students: [
          StudentStat(userId: 'a', name: '옥물결', studentNo: '1301', participated: true, accuracy: 76, lastStudied: '어제'),
          StudentStat(userId: 'b', name: '안율', studentNo: '1302', participated: false, lastStudied: '10일 전'),
        ],
        dailyParticipation: [72, 64, 60, 81, 77, 41, 0],
        wrongWords: [WrongWordStat(word: 'anticipate', meaning: '예상하다', wrongRate: 61)],
      )),
      actions: _actions(onOpen: (s) => opened = s),
    )));
    expect(find.text('옥물결'), findsOneWidget);
    await tester.tap(find.text('미참여').first);
    await tester.pump();
    expect(find.text('옥물결'), findsNothing);
    await tester.tap(find.text('안율'));
    expect(opened?.userId, 'b');
  });

  testWidgets('기록 없는 학생 시트는 안내 문구를 보여 준다', (tester) async {
    await tester.pumpWidget(_app(Scaffold(
      body: StudentDetailSheet(student: const StudentDetail(name: '옥물결', subtitle: '1302', hasRecord: false), onClose: () {}),
    )));
    expect(find.text('이번 주 학습 기록이 없어요.'), findsOneWidget);
  });

  testWidgets('TeacherShell은 학급 탭으로 옮긴다', (tester) async {
    await tester.pumpWidget(_app(TeacherShell(tabs: {
      for (final t in TeacherTab.values) t: (_) => Text('tab-${t.name}'),
    })));
    expect(find.text('tab-home'), findsOneWidget);
    await tester.tap(find.text('학급'));
    await tester.pump();
    expect(find.text('tab-classroom'), findsOneWidget);
  });
}
