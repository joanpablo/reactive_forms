import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'reactive_form_array_testing_widget.dart';

void main() {
  group('ReactiveFormArray Tests', () {
    testWidgets('ReactiveFormArray display same amount of items of the array', (
      WidgetTester tester,
    ) async {
      // Given: a form with array
      final form = FormGroup({
        'array': FormArray<Object>([
          FormControl(),
          FormControl(),
          FormControl(),
        ]),
      });

      // And: a widget bind to the form
      await tester.pumpWidget(ReactiveFormArrayTestingWidget(form: form));

      // Expect: display the same amount of items of the array
      final texts = tester.widgetList(find.byType(Text));
      expect(texts.length, 3);
    });

    testWidgets('ReactiveFormArray rebuild when added control', (
      WidgetTester tester,
    ) async {
      // Given: a form with array
      final form = FormGroup({
        'array': FormArray<Object>([
          FormControl(),
          FormControl(),
          FormControl(),
        ]),
      });

      // And: a widget bind to the form
      await tester.pumpWidget(ReactiveFormArrayTestingWidget(form: form));

      // When: add new control to array
      (form.control('array') as FormArray<Object>).add(FormControl());
      await tester.pump();

      // Expect: display the same amount of items of the array
      final texts = tester.widgetList(find.byType(Text));
      expect(texts.length, 4);
    });

    testWidgets('ReactiveFormArray rebuild when added collection of control', (
      WidgetTester tester,
    ) async {
      // Given: a form with array
      final form = FormGroup({
        'array': FormArray<Object>([
          FormControl(),
          FormControl(),
          FormControl(),
        ]),
      });

      // And: a widget bind to the form
      await tester.pumpWidget(ReactiveFormArrayTestingWidget(form: form));

      // When: add new controls to array
      (form.control('array') as FormArray<Object>).addAll([
        FormControl(),
        FormControl(),
      ]);
      await tester.pump();

      // Expect: display the same amount of items of the array
      final texts = tester.widgetList(find.byType(Text));
      expect(texts.length, 5);
    });

    testWidgets('ReactiveFormArray rebuild when remove control', (
      WidgetTester tester,
    ) async {
      // Given: a form with array
      final form = FormGroup({
        'array': FormArray<Object>([
          FormControl(),
          FormControl(),
          FormControl(),
        ]),
      });

      // And: a widget bind to the form
      await tester.pumpWidget(ReactiveFormArrayTestingWidget(form: form));

      // When: remove a control
      (form.control('array') as FormArray).removeAt(0);
      await tester.pump();

      // Expect: display the same amount of items of the array
      final texts = tester.widgetList(find.byType(Text));
      expect(texts.length, 2);
    });

    testWidgets('Assert error if formArrayName and formArray is null', (
      WidgetTester tester,
    ) async {
      expect(
        () =>
            ReactiveFormArray(builder: (context, array, child) => Container()),
        throwsAssertionError,
      );
    });

    testWidgets('Assert error if formArrayName and formArray not null', (
      WidgetTester tester,
    ) async {
      expect(
        () => ReactiveFormArray<int>(
          formArrayName: 'some',
          formArray: fb.array<int>([1]),
          builder: (context, array, child) => Container(),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('Does not rebuild on touchChanges by default', (
      WidgetTester tester,
    ) async {
      final array = FormArray<String>([FormControl<String>()]);
      var builds = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: ReactiveFormArray<String>(
            formArray: array,
            builder: (context, arr, child) {
              builds++;
              return Text('${arr.touched}');
            },
          ),
        ),
      );

      expect(builds, 1);

      array.markAsTouched();
      await tester.pump();
      await tester.pump();
      expect(builds, 1);

      array.add(FormControl<String>());
      await tester.pump();
      await tester.pump();
      expect(builds, 2);
    });

    testWidgets(
      'Rebuilds on TouchedChangeEvent when opted in via rebuildWhen',
      (WidgetTester tester) async {
        final childControl = FormControl<String>();
        final array = FormArray<String>([childControl]);
        var builds = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: ReactiveFormArray<String>(
              formArray: array,
              rebuildWhen: (event) =>
                  event is CollectionChangeEvent || event is TouchedChangeEvent,
              builder: (context, arr, child) {
                builds++;
                return Text('${arr.touched}');
              },
            ),
          ),
        );

        expect(find.text('false'), findsOneWidget);
        expect(builds, 1);

        // Touching a child propagates TouchedChangeEvent to the FormArray.
        childControl.markAsTouched();
        await tester.pump();
        await tester.pump();
        expect(find.text('true'), findsOneWidget);
        expect(builds, 2);

        // Untouching the array rebuilds back to false.
        array.markAsUntouched();
        await tester.pump();
        await tester.pump();
        expect(find.text('false'), findsOneWidget);
        expect(builds, 3);

        // Direct markAsTouched on the array also rebuilds.
        array.markAsTouched();
        await tester.pump();
        await tester.pump();
        expect(find.text('true'), findsOneWidget);
        expect(builds, 4);
      },
    );
  });
}
