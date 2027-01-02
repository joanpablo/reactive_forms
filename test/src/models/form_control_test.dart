// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter_test/flutter_test.dart';
import 'package:reactive_forms/reactive_forms.dart';

void main() {
  group('Form Control', () {
    test('FormControl has no errors by default', () {
      final formControl = FormControl(
        value: 'hello',
        validators: [Validators.required],
      );

      expect(formControl.errors.length, 0);
    });

    test('FormControl has no errors if is valid', () {
      final formControl = FormControl<dynamic>(
        validators: [Validators.required],
      );

      formControl.value = 'hello';

      expect(formControl.errors.length, 0);
    });

    test('FormControl errors contains error', () {
      final formControl = FormControl(
        value: 'hello',
        validators: [Validators.required],
      );

      formControl.value = null;

      expect(formControl.errors.containsKey(ValidationMessage.required), true);
    });

    test('FormControl.errors contains all errors', () {
      final formControl = FormControl(
        value: 'hi',
        validators: [Validators.email, Validators.minLength(5)],
      );

      expect(formControl.errors.keys.length, 2);
      expect(
        formControl.errors.containsKey(ValidationMessage.email),
        true,
        reason: 'mail',
      );
      expect(
        formControl.errors[ValidationMessage.minLength] != null,
        true,
        reason: 'minLength',
      );
    });

    test('FormControl.errors contains all matching errors', () {
      final formControl = FormControl<dynamic>(
        validators: [Validators.required, Validators.minLength(5)],
      );

      formControl.value = 'hi';

      expect(formControl.errors.keys.length, 1);
      expect(formControl.errors[ValidationMessage.minLength] != null, true);
    });

    test('FormControl with default value contains all matching errors', () {
      final formControl = FormControl(
        value: 'hi',
        validators: [Validators.required, Validators.minLength(5)],
      );

      expect(formControl.errors.keys.length, 1);
      expect(formControl.errors[ValidationMessage.minLength] != null, true);
    });

    test('Reset a control set value to null', () {
      final formControl = FormControl<String>();

      formControl.value = 'hello john';

      formControl.reset();

      expect(formControl.value, null);
    });

    test('Assert error if debounce time < 0', () {
      void formControl() =>
          FormControl<dynamic>(asyncValidatorsDebounceTime: -1);
      expect(formControl, throwsAssertionError);
    });

    test('Call enable() set enabled status', () {
      // Given: a control
      final control = FormControl<dynamic>();

      // Expect: control is enabled
      expect(control.enabled, true);

      // When: disable the control
      control.markAsDisabled();

      // Then: control status changes to disabled
      expect(control.disabled, true);
      expect(control.enabled, false);
      expect(control.status, ControlStatus.disabled);
    });

    test('Create control with disabled status', () {
      // Given: a disabled control
      final control = FormControl<dynamic>(disabled: true);

      // Expect: is disabled
      expect(control.disabled, true);
      expect(control.enabled, false);
      expect(control.status, ControlStatus.disabled);
    });

    test('Control disabled does not validate', () {
      // Given: a required control
      final control = FormControl<String>(validators: [Validators.required]);

      // When: disable the control
      control.markAsDisabled();

      // When: set value to control
      control.value = 'disabled control';

      // Expect: control is disabled
      expect(control.disabled, true);
      expect(control.status, ControlStatus.disabled);
    });

    test('Resets a control and sets initial value', () {
      // Given: a touched control with some default value
      final control = FormControl<String>(value: 'someValue', touched: true);

      // When: reset control with other initial value
      final initialValue = 'otherValue';
      control.reset(value: initialValue);

      // Expect: the control has initial value
      expect(control.value, initialValue);
      // And: control is untouched
      expect(control.touched, false);
    });

    test('Resets a control and sets initial value and disabled state', () {
      // Given: a touched control with some default value
      final control = FormControl<String>(value: 'someValue', touched: true);

      // When: reset control with other initial value and sets to disabled
      final initialValue = 'otherValue';
      control.reset(value: initialValue, disabled: true);

      // Then: the control has initial value
      expect(control.value, initialValue);
      // And: control is untouched
      expect(control.touched, false);
      // And: is disabled
      expect(control.disabled, true);
    });

    test('Resets a control to enable state', () {
      // Given: a disabled control
      final control = FormControl<String>(value: 'someValue', disabled: true);

      // When: reset control
      control.reset(disabled: false);

      // Then: the control is enabled
      expect(control.enabled, true);
    });

    test('Reset a control marks it as pristine', () {
      // Given: a control
      final control = FormControl<String>();

      // When: control is dirty
      control.markAsDirty();

      // And: reset the control
      control.reset();

      // Then: the control is pristine
      expect(control.pristine, true);
    });

    test('Reset a control and remove focus at the same time', () {
      // Given: a control
      final control = FormControl<String>();

      // When: control request focus
      control.focus();

      // Expect: control has focus
      expect(control.hasFocus, true, reason: 'control does not get focus');

      // When: reset the control and remove focus
      control.reset(removeFocus: true);

      // Then: the control does not have the focus
      expect(control.hasFocus, false, reason: 'control has focus');
    });

    test('Set value to a control programmatically does not marks it dirty', () {
      // Given: a control
      final control = FormControl<String>();

      // When: set a value
      control.value = 'some value';

      // Then: the control is pristine
      expect(control.pristine, true);
    });

    test('SetErrors marks control as dirty by default', () {
      // Given: a control
      final control = FormControl<String>();

      // When: set errors
      control.setErrors(<String, dynamic>{'someError': true});

      // Then: the control is dirty
      expect(control.dirty, true);
    });

    test('Set errors and keep the control as pristine', () {
      // Given: a control
      final control = FormControl<String>();

      // When: set errors and specify markAsDirty = false
      control.setErrors(<String, dynamic>{
        'someError': true,
      }, markAsDirty: false);

      // Then: the control is pristine
      expect(control.pristine, true);
    });

    test('Checks if control has error', () {
      // Given: a required and invalid control
      final control = FormControl<String>(validators: [Validators.required]);

      // Expect: control has Validators.required error
      expect(control.hasError(ValidationMessage.required), true);
    });

    test('Checks if control has error', () {
      // Given: a valid control
      final control = FormControl<String>();

      // Expect: control doesn't have Validators.required error
      expect(control.hasError(ValidationMessage.required), false);
    });

    test('Reports control error', () {
      // Given: a required and invalid control
      final control = FormControl<String>(validators: [Validators.required]);

      // When: get tha control error by errorCode
      final error = control.getError(ValidationMessage.required);

      // Then: the error is not null
      expect(error, true);
    });

    test('Patch control value', () {
      // Given: a control
      final control = FormControl<String>(value: 'John');

      // When: patch control value
      final patchedName = 'John Doe';
      control.patchValue(patchedName);

      // Then: control value is patched
      expect(control.value, patchedName);
    });

    test('FormControl call setValidators()', () {
      // Given: a control with an invalid email value
      final formControl = FormControl<String>(
        value: 'hello',
        validators: [Validators.email],
      );

      // Expect: the control is invalid
      expect(formControl.hasError(ValidationMessage.email), true);

      // When: setting new validators and update validity
      formControl.setValidators([Validators.minLength(6)]);
      formControl.updateValueAndValidity();

      // Then: old validators are not presents, only the new ones
      expect(formControl.validators.length, 1);
      expect(formControl.hasError(ValidationMessage.email), false);
      expect(formControl.hasError(ValidationMessage.minLength), true);
    });

    test('FormControl call setValidators() without auto validate', () {
      // Given: a control without validators
      final formControl = FormControl<String>();

      // Expect: the control is valid
      expect(formControl.hasErrors, false);
      expect(formControl.valid, true);

      // When: setting new validators without auto validate
      formControl.setValidators([Validators.required]);

      // Expect: the control is still valid
      expect(formControl.hasErrors, false);
      expect(formControl.valid, true);
    });

    test('FormControl call setValidators() with auto validate', () {
      // Given: a control without validators
      final formControl = FormControl<String>();

      // Expect: the control is valid
      expect(formControl.hasErrors, false);
      expect(formControl.valid, true);

      // When: setting new validators without auto validate
      formControl.setValidators([Validators.required], autoValidate: true);

      // Expect: the control is still valid
      expect(formControl.hasErrors, true);
      expect(formControl.hasError(ValidationMessage.required), true);
      expect(formControl.valid, false);
    });

    test('FormControl call clearValidators()', () {
      // Given: a control with a required value
      final formControl = FormControl<String>(
        validators: [Validators.required],
      );

      // Expect: the control is invalid
      expect(formControl.hasError(ValidationMessage.required), true);

      // When: clear validators
      formControl.clearValidators();
      formControl.updateValueAndValidity();

      // Then: control hasn't validators and control is valid
      expect(formControl.validators.isEmpty, true);
      expect(formControl.hasError(ValidationMessage.required), false);
    });

    test('FormControl call setAsyncValidators()', () {
      // Given: a control with an invalid email value
      final formControl = FormControl<String>();

      // Expect: the control has any async validator
      expect(formControl.asyncValidators.isEmpty, true);

      // When: setting new async validators
      formControl.setAsyncValidators([
        Validators.delegateAsync((control) => Future.value(null)),
      ]);

      // Then: a new async validator is added
      expect(formControl.asyncValidators.length, 1);
    });

    test('Test that markAsPending() change the status to PENDING.', () {
      // Given: a control with valid status.
      final control = FormControl<String>(value: 'Reactive Forms');

      // Expect: the control to be VALID and not PENDING.
      expect(control.valid, true);
      expect(control.pending, false);

      // When: I call markAsPending() method.
      control.markAsPending();

      // Then: the status is PENDING.
      expect(control.pending, true);
    });

    test(
      'Given a disabled control, when enabled and then reset, it is disabled',
      () {
        // Arrange
        final control = FormControl<String>(disabled: true);

        // Act
        control.markAsEnabled();
        control.reset();

        // Assert
        expect(control.disabled, true);
      },
    );
  });

  group('FormControl reset with initial value', () {
    test('resets to initial value if no argument is provided and initial value was not null', () {
      // Arrange
      final control = FormControl<String>(value: 'initial');
      control.updateValue('changed');

      // Act
      control.reset();

      // Assert
      expect(control.value, 'initial');
    });

    test('resets to initial value (null) if no argument is provided and initial value was null', () {
      // Arrange
      final control = FormControl<String>(value: null);
      control.updateValue('changed');

      // Act
      control.reset();

      // Assert
      expect(control.value, null);
    });

    test('resets to initial value (null) if no argument is provided and no initial value was specified (implicitly null)', () {
      // Arrange
      final control = FormControl<String>();
      control.updateValue('changed');

      // Act
      control.reset();

      // Assert
      expect(control.value, null);
    });

    test('resets to specified value when value argument is provided, ignoring initial value', () {
      // Arrange
      final control = FormControl<String>(value: 'initial');
      control.updateValue('changed');

      // Act
      control.reset(value: 'newValue');

      // Assert
      expect(control.value, 'newValue');
    });

    test('resets to initial value when value argument is null and initial value was not null', () {
      // Arrange
      final control = FormControl<String>(value: 'initial');
      control.updateValue('changed');

      // Act
      control.reset(value: null);

      // Assert
      expect(
        control.value,
        'initial',
      ); // Because nonNullable is true by default
    });

    test('resets to null if nonNullable is false', () {
      // Given: a control with an initial value and nonNullable as false
      final control = FormControl<String>(
        value: 'initialValue',
        nonNullable: false,
      );

      // When: set a new value
      control.value = 'changed value';

      // And: reset the control
      control.reset();

      // Then: control value is null
      expect(control.value, null);
    });

    test(
      'resets control to null if no value provided and nonNullable is false',
      () {
        // Arrange
        final control = FormControl<String>(nonNullable: false);
        control.value = 'changed value';

        // Act
        control.reset();

        // Assert
        expect(control.value, null); // Because no value provided
      },
    );
  });

  group('FormControl reset with overwriteDefaultValue', () {
    test('updates default value when overwriteDefaultValue is true', () {
      // Given: a control with an initial value
      final control = FormControl<String>(value: 'initial');

      // When: reset to a new value and ask to overwrite the default
      control.reset(value: 'newDefault', overwriteDefaultValue: true);

      // Then: current value is the new value
      expect(control.value, 'newDefault');
      // And: the default value property is updated
      expect(control.defaultValue, 'newDefault');

      // When: we make the control dirty again
      control.value = 'dirty value';

      // And: we reset without arguments
      control.reset();

      // Then: it resets to the NEW default value
      expect(control.value, 'newDefault');
    });

    test(
      'does not update default value when overwriteDefaultValue is false',
      () {
        // Given: a control with an initial value
        final control = FormControl<String>(value: 'initial');

        // When: reset with a specific value but do NOT overwrite default
        control.reset(value: 'tempValue', overwriteDefaultValue: false);

        // Then: value is the temporary value
        expect(control.value, 'tempValue');
        // And: default value remains the original one
        expect(control.defaultValue, 'initial');

        // When: we make the control dirty again
        control.value = 'dirty value';

        // And: we reset without arguments
        control.reset();

        // Then: it resets to the ORIGINAL default value
        expect(control.value, 'initial');
      },
    );

    test('updates default value to null when value is null and overwriteDefaultValue is true', () {
      // Given: a control with an initial value
      final control = FormControl<String>(value: 'initial');

      // When: reset to null and overwrite default
      control.reset(value: null, overwriteDefaultValue: true);

      // Then: value is null
      expect(control.value, null);
      // And: default value is null
      expect(control.defaultValue, null);
    });
  });

  group('FormControl markAsEnabled valueChanges', () {
    test('markAsDisabled and markAsEnabled emit statusChanged without valueChanges', () async {
      // Given: a control with a value
      final control = FormControl<String>(value: 'initial');
      final values = <String?>[];
      final statuses = <ControlStatus>[];

      final valueSub = control.valueChanges.listen(values.add);
      final statusSub = control.statusChanged.listen(statuses.add);
      addTearDown(() async {
        await valueSub.cancel();
        await statusSub.cancel();
      });

      // When: disable and re-enable the control
      control.markAsDisabled();
      control.markAsEnabled();
      await pumpEventQueue();

      // Then: status changes emit, value changes do not
      expect(statuses, [ControlStatus.disabled, ControlStatus.valid]);
      expect(values, isEmpty);
    });

    test('markAsEnabled on child does not emit child valueChanges but notifies parent', () async {
      // Given: a form group with a disabled child control
      final child = FormControl<String>(value: 'initial', disabled: true);
      final form = FormGroup({'field': child});
      final childValues = <String?>[];
      final formValues = <Map<String, Object?>?>[];

      final childSub = child.valueChanges.listen(childValues.add);
      final formSub = form.valueChanges.listen(formValues.add);
      addTearDown(() async {
        await childSub.cancel();
        await formSub.cancel();
      });

      // When: enable the child control
      child.markAsEnabled();
      await pumpEventQueue();

      // Then: child does not emit valueChanges, parent emits updated map
      expect(childValues, isEmpty);
      expect(formValues, [
        {'field': 'initial'},
      ]);
    });
  });
}
