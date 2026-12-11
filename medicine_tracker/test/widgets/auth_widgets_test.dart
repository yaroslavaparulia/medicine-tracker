import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_tracker/widgets/auth_email_field.dart';
import 'package:medicine_tracker/widgets/auth_error_text.dart';
import 'package:medicine_tracker/widgets/loading_filled_button.dart';

Widget _host(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void main() {
  group('AuthErrorText', () {
    testWidgets('не показує текст, якщо повідомлення відсутнє', (tester) async {
      await tester.pumpWidget(_host(const AuthErrorText(null)));

      expect(find.byType(Text), findsNothing);
    });

    testWidgets('показує передане повідомлення', (tester) async {
      await tester.pumpWidget(_host(const AuthErrorText('Помилка')));

      expect(find.text('Помилка'), findsOneWidget);
    });
  });

  group('LoadingFilledButton', () {
    testWidgets('блокується та показує індикатор під час завантаження',
        (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _host(
          LoadingFilledButton(
            label: 'Увійти',
            isLoading: true,
            onPressed: () => pressed++,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(pressed, 0);
    });

    testWidgets('показує підпис і реагує на натискання після завершення',
        (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _host(
          LoadingFilledButton(
            label: 'Увійти',
            isLoading: false,
            onPressed: () => pressed++,
          ),
        ),
      );

      expect(find.text('Увійти'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.byType(FilledButton));
      expect(pressed, 1);
    });
  });

  group('AuthEmailField', () {
    testWidgets('валідує некоректну адресу', (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _host(
          Form(
            key: formKey,
            child: Column(
              children: [
                AuthEmailField(controller: controller),
                FilledButton(
                  onPressed: () => formKey.currentState!.validate(),
                  child: const Text('Перевірити'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'anna.example.com');
      await tester.tap(find.text('Перевірити'));
      await tester.pump();

      expect(find.text('Некоректна адреса електронної пошти'), findsOneWidget);
    });
  });
}
