/// Tags created by "Initialize Database Setup" in Developer Options.
const List<String> seedTagNames = [
  'flutter',
  'dart',
  'mobile',
  'database',
  'tutorial',
];

/// Links created by "Initialize Database Setup" in Developer Options, keyed by
/// the name of their folder: 10 folders with 50 links in total.
///
/// Titles and URLs must be unique, as in the database. The folder sizes vary,
/// and some names and URLs are long, to cover every look of a folder card.
const Map<String, List<({String title, String urlString})>>
seedLinksByFolder = {
  'Flutter Resources': [
    (title: 'Flutter', urlString: 'https://flutter.dev'),
    (title: 'Dart', urlString: 'https://dart.dev'),
    (title: 'pub.dev', urlString: 'https://pub.dev'),
    (title: 'Flutter API', urlString: 'https://api.flutter.dev'),
    (title: 'Flutter Docs', urlString: 'https://docs.flutter.dev'),
    (title: 'DartPad', urlString: 'https://dartpad.dev'),
    (title: 'Bloc', urlString: 'https://bloclibrary.dev'),
    (
      title: 'Flutter on GitHub',
      urlString: 'https://github.com/flutter/flutter',
    ),
  ],
  'Database Resources': [
    (title: 'Floor', urlString: 'https://pub.dev/packages/floor'),
    (title: 'SQLite', urlString: 'https://sqlite.org'),
    (title: 'PostgreSQL', urlString: 'https://www.postgresql.org'),
    (title: 'MySQL', urlString: 'https://www.mysql.com'),
    (title: 'MongoDB', urlString: 'https://www.mongodb.com'),
    (title: 'Redis', urlString: 'https://redis.io'),
    (title: 'Use The Index, Luke', urlString: 'https://use-the-index-luke.com'),
    (title: 'DB-Engines', urlString: 'https://db-engines.com'),
  ],
  'Design Inspiration': [
    (title: 'UX Collective', urlString: 'https://uxdesign.cc'),
    (title: 'Dribbble', urlString: 'https://dribbble.com'),
    (title: 'Behance', urlString: 'https://www.behance.net'),
    (title: 'Mobbin', urlString: 'https://mobbin.com'),
    (title: 'Awwwards', urlString: 'https://www.awwwards.com'),
    (title: 'Material Design', urlString: 'https://m3.material.io'),
    (title: 'Laws of UX', urlString: 'https://lawsofux.com'),
  ],
  'Articles & Essays': [
    (title: 'Medium', urlString: 'https://medium.com'),
    (
      title: 'Paul Graham Essays',
      urlString: 'https://paulgraham.com/articles.html',
    ),
    (title: 'Aeon', urlString: 'https://aeon.co'),
    (title: 'Longreads', urlString: 'https://longreads.com'),
    (title: 'Martin Fowler', urlString: 'https://martinfowler.com'),
    (title: 'Wait But Why', urlString: 'https://waitbutwhy.com'),
  ],
  'Dev & Tools': [
    (title: 'GitHub Blog', urlString: 'https://github.blog'),
    (title: 'GitHub', urlString: 'https://github.com'),
    (title: 'Stack Overflow', urlString: 'https://stackoverflow.com'),
    (title: 'MDN Web Docs', urlString: 'https://developer.mozilla.org'),
    (title: 'regex101', urlString: 'https://regex101.com'),
    (title: 'Android Developers', urlString: 'https://developer.android.com'),
  ],
  'Recipes & Kitchen': [
    (title: 'Kitchen Stories', urlString: 'https://www.kitchenstories.com'),
    (title: 'Serious Eats', urlString: 'https://www.seriouseats.com'),
    (title: 'Allrecipes', urlString: 'https://www.allrecipes.com'),
    (title: 'BBC Good Food', urlString: 'https://www.bbcgoodfood.com'),
    (title: 'Bon Appetit', urlString: 'https://www.bonappetit.com'),
  ],
  'Travel & Escapes': [
    (title: 'Lonely Planet', urlString: 'https://www.lonelyplanet.com'),
    (title: 'Atlas Obscura', urlString: 'https://www.atlasobscura.com'),
    (title: 'Wikivoyage', urlString: 'https://www.wikivoyage.org'),
    (title: 'Tripadvisor', urlString: 'https://www.tripadvisor.com'),
  ],
  'Books, Courses and Learning Resources': [
    (
      title: 'Computer Science on Wikipedia',
      urlString: 'https://en.wikipedia.org/wiki/Outline_of_computer_science',
    ),
    (title: 'Khan Academy', urlString: 'https://www.khanacademy.org'),
    (title: 'Project Gutenberg', urlString: 'https://www.gutenberg.org'),
  ],
  'Architecture': [
    (title: 'ArchDaily', urlString: 'https://www.archdaily.com'),
    (title: 'Dezeen', urlString: 'https://www.dezeen.com'),
  ],
  'Music': [(title: 'Bandcamp', urlString: 'https://bandcamp.com')],
};
