import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'reactive_form_consumer_testing_widget.dart';

void main() {
  group('ReactiveFormConsumer Tests', () {
    testWidgets('Submit Button is enabled if form is valid', (
      WidgetTester tester,
    ) async {
      // Given: a valid form
      final form = FormGroup({
        'name': FormControl<String>(
          value: 'Reactive Forms',
          validators: [Validators.required],
        ),
      });

      // And: a widget bind to the form
      await tester.pumpWidget(ReactiveFormConsumerTestingWidget(form: form));

      // Expect: submit button is enabled
      final submitButton = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(submitButton.enabled, true);
    });

    testWidgets('Submit Button is disabled if form is invalid', (
      WidgetTester tester,
    ) async {
      // Given: an invalid form
      final form = FormGroup({
        'name': FormControl<String>(validators: [Validators.required]),
      });

      // And: a widget bind to the form
      await tester.pumpWidget(ReactiveFormConsumerTestingWidget(form: form));

      // Expect: submit button is disabled
      final submitButton = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(submitButton.enabled, false);
    });

    testWidgets(
      'Submit Button is disabled if a valid form changes status to invalid',
      (WidgetTester tester) async {
        // Given: a valid form
        final form = FormGroup({
          'name': FormControl<String>(
            value: 'Reactive Forms',
            validators: [Validators.required],
          ),
        });

        // And: a widget bind to the form
        await tester.pumpWidget(ReactiveFormConsumerTestingWidget(form: form));

        // When: form changes status to invalid
        form.control('name').value = null;
        await tester.pump();

        // Expect: submit button is disabled
        final submitButton = tester.widget<ElevatedButton>(
          find.byType(ElevatedButton),
        );
        expect(submitButton.enabled, false);
      },
    );

    testWidgets(
      'Submit Button is enabled if an invalid form changes status to valid',
      (WidgetTester tester) async {
        // Given: an invalid form
        final form = FormGroup({
          'name': FormControl<String>(validators: [Validators.required]),
        });

        // And: a widget bind to the form
        await tester.pumpWidget(ReactiveFormConsumerTestingWidget(form: form));

        // When: form changes status to valid
        form.control('name').value = 'Reactive Forms';
        await tester.pump();

        // Expect: submit button is disabled
        final submitButton = tester.widget<ElevatedButton>(
          find.byType(ElevatedButton),
        );
        expect(submitButton.enabled, true);
      },
    );

    testWidgets(
      'Rebuilds with form.enabled false when non-empty form is disabled',
      (WidgetTester tester) async {
        // Given: a valid non-empty form
        final form = FormGroup({
          'name': FormControl<String>(value: 'Reactive Forms'),
        });
        bool? enabledInBuilder;

        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: ReactiveForm(
                formGroup: form,
                child: ReactiveFormConsumer(
                  builder: (context, form, child) {
                    enabledInBuilder = form.enabled;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );
        expect(enabledInBuilder, true);

        // When: disable the form
        form.markAsDisabled();
        await tester.pump();

        // Then: builder rebuilds with form.enabled == false
        expect(enabledInBuilder, false);
      },
    );

    testWidgets(
      'Rebuilds with form.enabled false when empty form is disabled',
      (WidgetTester tester) async {
        // Given: an empty form
        final form = FormGroup({});
        bool? enabledInBuilder;

        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: ReactiveForm(
                formGroup: form,
                child: ReactiveFormConsumer(
                  builder: (context, form, child) {
                    enabledInBuilder = form.enabled;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );
        expect(enabledInBuilder, true);

        // When: disable the form
        form.markAsDisabled();
        await tester.pump();

        // Then: builder rebuilds with form.enabled == false
        expect(enabledInBuilder, false);
      },
    );

    testWidgets(
      'Rebuilds with form.enabled false when form with empty nested group is disabled',
      (WidgetTester tester) async {
        // Given: a form containing an empty nested FormGroup
        final form = FormGroup({
          'name': FormControl<String>(value: 'Reactive Forms'),
          'nested': FormGroup({}),
        });
        bool? enabledInBuilder;

        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: ReactiveForm(
                formGroup: form,
                child: ReactiveFormConsumer(
                  builder: (context, form, child) {
                    enabledInBuilder = form.enabled;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );
        expect(enabledInBuilder, true);

        // When: disable the form
        form.markAsDisabled();
        await tester.pump();

        // Then: builder rebuilds with form.enabled == false
        expect(enabledInBuilder, false);
      },
    );
  });
}
