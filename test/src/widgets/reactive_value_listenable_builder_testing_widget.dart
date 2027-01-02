// ignore_for_file: deprecated_member_use_from_same_package

import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

class ReactiveValueListenableTestingWidget extends StatelessWidget {
  final FormGroup form;

  const ReactiveValueListenableTestingWidget({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Material(
        child: ReactiveForm(
          formGroup: form,
          child: ReactiveValueListenableBuilder<String>(
            formControlName: 'name',
            builder: (context, control, child) {
              return Text(control.value ?? '');
            },
          ),
        ),
      ),
    );
  }
}
