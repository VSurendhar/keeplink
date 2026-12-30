/// Never changes the link: callers save it as the user entered it.
class LinkValidator {
  /// Blocked schemes stop working once saved, embed data or run code. `file`
  /// links are accepted as a note of where something lives.
  static const _blockedSchemes = {
    'blob',
    'content',
    'asset',
    'resource',
    'android.resource',
    'data',
    'javascript',
  };

  static const _networkSchemes = {
    'http',
    'https',
    'ws',
    'wss',
    'ftp',
    'ftps',
    'sftp',
  };

  static final _schemePattern = RegExp(r'^([a-zA-Z][a-zA-Z0-9+.-]*):');
  static final _portPattern = RegExp(r'^\d+(/|$)');
  static final _phoneSeparators = RegExp(r'[\s\-().]');
  static final _phonePattern = RegExp(r'^\+?\d+$');
  static final _geoPattern = RegExp(r'^-?\d+(\.\d+)?,-?\d+(\.\d+)?');

  static final _hostLabelPattern = RegExp(r'^[\p{L}\p{N}_-]+$', unicode: true);

  static final _invalidWindowsPathChars = RegExp(r'[<>:"|?*\x00-\x1F]');

  static final _uncPathPattern = RegExp(r'^\\\\[^\\/]+\\[^\\/]+');

  /// `//` is excluded: it starts a link without a scheme.
  static final _unixPathPattern = RegExp(r'^(/[^/]|~/.)');

  static final _controlChars = RegExp(r'[\x00-\x1F]');

  /// Text without a scheme is checked as `https`. A one-letter scheme is a
  /// Windows drive; unblocked unknown schemes are app deep links.
  static bool isValid(String input) {
    final text = input.trim();
    if (text.isEmpty) return false;
    if (text.startsWith(r'\\')) return _isValidUncPath(text);
    if (_unixPathPattern.hasMatch(text)) return !_controlChars.hasMatch(text);

    final scheme = _schemeOf(text);
    if (scheme == null) {
      return _isValidNetworkLink('https://$text', isBareText: true);
    }
    if (scheme.length == 1) return _isValidWindowsPath(text);
    if (scheme == 'file') return _isValidFileLink(text);
    if (_blockedSchemes.contains(scheme)) return false;
    if (_networkSchemes.contains(scheme)) {
      return _isValidNetworkLink(text, isBareText: false);
    }

    final rest = text.substring(scheme.length + 1);
    return switch (scheme) {
      'mailto' => rest.contains('@'),
      'tel' || 'sms' => _isValidPhone(rest),
      'geo' => _geoPattern.hasMatch(rest),
      _ => rest.isNotEmpty,
    };
  }

  /// `localhost:3000` is a host and port, while `com.example.app:/callback` is
  /// a scheme.
  static String? _schemeOf(String text) {
    final scheme = _schemePattern.firstMatch(text)?.group(1);
    if (scheme == null) return null;
    final isHostAndPort = _portPattern.hasMatch(
      text.substring(scheme.length + 1),
    );
    return isHostAndPort ? null : scheme.toLowerCase();
  }

  static bool _isValidNetworkLink(String text, {required bool isBareText}) {
    final uri = Uri.tryParse(text);
    return uri != null && _isValidHost(uri.host, isBareText: isBareText);
  }

  /// A bare word needs a dot (except `localhost`), so `notes` isn't taken as a
  /// link. [Uri] percent-encodes non-ASCII hosts, so decode first.
  static bool _isValidHost(String host, {required bool isBareText}) {
    if (host.contains(':')) return true;
    final String decoded;
    try {
      decoded = Uri.decodeComponent(host);
    } on ArgumentError {
      return false;
    }
    final labels = decoded.split('.');
    if (isBareText && labels.length < 2 && decoded != 'localhost') {
      return false;
    }
    return labels.every(_hostLabelPattern.hasMatch);
  }

  static bool _isValidWindowsPath(String text) {
    final path = text.substring(2);
    return (path.startsWith(r'\') || path.startsWith('/')) &&
        !_invalidWindowsPathChars.hasMatch(path);
  }

  static bool _isValidUncPath(String text) =>
      _uncPathPattern.hasMatch(text) &&
      !_invalidWindowsPathChars.hasMatch(text.substring(2));

  static bool _isValidFileLink(String text) {
    final path = Uri.tryParse(text)?.path ?? '';
    return path.isNotEmpty && path != '/';
  }

  static bool _isValidPhone(String rest) {
    final queryStart = rest.indexOf('?');
    final numberPart = queryStart == -1 ? rest : rest.substring(0, queryStart);
    return _phonePattern.hasMatch(numberPart.replaceAll(_phoneSeparators, ''));
  }
}
