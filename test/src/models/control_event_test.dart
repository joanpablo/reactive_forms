// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter_test/flutter_test.dart';
import 'package:reactive_forms/reactive_forms.dart';

void main() {
  group('ControlEvent & AbstractControl.events', () {
    test('FormControl emits all event types with accurate source', () async {
      final control = FormControl<String>(validators: [Validators.required]);
      final events = <ControlEvent<String>>[];
      final sub = control.events.listen(events.add);

      control.focus();
      control.markAsTouched();
      control.markAsDirty();
      control.updateValue('hello');
      control.reset();
      await pumpEventQueue();

      expect(events.every((e) => identical(e.source, control)), true);
      expect(
        events.whereType<FocusChangeEvent<String>>().single.hasFocus,
        true,
      );
      expect(
        events.whereType<TouchedChangeEvent<String>>().map((e) => e.touched),
        [true, false],
      );
      expect(
        events.whereType<PristineChangeEvent<String>>().map((e) => e.pristine),
        [false, true],
      );
      expect(events.whereType<ValueChangeEvent<String>>().map((e) => e.value), [
        'hello',
        null,
      ]);
      expect(
        events.whereType<StatusChangeEvent<String>>().map((e) => e.status),
        containsAllInOrder([ControlStatus.valid, ControlStatus.invalid]),
      );
      expect(events.whereType<ResetEvent<String>>().single.value, null);

      await sub.cancel();
    });

    test(
      'FormArray emits CollectionChangeEvent when controls change',
      () async {
        final array = FormArray<int>([]);
        final events = <CollectionChangeEvent<dynamic>>[];
        final sub = array.events
            .whereEvent<CollectionChangeEvent<dynamic>>()
            .listen(events.add);

        final item = FormControl<int>(value: 1);
        array.add(item);
        array.removeAt(0);
        await pumpEventQueue();

        expect(events.length, 2);
        expect(events[0].source, same(array));
        expect(events[0].controls, [item]);
        expect(events[1].controls, isEmpty);

        await sub.cancel();
      },
    );

    test('whereEvent and values infer types for FormControl, FormGroup, and FormArray', () async {
      final control = FormControl<String>();
      final group = FormGroup({'name': FormControl<String>()});
      final array = FormArray<int>([FormControl<int>(value: 1)]);

      final controlValues = <String?>[];
      final groupValues = <Map<String, Object?>?>[];
      final arrayValues = <List<int?>?>[];
      final statuses = <ControlStatus>[];

      final subs = [
        control.events.values.listen(controlValues.add),
        group.events.values.listen(groupValues.add),
        array.events.values.listen(arrayValues.add),
        control.events.whereEvent<StatusChangeEvent<dynamic>>().listen(
          (e) => statuses.add(e.status),
        ),
      ];

      control.value = 'abc';
      group.control('name').value = 'John';
      array.control('0').value = 42;
      await pumpEventQueue();

      expect(controlValues, ['abc']);
      expect(groupValues, [
        {'name': 'John'},
      ]);
      expect(arrayValues, [
        [42],
      ]);
      expect(statuses, [ControlStatus.valid]);

      for (final sub in subs) {
        await sub.cancel();
      }
    });

    test('markAsDirty emits only PristineChangeEvent on events and still notifies legacy statusChanged (Option C)', () async {
      final control = FormControl<String>();
      final events = <ControlEvent<String>>[];
      final legacyStatuses = <ControlStatus>[];

      final eventsSub = control.events.listen(events.add);
      final statusSub = control.statusChanged.listen(legacyStatuses.add);

      control.markAsDirty();
      // Calling markAsDirty again when already dirty must not emit redundantly.
      control.markAsDirty();
      await pumpEventQueue();

      expect(events.length, 1);
      expect(events.single, isA<PristineChangeEvent<String>>());
      expect((events.single as PristineChangeEvent<String>).pristine, false);
      expect(legacyStatuses, [ControlStatus.valid]);

      await eventsSub.cancel();
      await statusSub.cancel();
    });

    test('markAsPristine emits PristineChangeEvent only on dirty -> pristine transition', () async {
      final control = FormControl<String>();
      final pristineEvents = <bool>[];
      final sub = control.events
          .whereEvent<PristineChangeEvent<dynamic>>()
          .listen((e) => pristineEvents.add(e.pristine));

      // Already pristine: should not emit.
      control.markAsPristine();
      control.markAsDirty();
      control.markAsPristine();
      // Already pristine again: should not emit.
      control.markAsPristine();
      await pumpEventQueue();

      expect(pristineEvents, [false, true]);

      await sub.cancel();
    });

    test('parent emits TouchedChangeEvent and PristineChangeEvent only when its state flips', () async {
      final a = FormControl<String>();
      final b = FormControl<String>();
      final group = FormGroup({'a': a, 'b': b});

      final touchedEvents = <bool>[];
      final pristineEvents = <bool>[];
      final touchedSub = group.events
          .whereEvent<TouchedChangeEvent<dynamic>>()
          .listen((e) => touchedEvents.add(e.touched));
      final pristineSub = group.events
          .whereEvent<PristineChangeEvent<dynamic>>()
          .listen((e) => pristineEvents.add(e.pristine));

      a.markAsTouched();
      b.markAsTouched(); // group is already touched -> no duplicate
      a.markAsUntouched(); // b is still touched -> group stays touched -> no emit
      b.markAsUntouched(); // group becomes untouched -> emit false

      a.markAsDirty();
      b.markAsDirty(); // group is already dirty -> no duplicate
      a.markAsPristine(); // b is still dirty -> group stays dirty -> no emit
      b.markAsPristine(); // group becomes pristine -> emit true

      await pumpEventQueue();

      expect(touchedEvents, [true, false]);
      expect(pristineEvents, [false, true]);

      await touchedSub.cancel();
      await pristineSub.cancel();
    });

    test('resetState emits ResetEvent for non-empty state', () async {
      final form = FormGroup({'name': FormControl<String>(value: 'initial')});
      final array = FormArray<int>([FormControl<int>(value: 1)]);

      final formResets = <ResetEvent<dynamic>>[];
      final arrayResets = <ResetEvent<dynamic>>[];
      final formSub = form.events.whereEvent<ResetEvent<dynamic>>().listen(
        formResets.add,
      );
      final arraySub = array.events.whereEvent<ResetEvent<dynamic>>().listen(
        arrayResets.add,
      );

      form.resetState({'name': ControlState(value: 'next')});
      array.resetState([ControlState(value: 9)]);
      await pumpEventQueue();

      expect(formResets.length, 1);
      expect(formResets.single.value, {'name': 'next'});
      expect(arrayResets.length, 1);
      expect(arrayResets.single.value, [9]);

      await formSub.cancel();
      await arraySub.cancel();
    });

    test('emitEvent: false suppresses events on control and parent', () async {
      final child = FormControl<String>();
      final group = FormGroup({'child': child});
      final childEvents = <ControlEvent<dynamic>>[];
      final groupEvents = <ControlEvent<dynamic>>[];

      final childSub = child.events.listen(childEvents.add);
      final groupSub = group.events.listen(groupEvents.add);

      child.markAsDirty(emitEvent: false);
      child.markAsTouched(emitEvent: false);
      child.markAsUntouched(emitEvent: false);
      child.markAsPristine(emitEvent: false);
      child.updateValue('x', updateParent: false, emitEvent: false);
      child.reset(updateParent: false, emitEvent: false);
      await pumpEventQueue();

      expect(childEvents, isEmpty);
      expect(groupEvents, isEmpty);

      await childSub.cancel();
      await groupSub.cancel();
    });

    test(
      'deprecated streams are cached and remain backwards compatible',
      () async {
        final control = FormControl<String>();
        final array = FormArray<int>([]);

        expect(identical(control.statusChanged, control.statusChanged), true);
        expect(identical(control.valueChanges, control.valueChanges), true);
        expect(identical(control.touchChanges, control.touchChanges), true);
        expect(identical(control.focusChanges, control.focusChanges), true);
        expect(
          identical(array.collectionChanges, array.collectionChanges),
          true,
        );

        final values = <String?>[];
        final statuses = <ControlStatus>[];
        final touches = <bool>[];
        final focuses = <bool>[];
        final collections = <List<AbstractControl<Object?>>>[];

        final subs = [
          control.valueChanges.listen(values.add),
          control.statusChanged.listen(statuses.add),
          control.touchChanges.listen(touches.add),
          control.focusChanges.listen(focuses.add),
          array.collectionChanges.listen(collections.add),
        ];

        control.focus();
        control.markAsTouched();
        control.value = 'hi';
        array.add(FormControl<int>(value: 7));
        await pumpEventQueue();

        expect(values, ['hi']);
        expect(statuses, [ControlStatus.valid]);
        expect(touches, [true]);
        expect(focuses, [true]);
        expect(collections.length, 1);
        expect(collections.single.length, 1);

        for (final sub in subs) {
          await sub.cancel();
        }
      },
    );
  });
}
