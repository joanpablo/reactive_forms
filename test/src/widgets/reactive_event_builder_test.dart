import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

void main() {
  group('ReactiveEventBuilder Tests', () {
    testWidgets('Rebuilds on any event by default', (
      WidgetTester tester,
    ) async {
      final form = FormGroup({
        'name': FormControl<String>(validators: [Validators.required]),
      });
      var builds = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: ReactiveForm(
              formGroup: form,
              child: ReactiveEventBuilder<String>(
                formControlName: 'name',
                builder: (context, control, child) {
                  builds++;
                  return Text(
                    '${control.value ?? ''}:${control.touched}:${control.dirty}',
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(builds, 1);

      form.control('name').markAsTouched();
      await tester.pump();
      await tester.pump();
      expect(builds, 2);

      form.control('name').markAsDirty();
      await tester.pump();
      await tester.pump();
      expect(builds, 3);

      form.control('name').value = 'Alice';
      await tester.pump();
      await tester.pump();
      expect(find.text('Alice:true:true'), findsOneWidget);
      expect(builds, greaterThanOrEqualTo(4));
    });

    testWidgets(
      'Filters events with rebuildWhen and keeps subscription stable across parent rebuilds',
      (WidgetTester tester) async {
        final form = FormGroup({'name': FormControl<String>()});
        var builds = 0;
        late StateSetter outerSetState;

        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: StatefulBuilder(
                builder: (context, setState) {
                  outerSetState = setState;
                  return ReactiveForm(
                    formGroup: form,
                    child: ReactiveEventBuilder<String>(
                      formControlName: 'name',
                      // Inline closure created on every parent rebuild.
                      rebuildWhen: (event) => event is TouchedChangeEvent,
                      builder: (context, control, child) {
                        builds++;
                        return Text('${control.touched}');
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        );

        expect(builds, 1);

        // Value change should not rebuild.
        form.control('name').value = 'Bob';
        await tester.pump();
        await tester.pump();
        expect(builds, 1);

        // Trigger parent rebuild with a new inline closure instance.
        outerSetState(() {});
        await tester.pump();
        expect(builds, 2);

        // Touched change should still trigger rebuild.
        form.control('name').markAsTouched();
        await tester.pump();
        await tester.pump();
        expect(builds, 3);
        expect(find.text('true'), findsOneWidget);
      },
    );

    testWidgets(
      'ReactiveEventBuilder.value rebuilds only on ValueChangeEvent',
      (WidgetTester tester) async {
        final control = FormControl<String>(
          value: 'init',
          validators: [Validators.required],
        );
        var builds = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: ReactiveEventBuilder<String>.value(
              formControl: control,
              builder: (context, ctrl, child) {
                builds++;
                return Text(ctrl.value ?? '');
              },
            ),
          ),
        );

        expect(find.text('init'), findsOneWidget);
        expect(builds, 1);

        control.markAsTouched();
        control.markAsDirty();
        await tester.pump();
        await tester.pump();
        expect(builds, 1);

        control.value = 'updated';
        await tester.pump();
        await tester.pump();
        expect(find.text('updated'), findsOneWidget);
        expect(builds, 2);
      },
    );

    testWidgets(
      'ReactiveEventBuilder.status rebuilds only on StatusChangeEvent',
      (WidgetTester tester) async {
        final form = FormGroup({
          'control': FormControl<String>(validators: [Validators.required]),
        });
        var builds = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: ReactiveForm(
              formGroup: form,
              child: ReactiveEventBuilder<Object?>.status(
                formControlName: 'control',
                builder: (context, ctrl, child) {
                  builds++;
                  return Text(ctrl.status.name);
                },
              ),
            ),
          ),
        );

        expect(find.text('invalid'), findsOneWidget);
        expect(builds, 1);

        form.control('control').markAsTouched();
        form.control('control').markAsDirty();
        await tester.pump();
        await tester.pump();
        expect(builds, 1);

        form.control('control').value = 'ok';
        await tester.pump();
        await tester.pump();
        expect(find.text('valid'), findsOneWidget);
        expect(builds, 2);
      },
    );

    testWidgets(
      'Switches subscription when formControl changes in didUpdateWidget',
      (WidgetTester tester) async {
        final first = FormControl<String>(value: 'first');
        final second = FormControl<String>(value: 'second');
        var active = first;
        late StateSetter outerSetState;

        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                outerSetState = setState;
                return ReactiveEventBuilder<String>.value(
                  formControl: active,
                  builder: (context, ctrl, child) => Text(ctrl.value ?? ''),
                );
              },
            ),
          ),
        );

        expect(find.text('first'), findsOneWidget);

        outerSetState(() {
          active = second;
        });
        await tester.pump();
        expect(find.text('second'), findsOneWidget);

        first.value = 'ignored';
        await tester.pump();
        await tester.pump();
        expect(find.text('second'), findsOneWidget);

        second.value = 'new-second';
        await tester.pump();
        await tester.pump();
        expect(find.text('new-second'), findsOneWidget);
      },
    );

    testWidgets(
      'Throws FormControlParentNotFoundException without ancestor ReactiveForm',
      (WidgetTester tester) async {
        Object? caught;
        final previousOnError = FlutterError.onError;
        FlutterError.onError = (details) {
          caught = details.exception;
        };
        addTearDown(() => FlutterError.onError = previousOnError);

        await tester.pumpWidget(
          MaterialApp(
            home: ReactiveEventBuilder<String>(
              formControlName: 'name',
              builder: (context, control, child) => const SizedBox.shrink(),
            ),
          ),
        );

        expect(caught, isA<FormControlParentNotFoundException>());
      },
    );

    test(
      'Assertions throw when both or neither control arguments are provided',
      () {
        expect(
          () => ReactiveEventBuilder<String>(
            builder: (context, control, child) => const SizedBox.shrink(),
          ),
          throwsAssertionError,
        );
        expect(
          () => ReactiveEventBuilder<String>(
            formControlName: 'name',
            formControl: FormControl<String>(),
            builder: (context, control, child) => const SizedBox.shrink(),
          ),
          throwsAssertionError,
        );
      },
    );
  });
}
