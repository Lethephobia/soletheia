import 'package:application/account.dart';
import 'package:application/network.dart';

typedef TokenBalanceQuery = ({
  AccountAddress owner,
  Cluster cluster,
  RpcEndpoint endpoint,
});
