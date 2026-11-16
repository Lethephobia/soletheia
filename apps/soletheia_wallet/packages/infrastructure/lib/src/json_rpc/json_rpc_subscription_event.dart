sealed class JsonRpcSubscriptionEvent<K, T> {
  const JsonRpcSubscriptionEvent();
}

final class JsonRpcSubscriptionsReady<K, T>
    extends JsonRpcSubscriptionEvent<K, T> {
  const JsonRpcSubscriptionsReady();
}

final class JsonRpcNotification<K, T> extends JsonRpcSubscriptionEvent<K, T> {
  const JsonRpcNotification(this.key, this.result);
  final K key;
  final T result;
}
