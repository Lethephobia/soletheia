import 'package:application/application.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sqlite.dart';

part 'unit_of_work_factory.g.dart';

@Riverpod(keepAlive: true)
UnitOfWorkFactory unitOfWorkFactory(Ref ref) {
  return SqliteUnitOfWorkFactory(ref.watch(walletDatabaseProvider));
}
