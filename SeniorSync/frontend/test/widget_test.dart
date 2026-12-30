import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seniorsync/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TimeoutHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _TimeoutHttpClient();
  }
}

class _TimeoutHttpClient implements HttpClient {
  @override
  Duration? connectionTimeout;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) {
    throw TimeoutException('Simulated timeout after 0:00:08.000000');
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('User login redirects to user dashboard and navigates all 5 tabs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    expect(find.text('SeniorSync'), findsOneWidget);
    final demoUserBtn = find.text('Demo User');
    await tester.ensureVisible(demoUserBtn);
    await tester.tap(demoUserBtn);
    await tester.pumpAndSettle();

    // User sees personal dashboard with shortcuts, reminders, announcements & events
    expect(find.text('Quick Shortcuts'), findsOneWidget);
    expect(find.text('Calendar'), findsWidgets);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.text('Admin Console'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);

    // Tap Attendance shortcut and verify Attendance History screen opens
    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    expect(find.text('Attendance History'), findsOneWidget);
    expect(find.text('Attendance Rate'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tap Notifications bell and verify Notifications screen opens
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tap Profile shortcut, view profile, edit name & save
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Margaret L. Chen',
    );
    final saveBtn = find.text('Save Changes');
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.ensureVisible(saveBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(find.text('Margaret L. Chen'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Meds'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Adherence'), findsOneWidget);

    await tester.tap(find.text('Vitals'));
    await tester.pumpAndSettle();
    expect(find.text('Health Vitals'), findsOneWidget);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Published Community Events'), findsOneWidget);
    expect(find.text('Annual Cardiac Checkup Camp'), findsOneWidget);

    // Open Event Details & verify RSVP + Venue / Maps
    await tester.tap(find.text('Annual Cardiac Checkup Camp').first);
    await tester.pumpAndSettle();
    expect(find.text('Event Details'), findsOneWidget);
    expect(find.text('Going'), findsWidgets);
    expect(find.text('Maybe'), findsWidgets);
    expect(find.text('Not Going'), findsWidgets);
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Open in Maps'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Upcoming'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Upcoming'), findsOneWidget);

    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    expect(find.text('Care Circle'), findsOneWidget);
  });

  testWidgets('Admin login redirects to separate Admin Console navigation',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    final demoAdminBtn = find.text('Demo Admin');
    await tester.ensureVisible(demoAdminBtn);
    await tester.tap(demoAdminBtn);
    await tester.pumpAndSettle();

    // Admin sees Admin Console with stats, shortcuts, recent registrations & upcoming events
    expect(find.text('Admin Console'), findsOneWidget);
    expect(find.text('Total Members'), findsOneWidget);
    expect(find.text('Total Events'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Manage Events'), findsOneWidget);
    expect(find.text('Manage Members'), findsOneWidget);
    expect(find.text('Venues'), findsOneWidget);
    expect(find.text('Announcements'), findsOneWidget);
    expect(find.text('Attendance Reports'), findsOneWidget);
    expect(find.text('Recent Registrations'), findsOneWidget);

    // Open Venues management
    await tester.tap(find.text('Venues'));
    await tester.pumpAndSettle();
    expect(find.text('Venue Management'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Announcements management
    await tester.tap(find.text('Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Search announcements'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Attendance Reports
    await tester.tap(find.text('Attendance Reports'));
    await tester.pumpAndSettle();
    expect(find.text('By Event'), findsOneWidget);
    expect(find.text('By Member'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Upcoming Events'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Upcoming Events'), findsOneWidget);
    expect(find.text('Emergency SOS'), findsNothing);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Event Management'), findsOneWidget);
    expect(find.text('New Event'), findsOneWidget);
    await tester.tap(find.text('New Event'));
    await tester.pumpAndSettle();
    expect(find.text('Create New Event'), findsOneWidget);
    expect(find.text('Event Title'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Venue'), findsOneWidget);
    expect(find.text('Capacity'), findsOneWidget);
    expect(find.text('Event Image URL (optional)'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20)); // dismiss modal sheet
    await tester.pumpAndSettle();

    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    expect(find.text('User Management'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('System Alerts'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Settings'), findsOneWidget);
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

    final demoBtn = find.text('Demo User');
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

    final demoBtn = find.text('Demo Admin');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Admin Console'), findsOneWidget);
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

  testWidgets('Create Account falls back cleanly to offline account when server times out',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prevOverrides = HttpOverrides.current;
    HttpOverrides.global = _TimeoutHttpOverrides();
    addTearDown(() => HttpOverrides.global = prevOverrides);

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    final createBtn = find.text('Create New Account');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Grace Miller',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'grace@seniorsync.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'GraceSync2026!',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'GraceSync2026!',
    );

    final submitBtn = find.widgetWithText(ElevatedButton, 'Create Account');
    await tester.drag(
        find.byType(SingleChildScrollView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // User lands immediately on their personalized dashboard (no TimeoutException error!)
    expect(find.text('Quick Shortcuts'), findsOneWidget);
    expect(find.textContaining('Grace'), findsWidgets);

    // Dismiss the offline-mode notice SnackBar before tapping Sign Out
    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'grace@seniorsync.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'GraceSync2026!',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Quick Shortcuts'), findsOneWidget);
    expect(find.textContaining('Grace'), findsWidgets);
  });

  testWidgets('Form login works for both Admin and User credentials offline',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prevOverrides = HttpOverrides.current;
    HttpOverrides.global = _TimeoutHttpOverrides();
    addTearDown(() => HttpOverrides.global = prevOverrides);

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    // 1. Admin form login -> Admin Console -> Sign Out
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'admin@seniorsync.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'AdminSync2026!',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Console'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsWidgets);

    // 2. User form login -> User Dashboard
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'user@seniorsync.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'SeniorSync2026!',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Quick Shortcuts'), findsOneWidget);
    expect(find.text('Admin Console'), findsNothing);
  });

  testWidgets('Admin Attendance Reports segments and Member filters work',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeniorSyncApp(skipAutoInit: true));
    await tester.pumpAndSettle();

    final demoAdminBtn = find.text('Demo Admin');
    await tester.ensureVisible(demoAdminBtn);
    await tester.tap(demoAdminBtn);
    await tester.pumpAndSettle();

    // Check all 3 Attendance Report segments
    await tester.tap(find.text('Attendance Reports'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('By Member'));
    await tester.pumpAndSettle();
    expect(find.text('Margaret Chen'), findsWidgets);
    await tester.tap(find.text('Records'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Check Member filters + Edit Profile sheet
    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admins'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Eleanor'), findsWidgets);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin Eleanor').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Member'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });
}
