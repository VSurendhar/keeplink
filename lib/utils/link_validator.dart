/// Checks whether a link typed or shared by the user can be saved.
/// It never changes the link: callers save it as the user entered it.
class LinkValidator {
  /// Links that stop working once saved (`blob`, `content`, `asset`,
  /// `android.resource`), embed data instead of pointing to it (`data`), or
  /// run code when opened (`javascript`). File paths and `file` links are
  /// accepted: the user may save them as a note of where something lives,
  /// even if the app can't open them.
  static const _blockedSchemes = {
    'blob',
    'content',
    'asset',
    'resource',
    'android.resource',
    'data',
    'javascript',
  };

  /// Schemes that point to a host on the network.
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

  /// One dot-separated part of a host name, such as `example` or `münchen`.
  static final _hostLabelPattern = RegExp(r'^[\p{L}\p{N}_-]+$', unicode: true);

  /// Characters Windows does not allow in a path after the drive letter.
  static final _invalidWindowsPathChars = RegExp(r'[<>:"|?*\x00-\x1F]');

  /// A Windows network path: `\\server\share`, optionally followed by more.
  static final _uncPathPattern = RegExp(r'^\\\\[^\\/]+\\[^\\/]+');

  /// A Mac or Linux path from the root (`/home/me`) or the home folder
  /// (`~/Documents`). `//` is excluded: it starts a link without a scheme.
  static final _unixPathPattern = RegExp(r'^(/[^/]|~/.)');

  /// Invisible control characters, which no real path contains.
  static final _controlChars = RegExp(r'[\x00-\x1F]');

  /// Returns true if [input] is a link that can be saved.
  ///
  /// Text without a scheme is checked as an `https` link. A one-letter scheme
  /// is a Windows drive, such as `C:\Users`, and `\\server\share` is a
  /// Windows network path. Text starting with `/` or `~/` is a Mac or Linux
  /// path. Any other scheme not blocked is an app deep link.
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

  /// Returns the lowercased scheme, or null when [text] has none.
  /// `example.com:8080` and `localhost:3000` are a host and port, not a
  /// scheme, while `com.example.app:/callback` is a deep link scheme.
  static String? _schemeOf(String text) {
    final scheme = _schemePattern.firstMatch(text)?.group(1);
    if (scheme == null) return null;
    final isHostAndPort = _portPattern.hasMatch(
      text.substring(scheme.length + 1),
    );
    return isHostAndPort ? null : scheme.toLowerCase();
  }

  /// True when [text] parses as a URL with a valid host. [isBareText] is true
  /// when the user typed no scheme, see [_isValidHost].
  static bool _isValidNetworkLink(String text, {required bool isBareText}) {
    final uri = Uri.tryParse(text);
    return uri != null && _isValidHost(uri.host, isBareText: isBareText);
  }

  /// True when each dot-separated part of [host] is non-empty letters,
  /// digits, `-` or `_`, which rejects relative paths such as `..` and hosts
  /// with spaces. An IPv6 address (`[::1]`) is already checked by [Uri].
  ///
  /// With a typed scheme, a host without a dot, such as `localhost` or
  /// `intranet`, is fine. For [isBareText] a dot is required (except for
  /// `localhost`), so a single word like `notes` isn't taken as a link.
  /// Non-ASCII hosts arrive percent-encoded from [Uri], so they are decoded
  /// first.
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

  /// True for an absolute Windows path such as `C:\Users\me` or
  /// `c:/Users/me`. Drive-relative paths (`C:Users`) and paths with
  /// characters Windows forbids are rejected.
  static bool _isValidWindowsPath(String text) {
    final path = text.substring(2);
    return (path.startsWith(r'\') || path.startsWith('/')) &&
        !_invalidWindowsPathChars.hasMatch(path);
  }

  /// True for a Windows network path such as `\\server\share\a.txt`, as long
  /// as it has no characters Windows forbids.
  static bool _isValidUncPath(String text) =>
      _uncPathPattern.hasMatch(text) &&
      !_invalidWindowsPathChars.hasMatch(text.substring(2));

  /// True for a `file` link with a path, such as `file:///C:/Users/me`,
  /// `file:///sdcard/a.txt` or `file://server/share/a.txt`. Rejects `file:`,
  /// `file://` and `file:///` with no path.
  static bool _isValidFileLink(String text) {
    final path = Uri.tryParse(text)?.path ?? '';
    return path.isNotEmpty && path != '/';
  }

  /// True when the number, ignoring separators and any `?` query such as an
  /// `sms` body, is digits with an optional leading `+`.
  static bool _isValidPhone(String rest) {
    final queryStart = rest.indexOf('?');
    final numberPart = queryStart == -1 ? rest : rest.substring(0, queryStart);
    return _phonePattern.hasMatch(numberPart.replaceAll(_phoneSeparators, ''));
  }
}
