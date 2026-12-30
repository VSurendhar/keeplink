// ignore_for_file: avoid_print

import 'dart:io';

import 'link_validator.dart';

const _cases = <String, bool>{
  'https://example.com/page': true,
  'http://example.com': true,
  'HTTPS://Example.COM/Path': true,
  'https://example.com/': true,
  'https://example.com/#': true,
  'https://example.com/page#section': true,
  'https://example.com/search?q=dart&page=2': true,
  'https://example.com:8443/x': true,
  'https://user@example.com': true,
  'ftp://files.example.com/a.zip': true,
  'wss://socket.example.com': true,
  '  https://example.com  ': true,

  'example.com': true,
  'babies.com': true,
  'www.example.com/page': true,
  'Example.COM/': true,
  'example.com:8080': true,
  'example.com:8080/x': true,
  'my_site.blogspot.com': true,
  '192.168.1.1': true,
  'münchen.de': true,

  'https://localhost': true,
  'https://localhost/user/1234': true,
  'http://localhost:3000/api': true,
  'localhost': true,
  'localhost:3000': true,
  'http://intranet/wiki': true,
  'https://[::1]:8080/': true,
  'notes': false, // A bare word without a scheme is not a link.
  'intranet/wiki': false,

  'example .com': false,
  'https://example .com': false,
  'a..b.com': false,
  '.example.com': false,
  'example.com.': false,
  'http://': false,
  'https://': false,

  r'C:\ProgramData\vsure\Postman\packages\SquirrelTemp': true,
  r'c:\Users\me': true,
  'D:/Projects/app': true,
  r'C:\': true,
  'file:///C:/Users/me': true,
  'FILE:///c:/Program%20Files/app': true,
  r'\\server\share\a.txt': true,
  r'\\server\share': true,
  r'\\server': false,
  r'\\server\': false,
  r'\\server\share\a|b': false,

  '/home/me/notes.md': true,
  '/Users/me/Documents/report.pdf': true,
  '/path': true, // Also a website-relative URL; accepted as a file path.
  '~/Documents': true,
  '/': false,
  '~': false,
  '~/': false,
  '/home/me\x0Bnotes': false,

  'file:///sdcard/a.txt': true,
  'file://server/share/a.txt': true,
  'file:///home/me/notes.md': true,
  'file:': false,
  'file://': false,
  'file:///': false,
  'C:Users': false,
  'C:': false,
  r'C:\a|b': false,
  'C:\\ProgramData\x0Bsure': false,

  'path/to/page': false,
  './page': false,
  '../x': false,
  '?q=1': false,
  '#frag': false,
  '//example.com/x': false,

  '': false,
  '   ': false,

  'data:text/html,hi': false,
  'data:image/png;base64,iVBORw0KGgo=': false,
  'DATA:x': false,
  'blob:https://example.com/uuid': false,
  'javascript:alert(1)': false,
  'JavaScript:alert(1)': false,
  ' javascript:alert(1)': false,
  'java\tscript:alert(1)': false,
  'java\nscript:alert(1)': false,

  'content://media/external/images/1': false,
  'asset:///flutter_assets/a.png': false,
  'resource://foo': false,
  'android.resource://com.example/raw/a': false,

  'myapp://open/item/1': true,
  'intent://scan/#Intent;scheme=zxing;end': true,
  'whatsapp://send?text=hi': true,
  'fb://profile/123': true,
  'com.example.app:/oauth/callback': true,
  'com.example.app://callback': true,
  'myapp:': false,

  'mailto:someone@example.com': true,
  'mailto:someone': false,
  'tel:+1 (555) 123-4567': true,
  'tel:abc': false,
  'sms:+15551234567?body=hi': true,
  'geo:37.78,-122.41': true,
  'geo:somewhere': false,
};

void main() {
  var failures = 0;
  for (final MapEntry(key: input, value: expected) in _cases.entries) {
    final actual = LinkValidator.isValid(input);
    if (actual == expected) continue;
    failures++;
    print('FAIL ${_show(input)}\n  expected: $expected\n  actual:   $actual');
  }
  print('${_cases.length - failures}/${_cases.length} passed');
  if (failures > 0) exitCode = 1;
}

String _show(String text) =>
    "'${text.replaceAll('\t', r'\t').replaceAll('\n', r'\n')}'";
