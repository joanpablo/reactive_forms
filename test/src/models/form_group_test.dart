// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:reactive_forms/reactive_forms.dart';

void main() {
  group('Form Group', () {
    test('FormGroup is valid by default', () {
      final form = FormGroup({});

      expect(form.valid, true);
    });

    test('FormGroup is valid if FormControl is valid', () {
      final form = FormGroup({'name': FormControl<dynamic>()});

      expect(form.valid, true);
    });

    test('FormGroup is invalid if FormControl is invalid', () {
      final form = FormGroup({
        'name': FormControl<dynamic>(validators: [Validators.required]),
      });

      expect(form.valid, false);
    });

    test('FormGroup is valid if required FormControl has default value', () {
      final form = FormGroup({
        'name': FormControl<String>(
          value: 'hello',
          validators: [Validators.required],
        ),
      });

      expect(form.valid, true);
    });

    test('FormGroup is invalid if set invalid value to FormControl', () {
      final form = FormGroup({
        'name': FormControl<String>(
          value: 'hello',
          validators: [Validators.required],
        ),
      });

      form.control('name').value = null;

      expect(form.invalid, true);
    });

    test('FormGroup is valid if set valid value to FormControl', () {
      final form = FormGroup({
        'name': FormControl<String>(validators: [Validators.required]),
      });

      form.control('name').value = 'hello';

      expect(form.valid, true);
    });

    test('FormGroup is invalid if all FormControl are invalid', () {
      final form = FormGroup({
        'name': FormControl<String>(validators: [Validators.required]),
        'email': FormControl<String>(validators: [Validators.email]),
      });

      expect(form.invalid, true);
    });

    test('FormGroup is invalid if at least one FormControl is invalid', () {
      final form = FormGroup({
        'name': FormControl<String>(
          value: 'hello',
          validators: [Validators.required],
        ),
        'email': FormControl<String>(
          validators: [Validators.required, Validators.email],
        ),
      });

      expect(form.valid, false);
    });

    test('FormGroup contains all matching errors of nested controls', () {
      final form = FormGroup({
        'name': FormControl<String>(
          value: 'hi',
          validators: [Validators.required, Validators.minLength(5)],
        ),
      });

      expect(form.errors.keys.length, 1);
      expect(form.errors['name'] != null, true, reason: 'Name');
      expect(
        form.hasError(ValidationMessage.minLength, 'name'),
        true,
        reason: 'name.minLength',
      );
    });

    test('Reset group restores value of all controls to null', () {
      final formGroup = FormGroup({
        'name': FormControl<String>(value: 'john doe'),
        'email': FormControl<String>(value: 'johndoe@reactiveforms.com'),
      });

      formGroup.control('name').value = 'hello john';
      formGroup.control('email').value = 'john@reactiveforms.com';

      formGroup.reset();

      expect(formGroup.control('name').value, null);
      expect(formGroup.control('email').value, null);
    });

    test('Set value to FormGroup', () {
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      form.value = {'name': 'John Doe', 'email': 'johndoe@email.com'};

      expect(form.control('name').value, 'John Doe');
      expect(form.control('email').value, 'johndoe@email.com');
    });

    test('Get value returns a Map with controls name and values', () {
      final form = FormGroup({
        'name': FormControl<String>(value: 'john'),
        'email': FormControl<String>(value: 'john@email.com'),
      });

      final value = form.value;

      expect(jsonEncode(value), '{"name":"john","email":"john@email.com"}');
    });

    test('Throws FormControlNotFoundException if invalid control name', () {
      final form = FormGroup({});

      expect(
        () => form.control('does not exist'),
        throwsA(isInstanceOf<FormControlNotFoundException>()),
      );
    });

    test('Throws FormControlNotFoundException if not control found', () {
      final form = FormGroup({'someControl': FormControl<String>()});

      expect(
        () => form.control('does not exist'),
        throwsA(isInstanceOf<FormControlNotFoundException>()),
      );
    });

    test('Mark form as touched mark all controls in the form as touched', () {
      // Given: an untouched form
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      // Expect: all controls are untouched
      expect(form.control('name').touched, false);
      expect(form.control('email').touched, false);

      // When: marks all descendants to touched
      form.markAllAsTouched();

      // Then: all controls are touched
      expect(form.control('name').touched, true);
      expect(form.control('email').touched, true);
    });

    test('Mark form as untouched mark all controls as untouched', () {
      // Given: a form with touched controls
      final form = FormGroup({
        'name': FormControl<String>(touched: true),
        'email': FormControl<String>(touched: true),
      });

      // Expect: all controls are touched
      expect(form.control('name').touched, true);
      expect(form.control('email').touched, true);

      // When: untouch the form
      form.markAsUntouched();

      // Then: all controls are untouched
      expect(form.control('name').touched, false);
      expect(form.control('email').touched, false);
    });

    test('The form is touched if at least one control is touched', () {
      // Given: a form with only one control touched
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(touched: true),
      });

      // Expect: the form is touched
      expect(form.touched, true);
    });

    test('The form is untouched if all control are untouched', () {
      // Given: a form with no touched controls
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      // Expect: the form is touched
      expect(form.touched, false);
    });

    test('FormGroup.controls contains controls collection', () {
      // Given: a group with three controls
      final group = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
        'password': FormControl<String>(),
      });

      // When: count children of array
      final count = group.controls.length;

      // And: get names of controls
      final names = group.controls.keys.toList();

      // Then: count is three
      expect(count, 3);

      // And: names are correct
      expect(names.contains('name'), true);
      expect(names.contains('email'), true);
      expect(names.contains('password'), true);
    });

    test('Group notify value changes when control value changes', () {
      // Given: a form with a controls
      final form = FormGroup({'name': FormControl<String>()});

      final value = 'Reactive Forms';

      // Expect: form notify value changes
      expectLater(form.valueChanges, emits({'name': value}));

      // When: change value of the control
      form.control('name').value = 'Reactive Forms';
    });

    test('When a group is disable then all children are disabled', () {
      // Given: a form with controls
      final form = FormGroup({'name': FormControl<String>()});

      // When: disable group
      form.markAsDisabled();

      // Then: children are disabled
      expect(form.control('name').disabled, true);
      expect(form.disabled, true);
    });

    test('A control disabled is not part of group value', () {
      // Given: a form with a disable control
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(value: 'Forms', disabled: true),
      });

      // When: get form value
      final formValue = form.value;

      // Then: disabled control not in value
      expect(formValue.length, 1);
      expect(formValue.keys.first, 'name');
      expect(formValue.values.first, 'Reactive');
      expect(formValue, {'name': 'Reactive'});
    });

    test('Enable a group enable children and recalculate validity', () {
      // Given: a form with a disable control
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(value: 'Forms', disabled: true),
      });

      // When: enable form
      form.markAsEnabled();

      // Then: all controls are enabled
      expect(
        form.controls.values.every((control) => control.enabled),
        true,
        reason: "Not all controls are enabled",
      );
    });

    test('Group valid when invalid control is disable', () {
      // Given: a form with an invalid disable control
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(
          disabled: true,
          validators: [Validators.required],
        ),
      });

      // Expect: form is valid
      expect(form.valid, true);
      expect(form.hasErrors, false);
    });

    test('Group valid when invalid control is disable', () {
      // Given: a form with an invalid control
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(validators: [Validators.required]),
      });

      // When: disable invalid control
      form.control('email').markAsDisabled();

      // Then: form is valid
      expect(form.valid, true);
      expect(form.hasErrors, false);
    });

    test('Group invalid when enable invalid control', () {
      // Given: a form with a invalid disable control
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(
          disabled: true,
          validators: [Validators.required],
        ),
      });

      // When: enable invalid control
      form.control('email').markAsEnabled();

      // Then: form is invalid
      expect(form.invalid, true, reason: 'form is valid');
      expect(form.hasErrors, true, reason: 'form has errors');
    });

    test('State error if dispose a Group and try to change control value', () {
      // Given: a group
      final form = FormGroup({'name': FormControl<String>()});

      // When: dispose the form
      form.dispose();

      // And: try to change value of children
      void addValue() => form.control('name').value = 'some';

      // Then: state error
      expect(addValue, throwsStateError);
    });

    test('Resets a group and set initial values', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(value: 'someInitialValue', touched: true),
      });

      // When: resets the group
      final initialValue = 'otherInitialValue';
      form.reset(value: {'name': initialValue});

      // Then: value of the control has the new initial value
      expect(form.control('name').value, initialValue);
      expect(form.control('name').touched, false);
    });

    test('Resets a group and set initial values and disabled', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(value: 'someInitialValue', touched: true),
      });

      // When: resets the group
      final initialValue = 'otherInitialValue';
      form.resetState({
        'name': ControlState(value: initialValue, disabled: true),
      });

      // Then: value of the control has the new initial value
      expect(form.control('name').value, initialValue);
      expect(form.control('name').touched, false);
      expect(form.control('name').disabled, true);
    });

    test('Resets a group with empty {} state', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(value: 'someInitialValue', touched: true),
      });

      // When: resets the group
      form.resetState({});

      // Then: all controls has null value
      expect(form.control('name').value, null, reason: 'value is not null');
      expect(form.control('name').touched, false, reason: 'control is touched');
    });

    test('Reset a group marks it as pristine', () {
      // Given: a group
      final form = FormGroup({'name': FormControl<String>()});

      // When: marks it as dirty
      form.markAsDirty();

      // Expect: is dity
      expect(form.dirty, true);

      // When: resets the group
      form.reset();

      // Then: value of the control has the new initial value
      expect(form.pristine, true);
    });

    test('Resets a group state marks it as pristine', () {
      // Given: a group
      final form = FormGroup({'name': FormControl<String>()});

      // When: marks it as dirty
      form.markAsDirty();

      // Expect: form is dirty
      expect(form.dirty, true);

      // When: resets the group
      form.resetState({});

      // Then: all controls has null value
      expect(form.dirty, false, reason: 'form is dirty');
      expect(form.pristine, true, reason: 'form is dirty');
    });

    test('Resets a group state marks it as pristine', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(value: 'initial value'),
      });

      // When: marks it as dirty
      form.markAsDirty();

      // Expect: form is dirty
      expect(form.dirty, true);

      // When: resets the group
      form.resetState({'name': ControlState()});

      // Then: all controls has null value
      expect(form.dirty, false, reason: 'form is pristine');
      expect(form.pristine, true, reason: 'form is dirty');
    });

    test('Get control with nested name', () {
      // Given: a nested group
      final form = FormGroup({
        'address': FormGroup({
          'zipCode': FormControl<int>(value: 1000),
          'city': FormControl<String>(value: 'Sofia'),
        }),
      });

      // When: gets nested control value
      final city = form.control('address.city');

      // Then: control is not null
      expect(
        city is FormControl<String>,
        true,
        reason: '$city is not a control',
      );
      expect(city.value, 'Sofia', reason: 'control without correct value');
    });

    test('Get control with nested deep name', () {
      // Given: a nested group
      final form = FormGroup({
        'address': FormArray([
          FormGroup({
            'zipCode': FormControl<int>(value: 1000),
            'city': FormControl<String>(value: 'Sofia'),
          }),
        ]),
      });

      // When: gets nested control value
      final city = form.control('address.0.city');

      // Then: control is not null
      expect(
        city is FormControl<String>,
        true,
        reason: '$city is not a control',
      );
      expect(city.value, 'Sofia', reason: 'control without correct value');
    });

    test('Focused a control that does not exists', () {
      // Given: a group
      final form = FormGroup({'name': FormControl<String>()});

      // When: set a control focus to a control that does not exist
      form.focus('email');

      // Then: none control has focus
      expect(
        (form.control('name') as FormControl).hasFocus,
        false,
        reason: 'control has focus',
      );
    });

    test('Focused a control', () {
      // Given: a group
      final form = FormGroup({'name': FormControl<String>()});

      // When: set a control focus
      form.focus('name');

      // Then: control is focused
      expect(
        (form.control('name') as FormControl).hasFocus,
        true,
        reason: 'control is not focused',
      );
    });

    test('Focused a nested control', () {
      // Given: a group
      final form = FormGroup({
        'person': FormGroup({'name': FormControl<String>()}),
      });

      // When: set a control focus
      form.focus('person.name');

      // Then: control is focused
      expect(
        (form.control('person.name') as FormControl).hasFocus,
        true,
        reason: 'control is not focused',
      );
    });

    test('Remove Focus to all control', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      // And: all control with focus
      form.focus('name');
      form.focus('email');

      // When: remove focus to a control
      form.unfocus();

      // Then: any control has focus
      expect(
        (form.control('name') as FormControl).hasFocus,
        false,
        reason: 'control is focused',
      );
      expect(
        (form.control('name') as FormControl).touched,
        false,
        reason: 'control is not touched',
      );
      expect(
        (form.control('email') as FormControl).hasFocus,
        false,
        reason: 'control is focused',
      );
      expect(
        (form.control('email') as FormControl).touched,
        false,
        reason: 'control is not touched',
      );
    });

    test('Remove Focus and mark untouched to all control', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      // And: all control with focus
      form.focus('name');
      form.focus('email');

      form.markAllAsTouched();

      // Then: any control has focus
      expect((form.control('name') as FormControl).hasFocus, true);
      expect((form.control('name') as FormControl).touched, true);
      expect((form.control('email') as FormControl).hasFocus, true);
      expect((form.control('email') as FormControl).touched, true);

      // When: remove focus to a control
      form.unfocus(touched: false);

      // Then: any control has focus
      expect((form.control('name') as FormControl).hasFocus, false);
      expect((form.control('name') as FormControl).touched, false);
      expect((form.control('email') as FormControl).hasFocus, false);
      expect((form.control('email') as FormControl).touched, false);
    });

    test('Add controls to the FormGroup', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      // When: add controls
      form.addAll({'password': FormControl<String>()});

      // Then: controls are added
      expect(form.controls.length, 3, reason: 'controls were not added');
    });

    test('Add controls to the FormGroup', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      // When: add controls
      form.addAll({'password': FormControl<String>()});

      // Then: controls are added
      expect(form.controls.length, 3, reason: 'controls were not added');
    });

    test("Add control to the FormGroup update control's parent property", () {
      // Given: a group
      final form = FormGroup({'name': FormControl<String>()});

      // And: a control
      final email = FormControl<String>();

      // Expect: control doesn't have parent
      expect(email.parent, null);

      // When: add control to the group
      form.addAll({'email': email});

      // Then: control parent is updated
      expect(email.parent, form, reason: 'parent did not update');
    });

    test('Mark a control as pristine also marks the parent as pristine', () {
      // Given: a group
      final form = FormGroup({'name': FormControl<String>()});

      // When: mark control as dirty
      form.control('name').markAsDirty();

      // Then: control and form are dirty
      expect(form.control('name').dirty, true, reason: 'control is not dirty');
      expect(form.dirty, true, reason: 'form is not dirty');

      // When: mark control as pristine
      form.control('name').markAsPristine();

      // Then: control and form are pristine
      expect(
        form.control('name').pristine,
        true,
        reason: 'control is not pristine',
      );
      expect(form.pristine, true, reason: 'form is not pristine');
    });

    test('Mark a control as untouched also marks the parent as untouched', () {
      // Given: a group with touched control
      final form = FormGroup({'name': FormControl<String>(touched: true)});

      // Expect: control and form are touched
      expect(form.control('name').touched, true, reason: 'control not touched');
      expect(form.touched, true, reason: 'form not touched');

      // When: mark control as untouched
      form.control('name').markAsUntouched();

      // Then: control and form are untouched
      expect(form.control('name').touched, false, reason: 'control is touched');
      expect(form.touched, false, reason: 'form is touched');
    });

    test('Focus a form marks first control with focus by default', () {
      // Given: a group
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      });

      // When: set focus to the form
      form.focus();

      // Then: first control gets focus
      expect(
        (form.control('name') as FormControl).hasFocus,
        true,
        reason: 'first control does not have focus',
      );
      expect(
        (form.control('email') as FormControl).hasFocus,
        false,
        reason: 'other controls have focus',
      );
    });

    test('Reports error on deep control path', () {
      // Given: nested group
      final form = FormGroup({
        'payment': FormGroup({
          'amount': FormControl<double>(
            value: 5.0,
            validators: [Validators.min(10.0)],
          ),
        }),
        'emailList': FormArray<String>([
          FormControl<String>(
            value: 'test@gmail.com',
            validators: [Validators.email],
          ),
          FormControl<String>(value: 'test', validators: [Validators.email]),
        ]),
      });

      // When: get `min` validator error
      final error = form.getError(ValidationMessage.min, 'payment.amount');

      // Then: the error is not null
      expect(error, {'min': 10.0, 'actual': 5.0});

      // When: get `email` validator error
      final emailListError = form.controls['emailList']?.getError(
        ValidationMessage.email,
        '1',
      );

      // Then: the error is not null
      expect(emailListError, 'test');
    });

    test('Initialize disabled form', () {
      // Given: a disabled form
      final form = FormGroup({
        'name': FormControl<String>(),
        'email': FormControl<String>(),
      }, disabled: true);

      // Then: form is disabled and all controls are disabled
      expect(form.enabled, false, reason: 'form is enabled');
      expect(form.control('name').enabled, false, reason: 'name is enabled');
      expect(form.control('email').enabled, false, reason: 'email is enabled');
    });

    test(
      'Initialized disabled form changes to enable when enable children',
      () {
        // Given: a disabled form
        final form = FormGroup({
          'name': FormControl<String>(),
          'email': FormControl<String>(),
        }, disabled: true);

        // When: enabled child
        form.control('name').markAsEnabled();

        // Then: form is enabled
        expect(form.enabled, true, reason: 'form is disabled');
        expect(form.control('name').enabled, true, reason: 'name is disabled');
        expect(
          form.control('email').disabled,
          true,
          reason: 'email is enabled',
        );
      },
    );

    test('Patch form group value', () {
      // Given: a form
      final email = 'john@email.com';
      final form = FormGroup({
        'name': FormControl<String>(value: 'John'),
        'email': FormControl<String>(value: email),
      });

      // When: patch form value
      final name = 'John Doe';
      form.patchValue({'name': name});

      // Then: form value is patched
      expect(form.value, {
        'name': name,
        'email': email,
      }, reason: 'form value not patched');
    });

    test('Patch nested form group value', () {
      // Given: a form
      final form = FormGroup({
        'name': FormControl<String>(value: 'John'),
        'address': FormGroup({
          'country': FormControl<String>(value: 'Bulgaria'),
          'city': FormControl<String>(value: 'Sofia'),
        }),
      });

      // When: patch form value
      form.patchValue({
        'address': {'city': 'Varna'},
      });

      // Then: form value is patched
      expect(form.value, {
        'name': 'John',
        'address': {'country': 'Bulgaria', 'city': 'Varna'},
      }, reason: 'form value not patched');
    });

    test('Add all controls to a sub-group', () {
      // Given: a nested form
      final form = FormGroup({
        'name': FormControl<String>(value: 'John'),
        'address': FormGroup({
          'country': FormControl<String>(value: 'Bulgaria'),
        }),
      });

      // When: add control to nested group
      final address = form.control('address') as FormGroup;
      address.addAll({'city': FormControl<String>(value: 'Sofia')});

      // Then: form control is added
      expect(form.value, {
        'name': 'John',
        'address': {'country': 'Bulgaria', 'city': 'Sofia'},
      }, reason: 'form value not added');
    });

    test('A control disabled is part of group Raw Value', () {
      // Given: a form with a disable control
      final form = FormGroup({
        'name': FormControl<String>(value: 'Flutter Reactive Forms'),
        'email': FormControl<String>(value: 'rf@email.com', disabled: true),
      });

      // Expect: raw value includes disabled controls
      expect(form.rawValue, {
        'name': 'Flutter Reactive Forms',
        'email': 'rf@email.com',
      });
    });

    test('A control disabled is part of recursive group Raw Value', () {
      // Given: a nested form group with a disable control
      final form = FormGroup({
        'name': FormControl<String>(value: 'Flutter Reactive Forms'),
        'email': FormControl<String>(value: 'rf@email.com', disabled: true),
        'address': FormGroup({
          'city': FormControl<String>(value: 'Toronto'),
          'street': FormControl<String>(value: 'Cherry St', disabled: true),
        }),
      });

      // Expect: raw value includes disabled controls
      expect(form.rawValue, {
        'name': 'Flutter Reactive Forms',
        'email': 'rf@email.com',
        'address': {'city': 'Toronto', 'street': 'Cherry St'},
      });
    });

    test(
      'Disabled children of nested array are part of recursive group Raw Value',
      () {
        // Given: a nested form group with a disable control
        final form = FormGroup({
          'brands': FormArray<String>([
            FormControl<String>(value: 'Nissan'),
            FormControl<String>(value: 'Mercedes', disabled: true),
            FormControl<String>(value: 'Toyota'),
          ]),
        });

        // Expect: raw value includes disabled controls
        expect(form.rawValue, {
          'brands': ['Nissan', 'Mercedes', 'Toyota'],
        });
      },
    );

    test('A disabled group includes all controls in the value', () {
      // Given: a disabled group
      final form = FormGroup({
        'name': FormControl<String>(value: 'Flutter Reactive Forms'),
        'email': FormControl<String>(value: 'rf@email.com'),
      }, disabled: true);

      // Expect: value  and raw value includes disabled controls
      expect(form.value, {
        'name': 'Flutter Reactive Forms',
        'email': 'rf@email.com',
      });

      expect(form.rawValue, {
        'name': 'Flutter Reactive Forms',
        'email': 'rf@email.com',
      });
    });

    test('Remove control from FormGroup', () {
      // Given: a form with a two controls
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(value: 'Forms'),
      });

      // Expect: form has all controls
      expect(form.controls.length, 2);
      expect(form.controls.containsKey('name'), true);
      expect(form.controls.containsKey('email'), true);

      // When: remove the email control
      form.removeControl('email');

      // Then: controls does not have the email control
      expect(form.controls.length, 1);
      expect(form.controls.containsKey('name'), true);
      expect(form.controls.containsKey('email'), false);
    });

    test('Remove control that does not exists throws exception', () {
      // Given: a form with a two controls
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(value: 'Forms'),
      });

      // When: remove a control that does not exists
      void remove() => form.removeControl('some other control');

      // Then: controls does not have the email control
      expect(remove, throwsA(isInstanceOf<FormControlNotFoundException>()));
    });

    test('Throws assertion error on name containing dot(.)', () {
      // Given: a form with a two controls
      void form() => FormGroup({
        'na.me': FormControl<String>(value: 'Reactive'),
        'email': FormControl<String>(value: 'Forms'),
      });

      // Expect: an assertion error
      expect(form, throwsAssertionError);
    });

    test('Test that markAsPending() a control, set pending status to the group '
        'as well.', () {
      // Given: a form group with valid status.
      final form = FormGroup({
        'name': FormControl<String>(value: "Reactive Forms"),
      });

      // Expect: the group to be VALID and not PENDING.
      expect(form.valid, true);
      expect(form.pending, false);

      // When: I call mark a child control as PENDING.
      form.control('name').markAsPending();

      // Then: the status of the Form Group is PENDING as well.
      expect(form.pending, true);
    });

    test('Initialize empty disabled form group', () {
      // Given: an empty disabled form group
      final form = FormGroup({}, disabled: true);

      // Then: form is disabled
      expect(form.disabled, true);
      expect(form.enabled, false);
    });

    test('Disable and re-enable empty form group', () async {
      // Given: an empty form group
      final form = FormGroup({});
      final statuses = <ControlStatus>[];
      final sub = form.statusChanged.listen(statuses.add);
      addTearDown(sub.cancel);

      // When: disable the form group
      form.markAsDisabled();
      expect(form.disabled, true);
      expect(form.enabled, false);

      // And: re-enable the form group
      form.markAsEnabled();
      expect(form.enabled, true);
      expect(form.disabled, false);

      await pumpEventQueue();
      expect(statuses, [ControlStatus.disabled, ControlStatus.valid]);
    });

    test('Disable and re-enable form group with empty nested group', () {
      // Given: a form group containing an empty nested FormGroup
      final form = FormGroup({
        'name': FormControl<String>(value: 'Reactive Forms'),
        'nested': FormGroup({}),
      });

      // When: disable the form group
      form.markAsDisabled();

      // Then: parent and nested group are disabled
      expect(form.disabled, true);
      expect(form.enabled, false);
      expect(form.control('name').disabled, true);
      expect(form.control('nested').disabled, true);

      // When: re-enable the form group
      form.markAsEnabled();

      // Then: parent and nested group are enabled
      expect(form.enabled, true);
      expect(form.disabled, false);
      expect(form.control('name').enabled, true);
      expect(form.control('nested').enabled, true);
    });
  });
}
