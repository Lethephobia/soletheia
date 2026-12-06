import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

class ProgramIdlErrorList extends StatelessWidget {
  const ProgramIdlErrorList({super.key, required this.errors});

  final List<ProgramIdlErrorCode> errors;

  @override
  Widget build(BuildContext context) {
    return SliverList.builder(
      itemCount: errors.length,
      itemBuilder: (context, index) {
        final error = errors[index];
        final message = error.msg;
        return ListTile(
          leading: Text(error.code.toString()),
          title: Text(error.name),
          subtitle: message == null ? null : Text(message),
        );
      },
    );
  }
}
