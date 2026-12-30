import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seniorsync/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SeniorSync renders sign-in, enters demo mode, and navigates tabs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    expect(find.text('SeniorSync'), findsOneWidget);
    final demoBtn = find.text('Try Offline Demo Mode');
    expect(demoBtn, findsOneWidget);

    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Meds'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Adherence'), findsOneWidget);

    await tester.tap(find.text('Vitals'));
    await tester.pumpAndSettle();
    expect(find.text('Health Vitals'), findsOneWidget);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming'), findsOneWidget);

    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    expect(find.text('Care Circle'), findsOneWidget);
  });

  testWidgets('SeniorSync adapts cleanly to compact Android phone (320dp)',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    final demoBtn = find.text('Try Offline Demo Mode');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('SeniorSync switches to NavigationRail on Android tablet',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    final demoBtn = find.text('Try Offline Demo Mode');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Emergency SOS'), findsOneWidget);
  });

  testWidgets('SeniorSync navigates between Login and Registration screens',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsWidgets);
    final createBtn = find.text('Create New Account');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(find.text('Join SeniorSync'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('SeniorSync'), findsOneWidget);
  });
}
