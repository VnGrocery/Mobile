import 'package:flutter/foundation.dart';

import 'package:vngrocery/core/network/api_client.dart';

/// Turns any image/media reference returned by the server (HTTP URL, localhost
/// IPFS gateway URL, `ipfs://CID`, or bare IPFS CID) into a URL reachable from
/// the current device/emulator.
String? resolveMediaUrl(String? raw, {String? apiBaseUrl}) {
  final trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty || trimmed.startsWith('sha256:')) {
    return null;
  }

  final base = _normalizeBase(apiBaseUrl ?? ApiClient.defaultBaseUrl);

  if (trimmed.startsWith('ipfs://')) {
    final cidPath = trimmed.substring('ipfs://'.length).replaceFirst(RegExp(r'^/+'), '');
    if (cidPath.isEmpty) return null;
    return '$base/v1/media/ipfs/$cidPath';
  }

  if (_looksLikeBareCid(trimmed)) {
    return '$base/v1/media/ipfs/$trimmed';
  }

  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      final isLocalHost =
          uri.host == '127.0.0.1' ||
          uri.host == 'localhost' ||
          uri.host == '10.0.2.2';
      if (isLocalHost && uri.path.startsWith('/ipfs/')) {
        final cidPath = uri.path.substring('/ipfs/'.length);
        if (cidPath.isNotEmpty) {
          return '$base/v1/media/ipfs/$cidPath';
        }
      }
      if (isLocalHost && defaultTargetPlatform == TargetPlatform.android) {
        return uri.replace(host: '10.0.2.2').toString();
      }
    }
    return trimmed;
  }

  if (trimmed.startsWith('/v1/')) {
    return '$base$trimmed';
  }

  return null;
}

String _normalizeBase(String url) {
  var value = url.trim();
  while (value.endsWith('/')) {
    value = value.substring(0, value.length - 1);
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    value = value
        .replaceFirst('://127.0.0.1:', '://10.0.2.2:')
        .replaceFirst('://localhost:', '://10.0.2.2:');
  }
  return value;
}

/// Extracts a bare IPFS CID from a gateway URL, API proxy URL, `ipfs://` URI,
/// or bare CID string so records store clean CIDs instead of host-bound URLs.
String extractIpfsCid(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('ipfs://')) {
    return trimmed.substring('ipfs://'.length).replaceFirst(RegExp(r'^/+'), '');
  }
  if (_looksLikeBareCid(trimmed)) {
    return trimmed;
  }
  final uri = Uri.tryParse(trimmed);
  if (uri != null) {
    if (uri.path.startsWith('/ipfs/')) {
      return uri.path.substring('/ipfs/'.length).replaceFirst(RegExp(r'^/+'), '');
    }
    if (uri.path.startsWith('/v1/media/ipfs/')) {
      return uri.path
          .substring('/v1/media/ipfs/'.length)
          .replaceFirst(RegExp(r'^/+'), '');
    }
  }
  return trimmed;
}

bool _looksLikeBareCid(String value) {
  if (value.contains(' ') || value.contains('://')) return false;
  final head = value.split('/').first;
  if (head.startsWith('Qm') && head.length >= 46) return true;
  if ((head.startsWith('bafy') || head.startsWith('bafk')) && head.length >= 40) {
    return true;
  }
  return false;
}
