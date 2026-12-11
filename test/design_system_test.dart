import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/core/widgets/app_button.dart';
import 'package:mobile_app/core/widgets/app_card.dart';
import 'package:mobile_app/core/widgets/app_modal.dart';
import 'package:mobile_app/core/widgets/app_navigation.dart';
import 'package:mobile_app/core/widgets/app_text_field.dart';

void main() {
  test('theme exposes the Wassalni light palette and display font', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.colorScheme.primary, AppColors.primary);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.background);
    expect(
      AppTheme.light.textTheme.headlineLarge?.fontFamily,
      'BricolageGrotesque',
    );
    expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'DMSans');
  });

  testWidgets('button and card render with the shared theme', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: AppCard(
              child: AppButton(
                label: 'Find a ride',
                icon: AppIcons.search,
                onPressed: () => pressed = true,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Find a ride'));
    await tester.pumpAndSettle();

    expect(pressed, isTrue);
    expect(find.byType(AppCard), findsOneWidget);
  });

  testWidgets('text field displays its label and accepts input', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AppTextField(
              controller: controller,
              label: 'Departure',
              hintText: 'City',
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Tunis');

    expect(find.text('DEPARTURE'), findsOneWidget);
    expect(controller.text, 'Tunis');
  });

  testWidgets('bottom navigation reports the selected destination', (
    tester,
  ) async {
    String? selected;
    const items = [
      AppNavigationItem(
        id: 'home',
        label: 'Home',
        shortLabel: 'Home',
        icon: AppIcons.home,
      ),
      AppNavigationItem(
        id: 'publish',
        label: 'Publish a ride',
        shortLabel: 'Publish',
        icon: AppIcons.publish,
        emphasized: true,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: AppBottomNavigationBar(
            items: items,
            selectedId: 'home',
            onSelected: (id) => selected = id,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Publish a ride'));

    expect(selected, 'publish');
  });

  testWidgets('navigation shell adapts across mobile and desktop widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const items = [
      AppNavigationItem(
        id: 'home',
        label: 'Home',
        shortLabel: 'Home',
        icon: AppIcons.home,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AppNavigationShell(
          items: items,
          selectedId: 'home',
          onSelected: (_) {},
          child: const Center(child: Text('Content')),
        ),
      ),
    );

    expect(find.byType(AppBottomNavigationBar), findsOneWidget);
    expect(find.byType(AppSideNavigation), findsNothing);

    tester.view.physicalSize = const Size(900, 844);
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigationBar), findsNothing);
    expect(
      tester.widget<AppSideNavigation>(find.byType(AppSideNavigation)).expanded,
      isFalse,
    );

    tester.view.physicalSize = const Size(1200, 844);
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppSideNavigation>(find.byType(AppSideNavigation)).expanded,
      isTrue,
    );
  });

  testWidgets('modal uses a dialog on wide screens and a sheet on phones', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Widget harness() => MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showAppModal<void>(
                context: context,
                title: 'Modal title',
                builder: (_) => const Text('Modal body'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(harness());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppModal>(find.byType(AppModal)).isBottomSheet,
      isFalse,
    );

    Navigator.of(tester.element(find.byType(AppModal))).pop();
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(harness());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppModal>(find.byType(AppModal)).isBottomSheet,
      isTrue,
    );
  });
}
