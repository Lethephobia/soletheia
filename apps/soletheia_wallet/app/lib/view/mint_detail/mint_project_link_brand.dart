enum MintProjectLinkBrand {
  x({
    'x.com',
    'www.x.com',
    'twitter.com',
    'www.twitter.com',
    'mobile.twitter.com',
  }),
  telegram({'t.me', 'telegram.me', 'www.telegram.me'}),
  discord({'discord.com', 'www.discord.com', 'discord.gg', 'discordapp.com'}),
  github({'github.com', 'www.github.com'});

  const MintProjectLinkBrand(this._hosts);

  static final _handle = RegExp(r'^[a-zA-Z0-9_]+$');
  static final _slug = RegExp(r'^[a-zA-Z0-9_-]+$');
  static final _repository = RegExp(r'^[a-zA-Z0-9_.-]+$');

  final Set<String> _hosts;

  bool matches(Uri uri) {
    return uri.scheme == 'https' &&
        uri.userInfo.isEmpty &&
        uri.port == 443 &&
        _hosts.contains(uri.host);
  }

  String? labelFor(Uri uri) {
    if (!matches(uri)) return null;
    final List<String> parts;
    try {
      parts = uri.pathSegments;
    } on FormatException {
      return uri.host;
    }
    final first = parts.firstOrNull;
    if (first == null || first.isEmpty) return uri.host;
    final key = first.toLowerCase();
    switch (this) {
      case x:
        const reserved = {
          'i',
          'intent',
          'search',
          'home',
          'explore',
          'share',
          'settings',
          'messages',
          'notifications',
          'login',
          'signup',
          'hashtag',
        };
        if (reserved.contains(key) || !_handle.hasMatch(first)) return uri.host;
        return '@$first';
      case telegram:
        const reserved = {
          'joinchat',
          'share',
          'addstickers',
          'proxy',
          'c',
          's',
        };
        final name = key == 's' && parts.length > 1 ? parts[1] : first;
        if (reserved.contains(name.toLowerCase()) || !_handle.hasMatch(name)) {
          return uri.host;
        }
        return '@$name';
      case discord:
        final code = switch (parts) {
          [final code, ...] when uri.host == 'discord.gg' => code,
          ['invite', final code, ...] => code,
          _ => null,
        };
        return code != null && _slug.hasMatch(code) ? code : uri.host;
      case github:
        const reserved = {
          'orgs',
          'users',
          'settings',
          'login',
          'signup',
          'search',
          'topics',
          'explore',
          'marketplace',
          'features',
          'sponsors',
        };
        if (reserved.contains(key) || !_slug.hasMatch(first)) return uri.host;
        if (parts.length < 2 || parts[1].isEmpty) return first;
        final repo = parts[1];
        return _repository.hasMatch(repo) ? '$first/$repo' : uri.host;
    }
  }
}
