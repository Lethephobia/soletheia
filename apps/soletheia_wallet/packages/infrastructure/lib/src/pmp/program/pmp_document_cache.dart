import 'dart:async';

import 'package:http/http.dart' as http;

import 'pmp_document_bytes.dart';

/// HTTP validators belong to the URL and the lifetime of its metadata watch.
class PmpDocumentCache {
  PmpDocumentCache(this.client, this.timeout);

  final http.Client client;
  final Duration timeout;
  final _entries = <Uri, ({String text, String? etag, String? lastModified})>{};

  void retain(Set<Uri> urls) {
    _entries.removeWhere((uri, _) => !urls.contains(uri));
  }

  Future<String?> read(Uri uri) {
    final abort = Completer<void>();
    return _read(uri, abort.future).timeout(
      timeout,
      onTimeout: () {
        abort.complete();
        throw TimeoutException('PMP document request timed out', timeout);
      },
    );
  }

  Future<String?> _read(Uri uri, Future<void> abort) async {
    final previous = _entries[uri];
    final request = http.AbortableRequest('GET', uri, abortTrigger: abort);
    if (previous?.etag case final etag?) {
      request.headers['If-None-Match'] = etag;
    }
    if (previous?.lastModified case final date?) {
      request.headers['If-Modified-Since'] = date;
    }
    final response = await client.send(request);
    if (response.statusCode == 304 && previous != null) {
      await response.stream.drain<void>();
      return previous.text;
    }
    if (response.statusCode != 200) {
      await response.stream.listen(null).cancel();
      if (response.statusCode == 404 || response.statusCode == 410) {
        _entries.remove(uri);
        return null;
      }
      throw http.ClientException(
        'PMP document HTTP ${response.statusCode}',
        uri,
      );
    }
    final bytes = PmpDocumentBytes();
    await for (final chunk in response.stream) {
      bytes.add(chunk);
    }
    final text = bytes.decode();
    if (response.headers['cache-control']?.toLowerCase().contains('no-store') ??
        false) {
      _entries.remove(uri);
    } else {
      _entries[uri] = (
        text: text,
        etag: response.headers['etag'],
        lastModified: response.headers['last-modified'],
      );
    }
    return text;
  }
}
