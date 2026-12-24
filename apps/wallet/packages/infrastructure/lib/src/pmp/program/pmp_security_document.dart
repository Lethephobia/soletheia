import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/program.dart';

import 'pmp_record.dart';

abstract final class PmpSecurityDocument {
  static ProgramMetadata? decode(
    PmpRecord record,
    String address,
    String text,
  ) {
    final fields = jsonDecode(text);
    if (fields is! Map<String, dynamic>) return null;
    String? string(String key) {
      final value = fields[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    Uri? uri(String key) {
      final value = string(key);
      if (value == null) return null;
      final uri = Uri.tryParse(value);
      return uri != null && uri.hasScheme ? uri : null;
    }

    List<String> strings(String key) {
      return switch (fields[key]) {
        final List<dynamic> values => values.whereType<String>().toList(),
        final String value =>
          value
              .split(',')
              .map((part) => part.trim())
              .where((part) => part.isNotEmpty)
              .toList(),
        _ => const [],
      };
    }

    ProgramMetadataUri? link(String key) {
      final value = uri(key);
      return value == null ? null : ProgramMetadataUri(value);
    }

    final logo = uri('logo');
    final name = string('name');
    final description = string('description');
    return ProgramMetadata(
      address: AccountAddress.fromBase58(address),
      authority: record.authority,
      mutable: record.mutable,
      name: name == null ? null : ProgramName(name),
      logo: logo == null ? null : ProgramLogoUri(logo),
      description: description == null ? null : ProgramDescription(description),
      notification: string('notification'),
      sdk: link('sdk'),
      projectUrl: link('project_url'),
      contacts: strings('contacts'),
      policy: link('policy'),
      preferredLanguages: strings('preferred_languages'),
      encryption: string('encryption'),
      sourceCode: link('source_code'),
      sourceRelease: string('source_release'),
      sourceRevision: string('source_revision'),
      auditors: strings('auditors'),
      acknowledgements: string('acknowledgements'),
      expiry: string('expiry'),
      version: string('version'),
    );
  }
}
