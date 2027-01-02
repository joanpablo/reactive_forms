// Copyright 2020 Joan Pablo Jimenez Milian. All rights reserved.
// Use of this source code is governed by the MIT license that can be
// found in the LICENSE file.

import 'package:reactive_forms/reactive_forms.dart';

/// Base sealed class for all events emitted by [AbstractControl.events].
sealed class ControlEvent<T> {
  /// The control that emitted this event.
  final AbstractControl<T> source;

  /// Creates a [ControlEvent] emitted by [source].
  const ControlEvent(this.source);
}

/// Emitted when a control's value changes.
final class ValueChangeEvent<T> extends ControlEvent<T> {
  /// The updated value of the control.
  final T? value;

  /// Creates a [ValueChangeEvent].
  const ValueChangeEvent(super.source, this.value);
}

/// Emitted when a control's validation status changes.
final class StatusChangeEvent<T> extends ControlEvent<T> {
  /// The updated validation status of the control.
  final ControlStatus status;

  /// Creates a [StatusChangeEvent].
  const StatusChangeEvent(super.source, this.status);
}

/// Emitted when a control's touched state changes.
final class TouchedChangeEvent<T> extends ControlEvent<T> {
  /// The updated touched state of the control.
  final bool touched;

  /// Creates a [TouchedChangeEvent].
  const TouchedChangeEvent(super.source, this.touched);
}

/// Emitted when a control's pristine state changes.
final class PristineChangeEvent<T> extends ControlEvent<T> {
  /// The updated pristine state of the control.
  final bool pristine;

  /// Creates a [PristineChangeEvent].
  const PristineChangeEvent(super.source, this.pristine);
}

/// Emitted when a control is reset.
final class ResetEvent<T> extends ControlEvent<T> {
  /// The value of the control after resetting.
  final T? value;

  /// Creates a [ResetEvent].
  const ResetEvent(super.source, this.value);
}

/// Emitted when a [FormControl]'s focus state changes.
final class FocusChangeEvent<T> extends ControlEvent<T> {
  /// Whether the control currently has focus.
  final bool hasFocus;

  /// Creates a [FocusChangeEvent].
  const FocusChangeEvent(super.source, this.hasFocus);
}

/// Emitted when controls are added to or removed from a [FormControlCollection].
final class CollectionChangeEvent<T> extends ControlEvent<T> {
  /// An unmodifiable snapshot of the collection's controls.
  final List<AbstractControl<Object?>> controls;

  /// Creates a [CollectionChangeEvent].
  const CollectionChangeEvent(super.source, this.controls);
}

/// Convenience extensions for filtering [AbstractControl.events].
extension ControlEventStreamExtension<T> on Stream<ControlEvent<T>> {
  /// Filters this stream to events of type [E].
  Stream<E> whereEvent<E extends ControlEvent<dynamic>>() =>
      where((event) => event is E).cast<E>();

  /// Emits only the values from [ValueChangeEvent]s with [T] inferred.
  Stream<T?> get values =>
      whereEvent<ValueChangeEvent<T>>().map((event) => event.value);
}
