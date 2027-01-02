// Copyright 2020 Joan Pablo Jimenez Milian. All rights reserved.
// Use of this source code is governed by the MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:reactive_forms/reactive_forms.dart';

/// A widget that listens to [AbstractControl.events] and rebuilds when a
/// matching event is emitted.
///
/// When [rebuildWhen] is omitted, the widget rebuilds for any [ControlEvent].
/// Use [ReactiveEventBuilder.value] or [ReactiveEventBuilder.status] for the
/// common value-only and status-only cases.
class ReactiveEventBuilder<T> extends StatefulWidget {
  /// The name of the control bound to this widget.
  final String? formControlName;

  /// The control bound to this widget.
  final AbstractControl<T>? formControl;

  /// Optionally child widget that does not depend on the control state.
  final Widget? child;

  /// Builds the widget tree for the current state of the control.
  final ReactiveEventWidgetBuilder<T> builder;

  /// Optional predicate that decides whether an emitted event triggers a
  /// rebuild. Defaults to rebuilding on every event.
  final ControlEventFilter<T>? rebuildWhen;

  /// Creates an instance of [ReactiveEventBuilder].
  ///
  /// Must provide a [formControlName] or a [formControl] but not both
  /// at the same time.
  const ReactiveEventBuilder({
    super.key,
    required this.builder,
    this.formControlName,
    this.formControl,
    this.rebuildWhen,
    this.child,
  }) : assert(
         (formControlName != null && formControl == null) ||
             (formControlName == null && formControl != null),
         'Must provide a formControlName or a formControl, but not both at the same time.',
       );

  /// Creates a [ReactiveEventBuilder] that rebuilds only on [ValueChangeEvent]s.
  const ReactiveEventBuilder.value({
    super.key,
    required this.builder,
    this.formControlName,
    this.formControl,
    this.child,
  }) : rebuildWhen = _isValueEvent,
       assert(
         (formControlName != null && formControl == null) ||
             (formControlName == null && formControl != null),
         'Must provide a formControlName or a formControl, but not both at the same time.',
       );

  /// Creates a [ReactiveEventBuilder] that rebuilds only on [StatusChangeEvent]s.
  const ReactiveEventBuilder.status({
    super.key,
    required this.builder,
    this.formControlName,
    this.formControl,
    this.child,
  }) : rebuildWhen = _isStatusEvent,
       assert(
         (formControlName != null && formControl == null) ||
             (formControlName == null && formControl != null),
         'Must provide a formControlName or a formControl, but not both at the same time.',
       );

  static bool _isValueEvent(ControlEvent<Object?> event) =>
      event is ValueChangeEvent;

  static bool _isStatusEvent(ControlEvent<Object?> event) =>
      event is StatusChangeEvent;

  @override
  State<ReactiveEventBuilder<T>> createState() =>
      _ReactiveEventBuilderState<T>();
}

class _ReactiveEventBuilderState<T> extends State<ReactiveEventBuilder<T>> {
  AbstractControl<T>? _control;
  StreamSubscription<ControlEvent<T>>? _subscription;

  @override
  void didChangeDependencies() {
    _syncControl();
    super.didChangeDependencies();
  }

  @override
  void didUpdateWidget(ReactiveEventBuilder<T> oldWidget) {
    _syncControl();
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _syncControl() {
    final newControl = _resolveControl();
    if (_control != newControl) {
      _subscription?.cancel();
      _control = newControl;
      _subscription = _control!.events.listen(_onControlEvent);
    }
  }

  AbstractControl<T> _resolveControl() {
    if (widget.formControl != null) {
      return widget.formControl!;
    }

    final form = ReactiveForm.of(context, listen: false);
    if (form == null || form is! FormControlCollection) {
      throw FormControlParentNotFoundException(widget);
    }

    final collection = form as FormControlCollection;
    return collection.control(widget.formControlName!) as AbstractControl<T>;
  }

  void _onControlEvent(ControlEvent<T> event) {
    if (widget.rebuildWhen?.call(event) ?? true) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _control!, widget.child);
  }
}
