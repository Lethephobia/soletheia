import 'package:material_ui/material_ui.dart';

class ProgramIdlNameList extends StatelessWidget {
  const ProgramIdlNameList({super.key, required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    return SliverList.builder(
      itemCount: names.length,
      itemBuilder: (context, index) => ListTile(title: Text(names[index])),
    );
  }
}
