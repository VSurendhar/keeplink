/// Width-to-height ratio of a link's preview image: 1.91 : 1, the standard
/// link-preview shape (1200×630).
///
/// Shared by the preview box and the image cropper so they always match.
const double kPreviewImageAspectRatio = 1.91;

/// Where the privacy policy is published.
const String kPrivacyPolicyUrl =
    'https://vsurendhar.github.io/KeepLinks_PrivacyPolicy/';

/// Raise this whenever the published privacy policy changes, so users are
/// asked to look at it again.
const int kPrivacyPolicyVersion = 1;

/// Keep Links' source code.
const String kGitHubUrl = 'https://github.com/VSurendhar/keeplink';

/// Keep Links' Play Store page, where it can be rated.
const String kPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=com.voiddevelopers.keep_links';
