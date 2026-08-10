import 'dart:io';

import 'package:dayforge/l10n/app_localizations_en.dart';
import 'package:dayforge/l10n/app_localizations_fr.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses Dayforge as the localized product name', () {
    expect(AppLocalizationsEn().appName, 'Dayforge');
    expect(AppLocalizationsFr().appName, 'Dayforge');
  });

  test('uses the Dayforge package and platform identity contracts', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final androidBuild = File(
      'android/app/build.gradle.kts',
    ).readAsStringSync();
    final androidManifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final iosProject = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    final iosInfo = File('ios/Runner/Info.plist').readAsStringSync();
    final widgetInfo = File('ios/DayforgeWidget/Info.plist').readAsStringSync();
    final runnerEntitlements = File(
      'ios/Runner/Runner.entitlements',
    ).readAsStringSync();
    final widgetEntitlements = File(
      'ios/DayforgeWidget/DayforgeWidget.entitlements',
    ).readAsStringSync();

    expect(pubspec, contains('name: dayforge'));
    expect(androidBuild, contains('applicationId = "app.dayforge.app"'));
    expect(androidManifest, contains('android:label="Dayforge"'));
    expect(androidManifest, contains('android:scheme="dayforge"'));
    expect(
      iosProject,
      contains('PRODUCT_BUNDLE_IDENTIFIER = app.dayforge.app;'),
    );
    expect(iosInfo, contains('<string>Dayforge</string>'));
    expect(iosInfo, contains('<string>dayforge</string>'));
    expect(widgetInfo, contains('<key>CFBundleExecutable</key>'));
    expect(widgetInfo, contains(r'<string>$(EXECUTABLE_NAME)</string>'));
    expect(runnerEntitlements, contains('group.app.dayforge.app'));
    expect(widgetEntitlements, contains('group.app.dayforge.app'));
  });

  test('does not retain the previous public identity', () {
    const paths = [
      'pubspec.yaml',
      'android/app/build.gradle.kts',
      'android/app/src/main/AndroidManifest.xml',
      'ios/Runner.xcodeproj/project.pbxproj',
      'ios/Runner/Info.plist',
      'ios/Runner/Runner.entitlements',
      'ios/Runner/AppDelegate.swift',
    ];

    for (final path in paths) {
      final contents = File(path).readAsStringSync().toLowerCase();
      expect(contents, isNot(contains('habitquest')), reason: path);
      expect(contents, isNot(contains('com.habitquest')), reason: path);
      expect(contents, isNot(contains('com.dayforge.app')), reason: path);
    }
  });
}
