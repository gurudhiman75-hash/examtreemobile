// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

  @override
  String get navHome => 'ਹੋਮ';

  @override
  String get navLearn => 'ਸਿੱਖੋ';

  @override
  String get navTests => 'ਟੈਸਟ';

  @override
  String get navCurrentAffairs => 'ਕਰੰਟ ਅਫੇਅਰਜ਼';

  @override
  String get navResults => 'ਨਤੀਜੇ';

  @override
  String get navProfile => 'ਪ੍ਰੋਫਾਈਲ';

  @override
  String get navMenu => 'ਮੇਨੂ';

  @override
  String get appLanguage => 'ਐਪ ਦੀ ਭਾਸ਼ਾ';

  @override
  String get appLanguageHelp =>
      'ਮੇਨੂ, ਬਟਨਾਂ ਅਤੇ ਸਕ੍ਰੀਨ ਦੇ ਟੈਕਸਟ ਲਈ। ਅਨੁਵਾਦ ਪੂਰਾ ਹੋਣ ਤੱਕ ਕੁਝ ਸਕ੍ਰੀਨਾਂ ਅਜੇ ਅੰਗਰੇਜ਼ੀ ਵਿੱਚ ਹਨ।';

  @override
  String get alsoUseForQuestions => 'ਸਵਾਲ ਵੀ ਇਸੇ ਭਾਸ਼ਾ ਵਿੱਚ ਦਿਖਾਓ';

  @override
  String get questionLanguage => 'ਸਵਾਲਾਂ ਦੀ ਭਾਸ਼ਾ';

  @override
  String get languageSaveFailed => 'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਭਾਸ਼ਾ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get bookmarksTitle => 'ਬੁੱਕਮਾਰਕ';

  @override
  String bookmarksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਸੇਵ ਕੀਤੇ ਸਵਾਲ · ਇਸ ਡਿਵਾਈਸ \'ਤੇ',
      one: '1 ਸੇਵ ਕੀਤਾ ਸਵਾਲ · ਇਸ ਡਿਵਾਈਸ \'ਤੇ',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksAll => 'ਸਾਰੇ';

  @override
  String get bookmarksEmptyTitle => 'ਅਜੇ ਕੋਈ ਸਵਾਲ ਸੇਵ ਨਹੀਂ ਹੈ';

  @override
  String get bookmarksEmptyBody =>
      'ਟੈਸਟ ਦੀ ਸਮੀਖਿਆ ਕਰਦੇ ਸਮੇਂ ਕਿਸੇ ਵੀ ਸਵਾਲ \'ਤੇ ਬੁੱਕਮਾਰਕ ਆਈਕਨ ਦਬਾਓ, ਉਹ ਹੱਲ ਸਮੇਤ ਇੱਥੇ ਸੇਵ ਹੋ ਜਾਵੇਗਾ।';

  @override
  String get bookmarkRemoved => 'ਇਹ ਬੁੱਕਮਾਰਕ ਹਟਾ ਦਿੱਤਾ ਗਿਆ।';

  @override
  String get savedQuestion => 'ਸੇਵ ਕੀਤਾ ਸਵਾਲ';

  @override
  String get removeBookmark => 'ਬੁੱਕਮਾਰਕ ਹਟਾਓ';

  @override
  String get bookmarkQuestion => 'ਇਸ ਸਵਾਲ ਨੂੰ ਬੁੱਕਮਾਰਕ ਕਰੋ';

  @override
  String get savedToBookmarks => 'ਬੁੱਕਮਾਰਕ ਵਿੱਚ ਸੇਵ ਕੀਤਾ';

  @override
  String get removedFromBookmarks => 'ਬੁੱਕਮਾਰਕ ਵਿੱਚੋਂ ਹਟਾਇਆ';

  @override
  String get bookmarkSaveFailed =>
      'ਇਹ ਸਵਾਲ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get view => 'ਦੇਖੋ';

  @override
  String get solution => 'ਹੱਲ';

  @override
  String get correctAnswer => 'ਸਹੀ ਜਵਾਬ';

  @override
  String get yourAnswer => 'ਤੁਹਾਡਾ ਜਵਾਬ';

  @override
  String get correctYourAnswer => 'ਸਹੀ · ਤੁਹਾਡਾ ਜਵਾਬ';

  @override
  String get savedToday => 'ਅੱਜ ਸੇਵ ਕੀਤਾ';

  @override
  String get savedYesterday => 'ਕੱਲ੍ਹ ਸੇਵ ਕੀਤਾ';

  @override
  String savedDaysAgo(int days) {
    return '$days ਦਿਨ ਪਹਿਲਾਂ ਸੇਵ ਕੀਤਾ';
  }

  @override
  String get offlineTitle => 'ਡਾਊਨਲੋਡ ਅਤੇ ਆਫ਼ਲਾਈਨ';

  @override
  String get offlineIntro => 'ਇਸ ਫ਼ੋਨ \'ਤੇ ਬਿਨਾਂ ਇੰਟਰਨੈੱਟ ਉਪਲਬਧ';

  @override
  String get offlineSavedQuestions => 'ਸੇਵ ਕੀਤੇ ਸਵਾਲ';

  @override
  String get offlineSavedQuestionsEmpty =>
      'ਟੈਸਟ ਦੀ ਸਮੀਖਿਆ ਕਰਦੇ ਸਮੇਂ ਸਵਾਲ ਬੁੱਕਮਾਰਕ ਕਰੋ';

  @override
  String offlineSavedQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਹੱਲ ਸਮੇਤ $count ਸਵਾਲ',
      one: 'ਹੱਲ ਸਮੇਤ 1 ਸਵਾਲ',
    );
    return '$_temp0';
  }

  @override
  String get offlineRevision => 'ਦੁਹਰਾਈ ਸੂਚੀ';

  @override
  String get offlineRevisionEmpty => 'ਤੁਹਾਡੇ ਗਲਤ ਸਵਾਲ ਦੁਹਰਾਈ ਲਈ ਇੱਥੇ ਜੁੜਦੇ ਹਨ';

  @override
  String offlineRevisionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਤੁਹਾਡੀਆਂ ਪਿਛਲੀਆਂ ਗਲਤੀਆਂ ਤੋਂ $count ਸਵਾਲ',
      one: 'ਤੁਹਾਡੀਆਂ ਪਿਛਲੀਆਂ ਗਲਤੀਆਂ ਤੋਂ 1 ਸਵਾਲ',
    );
    return '$_temp0';
  }

  @override
  String get offlineTestsTitle =>
      'ਟੈਸਟ ਸ਼ੁਰੂ ਅਤੇ ਸਬਮਿਟ ਕਰਨ ਲਈ ਇੰਟਰਨੈੱਟ ਚਾਹੀਦਾ ਹੈ';

  @override
  String get offlineTestsBody =>
      'ਟੈਸਟ ਦੌਰਾਨ ਇੰਟਰਨੈੱਟ ਚਲਾ ਜਾਵੇ ਤਾਂ ਤੁਹਾਡੇ ਜਵਾਬ ਇਸ ਫ਼ੋਨ \'ਤੇ ਸੇਵ ਰਹਿੰਦੇ ਹਨ ਅਤੇ ਆਨਲਾਈਨ ਹੋਣ \'ਤੇ ਤੁਸੀਂ ਜਾਰੀ ਰੱਖ ਸਕਦੇ ਹੋ। ਪੂਰੇ ਟੈਸਟ ਅਤੇ ਨੋਟਸ ਅਜੇ ਡਾਊਨਲੋਡ ਨਹੀਂ ਕੀਤੇ ਜਾ ਸਕਦੇ।';

  @override
  String get profileDownloads => 'ਡਾਊਨਲੋਡ ਅਤੇ ਆਫ਼ਲਾਈਨ';

  @override
  String get profileBookmarks => 'ਬੁੱਕਮਾਰਕ';

  @override
  String get profilePrivacy => 'ਪਰਦੇਦਾਰੀ ਅਤੇ ਖਾਤਾ';

  @override
  String get profilePrivacySubtitle => 'ਖਾਤਾ ਕੰਟਰੋਲ ਅਤੇ ਪਰਦੇਦਾਰੀ ਸੈਟਿੰਗਾਂ';

  @override
  String get retry => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get attemptNoQuestions => 'ਕੋਈ ਸਵਾਲ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get attemptSignInRequired =>
      'ਸਾਈਨ ਇਨ ਲਾਜ਼ਮੀ ਹੈ। ਅੱਗੇ ਭੇਜਿਆ ਜਾ ਰਿਹਾ ਹੈ...';

  @override
  String get attemptPurchaseRequired => 'ਇਸ ਟੈਸਟ ਲਈ ਖਰੀਦਣਾ ਲਾਜ਼ਮੀ ਹੈ।';

  @override
  String attemptLoadFailed(String error) {
    return 'ਟੈਸਟ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕਿਆ: $error';
  }

  @override
  String get attemptRecoveredLocal =>
      'ਇਸ ਡਿਵਾਈਸ ਤੋਂ ਬਿਨਾਂ ਸਿੰਕ ਹੋਈ ਪ੍ਰਗਤੀ ਵਾਪਸ ਮਿਲੀ। ਹੁਣ ਇਸਨੂੰ ExamTree ਨਾਲ ਸਿੰਕ ਕੀਤਾ ਜਾ ਰਿਹਾ ਹੈ।';

  @override
  String get attemptRestoredServer =>
      'ExamTree ਤੋਂ ਸੇਵ ਕੀਤੀ ਪ੍ਰਗਤੀ ਵਾਪਸ ਲਿਆਂਦੀ ਗਈ।';

  @override
  String get attemptTenMinutes => '10 ਮਿੰਟ ਬਾਕੀ';

  @override
  String get attemptFiveMinutes => '5 ਮਿੰਟ ਬਾਕੀ';

  @override
  String get attemptOneMinute => '1 ਮਿੰਟ ਬਾਕੀ। ਆਪਣੀ ਸਮੀਖਿਆ ਹੁਣੇ ਪੂਰੀ ਕਰੋ।';

  @override
  String attemptSecondsRemaining(int seconds) {
    return '$seconds ਸਕਿੰਟ ਬਾਕੀ';
  }

  @override
  String get attemptTimeOverSubmitting =>
      'ਸਮਾਂ ਖ਼ਤਮ। ਤੁਹਾਡਾ ਟੈਸਟ ਸਬਮਿਟ ਕੀਤਾ ਜਾ ਰਿਹਾ ਹੈ।';

  @override
  String get attemptChangedElsewhere =>
      'ਇਹ ਟੈਸਟ ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ \'ਤੇ ਬਦਲਿਆ ਗਿਆ। ਸਰਵਰ ਦੀ ਨਵੀਂ ਪ੍ਰਗਤੀ ਲੋਡ ਕੀਤੀ ਗਈ।';

  @override
  String get attemptSavedNotSynced =>
      'ਪ੍ਰਗਤੀ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੇਵ ਹੈ, ਪਰ ਅਜੇ ExamTree ਤੱਕ ਨਹੀਂ ਪਹੁੰਚੀ।';

  @override
  String get attemptTimeOverRetry =>
      'ਸਮਾਂ ਖ਼ਤਮ। ਤੁਹਾਡੇ ਜਵਾਬ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੁਰੱਖਿਅਤ ਹਨ; ਇੰਟਰਨੈੱਟ ਜੋੜ ਕੇ ਦੁਬਾਰਾ ਸਬਮਿਟ ਕਰੋ।';

  @override
  String get attemptSubmitFailed =>
      'ਹੁਣੇ ਸਬਮਿਟ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਤੁਹਾਡੇ ਜਵਾਬ ਸੇਵ ਹਨ; ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get attemptStillOpen =>
      'ਟੈਸਟ ਖੁੱਲ੍ਹਾ ਹੈ ਕਿਉਂਕਿ ਨਵੀਂ ਪ੍ਰਗਤੀ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get attemptPreparing =>
      'ਤੁਹਾਡਾ ਸੁਰੱਖਿਅਤ ਟੈਸਟ ਸੈਸ਼ਨ ਤਿਆਰ ਹੋ ਰਿਹਾ ਹੈ...';

  @override
  String get attemptUnableToStart => 'ਟੈਸਟ ਸ਼ੁਰੂ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get attemptSessionNotCreated => 'ਟੈਸਟ ਸੈਸ਼ਨ ਨਹੀਂ ਬਣ ਸਕਿਆ।';

  @override
  String get tryAgain => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get attemptTimeExpiredSubmitting =>
      'ਸਮਾਂ ਖ਼ਤਮ — ਤੁਹਾਡਾ ਟੈਸਟ ਸਬਮਿਟ ਹੋ ਰਿਹਾ ਹੈ';

  @override
  String get attemptSubmittingTest => 'ਤੁਹਾਡਾ ਟੈਸਟ ਸਬਮਿਟ ਹੋ ਰਿਹਾ ਹੈ';

  @override
  String get attemptLockedPending =>
      'ਸਮਾਂ ਖ਼ਤਮ। ਜਵਾਬ ਲਾਕ ਹਨ ਅਤੇ ਸਬਮਿਸ਼ਨ ਬਾਕੀ ਹੈ।';

  @override
  String get attemptRetrySubmit => 'ਦੁਬਾਰਾ ਸਬਮਿਟ ਕਰੋ';

  @override
  String get attemptSaveAnswer => 'ਜਵਾਬ ਸੇਵ ਕਰੋ';

  @override
  String get attemptSaveNext => 'ਸੇਵ ਕਰੋ ਅਤੇ ਅੱਗੇ';

  @override
  String attemptPaletteLeft(int count) {
    return 'ਪੈਲੇਟ · $count ਬਾਕੀ';
  }

  @override
  String get attemptSubmitting => 'ਸਬਮਿਟ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get attemptSubmitTest => 'ਟੈਸਟ ਸਬਮਿਟ ਕਰੋ';

  @override
  String attemptQuestionOf(int number, int total) {
    return 'ਸਵਾਲ $number / $total';
  }

  @override
  String get attemptNotSavedRetry => 'ਪ੍ਰਗਤੀ ਸੇਵ ਨਹੀਂ ਹੋਈ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get attemptSavingProgress => 'ਪ੍ਰਗਤੀ ਸੇਵ ਹੋ ਰਹੀ ਹੈ';

  @override
  String get attemptSaveExit => 'ਸੇਵ ਕਰੋ ਅਤੇ ਬਾਹਰ ਜਾਓ';

  @override
  String attemptQuestionNumber(int number) {
    return 'ਸਵਾਲ $number';
  }

  @override
  String get attemptMarkedForReview => 'ਸਮੀਖਿਆ ਲਈ ਨਿਸ਼ਾਨਬੱਧ';

  @override
  String attemptOptionLabel(String letter, String text) {
    return 'ਵਿਕਲਪ $letter: $text';
  }

  @override
  String get attemptPrevious => 'ਪਿਛਲਾ';

  @override
  String get attemptClear => 'ਹਟਾਓ';

  @override
  String get attemptReview => 'ਸਮੀਖਿਆ';

  @override
  String get attemptSubmitQuestion => 'ਟੈਸਟ ਸਬਮਿਟ ਕਰਨਾ ਹੈ?';

  @override
  String attemptUnansweredLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ਸਵਾਲਾਂ ਦੇ ਜਵਾਬ ਅਜੇ ਬਾਕੀ ਹਨ। ਸਬਮਿਟ ਕਰਨ ਤੋਂ ਪਹਿਲਾਂ ਤੁਸੀਂ ਉਨ੍ਹਾਂ ਨੂੰ ਦੇਖ ਸਕਦੇ ਹੋ।',
      one:
          '1 ਸਵਾਲ ਦਾ ਜਵਾਬ ਅਜੇ ਬਾਕੀ ਹੈ। ਸਬਮਿਟ ਕਰਨ ਤੋਂ ਪਹਿਲਾਂ ਤੁਸੀਂ ਉਸਨੂੰ ਦੇਖ ਸਕਦੇ ਹੋ।',
    );
    return '$_temp0';
  }

  @override
  String get attemptCannotChange =>
      'ਸਬਮਿਟ ਕਰਨ ਤੋਂ ਬਾਅਦ ਜਵਾਬ ਨਹੀਂ ਬਦਲੇ ਜਾ ਸਕਦੇ।';

  @override
  String get attemptReviewUnanswered => 'ਬਿਨਾਂ ਜਵਾਬ ਵਾਲੇ ਦੇਖੋ';

  @override
  String get attemptSubmitNow => 'ਹੁਣੇ ਸਬਮਿਟ ਕਰੋ';

  @override
  String get attemptContinueTest => 'ਟੈਸਟ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get attemptAnswered => 'ਜਵਾਬ ਦਿੱਤਾ';

  @override
  String get attemptUnanswered => 'ਜਵਾਬ ਨਹੀਂ ਦਿੱਤਾ';

  @override
  String get attemptAnsweredMarked => 'ਜਵਾਬ ਦਿੱਤਾ + ਨਿਸ਼ਾਨਬੱਧ';

  @override
  String get attemptSyncNeededTitle => 'ਪ੍ਰਗਤੀ ਅਜੇ ਸਿੰਕ ਹੋਣੀ ਬਾਕੀ ਹੈ';

  @override
  String get attemptSyncNeededBody =>
      'ਤੁਹਾਡੇ ਨਵੇਂ ਜਵਾਬ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੁਰੱਖਿਅਤ ਹਨ, ਪਰ ਅਜੇ ExamTree ਤੱਕ ਨਹੀਂ ਪਹੁੰਚੇ। ਜਾਣ ਤੋਂ ਪਹਿਲਾਂ ਦੁਬਾਰਾ ਸੇਵ ਕਰੋ।';

  @override
  String get attemptSavingTitle => 'ਤੁਹਾਡੀ ਪ੍ਰਗਤੀ ਸੇਵ ਹੋ ਰਹੀ ਹੈ';

  @override
  String get attemptSavingBody =>
      'ExamTree ਅਜੇ ਤੁਹਾਡੇ ਨਵੇਂ ਬਦਲਾਅ ਸੇਵ ਕਰ ਰਿਹਾ ਹੈ। ਸੇਵ ਪੂਰਾ ਹੋਣ ਤੱਕ ਟੈਸਟ ਖੁੱਲ੍ਹਾ ਰੱਖੋ।';

  @override
  String get attemptLeaveTitle => 'ਸੇਵ ਕਰਕੇ ਟੈਸਟ ਛੱਡਣਾ ਹੈ?';

  @override
  String get attemptLeaveBody =>
      'ਤੁਹਾਡੀ ਕੋਸ਼ਿਸ਼ ਚਾਲੂ ਰਹੇਗੀ ਅਤੇ ਬਾਅਦ ਵਿੱਚ ਇਸ ਡਿਵਾਈਸ ਜਾਂ ExamTree ਵੈੱਬਸਾਈਟ ਤੋਂ ਜਾਰੀ ਕੀਤੀ ਜਾ ਸਕਦੀ ਹੈ।';

  @override
  String get attemptRetrySave => 'ਦੁਬਾਰਾ ਸੇਵ ਕਰੋ';

  @override
  String get attemptSaveLeave => 'ਸੇਵ ਕਰੋ ਅਤੇ ਛੱਡੋ';

  @override
  String get attemptStay => 'ਰੁਕੋ';

  @override
  String get attemptSavingEllipsis => 'ਪ੍ਰਗਤੀ ਸੇਵ ਹੋ ਰਹੀ ਹੈ…';

  @override
  String get attemptWaitingSync =>
      'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੇਵ। ExamTree ਨਾਲ ਸਿੰਕ ਹੋਣ ਦੀ ਉਡੀਕ।';

  @override
  String get attemptNotSyncedYet =>
      'ਨਵੇਂ ਬਦਲਾਅ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੁਰੱਖਿਅਤ ਹਨ ਪਰ ਅਜੇ ਸਿੰਕ ਨਹੀਂ ਹੋਏ।';

  @override
  String get paletteTitle => 'ਸਵਾਲ ਪੈਲੇਟ';

  @override
  String get paletteClose => 'ਪੈਲੇਟ ਬੰਦ ਕਰੋ';

  @override
  String get paletteMarked => 'ਨਿਸ਼ਾਨਬੱਧ';

  @override
  String paletteUnansweredCount(int count) {
    return 'ਬਿਨਾਂ ਜਵਾਬ $count';
  }

  @override
  String paletteMarkedCount(int count) {
    return 'ਨਿਸ਼ਾਨਬੱਧ $count';
  }

  @override
  String get paletteHint =>
      'ਕਿਸੇ ਨੰਬਰ \'ਤੇ ਟੈਪ ਕਰੋ ਅਤੇ ਸਿੱਧਾ ਉਸ ਸਵਾਲ \'ਤੇ ਜਾਓ।';

  @override
  String get paletteNoMatch => 'ਇਸ ਫ਼ਿਲਟਰ ਨਾਲ ਕੋਈ ਸਵਾਲ ਮੇਲ ਨਹੀਂ ਖਾਂਦਾ।';

  @override
  String get paletteShowAll => 'ਸਾਰੇ ਸਵਾਲ ਦਿਖਾਓ';

  @override
  String get resultTitle => 'ਨਤੀਜਾ';

  @override
  String get resultLoadFailed => 'ਇਹ ਨਤੀਜਾ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get resultTestResult => 'ਟੈਸਟ ਨਤੀਜਾ';

  @override
  String resultQuestionsCount(int count) {
    return '$count ਸਵਾਲ';
  }

  @override
  String resultMarks(String marks) {
    return '$marks ਅੰਕ';
  }

  @override
  String get resultRank => 'ਰੈਂਕ';

  @override
  String get resultAccuracy => 'ਸ਼ੁੱਧਤਾ';

  @override
  String resultXofY(int x, int y) {
    return '$y ਵਿੱਚੋਂ $x';
  }

  @override
  String get resultTime => 'ਸਮਾਂ';

  @override
  String get resultSpent => 'ਲੱਗਾ';

  @override
  String get resultAttempted => 'ਹੱਲ ਕੀਤੇ';

  @override
  String resultOfTotal(int total) {
    return '$total ਵਿੱਚੋਂ';
  }

  @override
  String resultScoreA11y(String score, String max) {
    return 'ਸਕੋਰ $max ਵਿੱਚੋਂ $score।';
  }

  @override
  String resultDelta(String delta) {
    return 'ਪਿਛਲੀ ਕੋਸ਼ਿਸ਼ ਨਾਲੋਂ $delta ਅੰਕ';
  }

  @override
  String resultLastAttempts(int count) {
    return 'ਤੁਹਾਡੀਆਂ ਪਿਛਲੀਆਂ $count ਕੋਸ਼ਿਸ਼ਾਂ';
  }

  @override
  String get resultTrendSubtitle => 'ਵੱਧ ਤੋਂ ਵੱਧ ਅੰਕਾਂ ਦੇ ਪ੍ਰਤੀਸ਼ਤ ਵਜੋਂ ਸਕੋਰ।';

  @override
  String get resultCorrect => 'ਸਹੀ';

  @override
  String get resultWrong => 'ਗਲਤ';

  @override
  String get resultSkipped => 'ਛੱਡੇ';

  @override
  String resultHowWent(int total) {
    return 'ਤੁਹਾਡੇ $total ਸਵਾਲਾਂ ਦਾ ਹਾਲ';
  }

  @override
  String resultQuickestWin(String section) {
    return 'ਸਭ ਤੋਂ ਛੇਤੀ ਸੁਧਾਰ: $section। ';
  }

  @override
  String resultSkippedMost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਉੱਥੇ ਤੁਸੀਂ $count ਸਵਾਲ ਛੱਡੇ, ਕਿਸੇ ਵੀ ਹੋਰ ਸੈਕਸ਼ਨ ਨਾਲੋਂ ਵੱਧ।',
      one: 'ਉੱਥੇ ਤੁਸੀਂ 1 ਸਵਾਲ ਛੱਡਿਆ, ਕਿਸੇ ਵੀ ਹੋਰ ਸੈਕਸ਼ਨ ਨਾਲੋਂ ਵੱਧ।',
    );
    return '$_temp0';
  }

  @override
  String resultAccuracyValue(String value) {
    return 'ਸ਼ੁੱਧਤਾ $value';
  }

  @override
  String resultTimeShare(String section, int share) {
    return '$section ਵਿੱਚ ਤੁਹਾਡਾ $share% ਸਮਾਂ ਲੱਗਾ।';
  }

  @override
  String resultTimeShareAccuracy(String section, int share, int accuracy) {
    return '$section ਵਿੱਚ ਤੁਹਾਡਾ $share% ਸਮਾਂ ਲੱਗਾ, $accuracy% ਸ਼ੁੱਧਤਾ ਨਾਲ।';
  }

  @override
  String resultLowestAccuracy(String section, int accuracy) {
    return '$section ਵਿੱਚ ਤੁਹਾਡੀ ਸਭ ਤੋਂ ਘੱਟ ਸ਼ੁੱਧਤਾ ਰਹੀ, $accuracy%।';
  }

  @override
  String resultLowestAccuracyShare(String section, int accuracy, int share) {
    return '$section ਵਿੱਚ ਤੁਹਾਡੀ ਸਭ ਤੋਂ ਘੱਟ ਸ਼ੁੱਧਤਾ ਰਹੀ, $accuracy%, ਤੁਹਾਡੇ $share% ਸਮੇਂ ਵਿੱਚ।';
  }

  @override
  String get resultAccuracyVsTime => 'ਸ਼ੁੱਧਤਾ ਬਨਾਮ ਲੱਗਾ ਸਮਾਂ';

  @override
  String get resultAccuracyVsTimeSubtitle =>
      'ਕੀ ਤੁਹਾਡਾ ਸਮਾਂ ਉੱਥੇ ਹੀ ਲੱਗ ਰਿਹਾ ਹੈ ਜਿੱਥੇ ਅੰਕ ਹਨ?';

  @override
  String get resultShareOfTime => 'ਤੁਹਾਡੇ ਸਮੇਂ ਦਾ ਹਿੱਸਾ';

  @override
  String get resultTimePerQuestion => 'ਪ੍ਰਤੀ ਸਵਾਲ ਸਮਾਂ';

  @override
  String get resultTimePerQuestionSubtitle =>
      'ਹਰ ਸਵਾਲ ਲਈ ਇੱਕ ਬਾਰ, ਪੇਪਰ ਦੇ ਕ੍ਰਮ ਵਿੱਚ।';

  @override
  String resultSlowest(String section, int number, String time) {
    return 'ਸਭ ਤੋਂ ਹੌਲੀ ਸਵਾਲ: $section Q$number, $time ਵਿੱਚ।';
  }

  @override
  String get resultQuestionMap => 'ਸਵਾਲ ਨਕਸ਼ਾ';

  @override
  String get resultReviewSolutions => 'ਹੱਲ ਦੇਖੋ';

  @override
  String get resultReviseMistakes => 'ਗਲਤੀਆਂ ਦੁਹਰਾਓ (5 ਮਿੰਟ)';

  @override
  String get resultRetake => 'ਟੈਸਟ ਦੁਬਾਰਾ ਦਿਓ';

  @override
  String get resultsHistoryLoadFailed =>
      'ਤੁਹਾਡਾ ਕੋਸ਼ਿਸ਼ ਇਤਿਹਾਸ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get resultsSearchHint => 'ਟੈਸਟ ਜਾਂ ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀਆਂ ਖੋਜੋ';

  @override
  String get clearSearch => 'ਖੋਜ ਹਟਾਓ';

  @override
  String get resultsAttemptHistory => 'ਕੋਸ਼ਿਸ਼ ਇਤਿਹਾਸ';

  @override
  String get resultsAverageScore => 'ਔਸਤ ਸਕੋਰ';

  @override
  String resultsAttemptsCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਕੋਸ਼ਿਸ਼ਾਂ ਪੂਰੀਆਂ',
      one: '1 ਕੋਸ਼ਿਸ਼ ਪੂਰੀ',
    );
    return '$_temp0';
  }

  @override
  String get resultsBestScore => 'ਸਭ ਤੋਂ ਵਧੀਆ ਸਕੋਰ';

  @override
  String get resultsFindAttempt => 'ਕੋਈ ਕੋਸ਼ਿਸ਼ ਖੋਜੋ';

  @override
  String get resultsFindHint =>
      'ਦੁਬਾਰਾ ਕੀ ਦੇਣਾ ਹੈ, ਇਹ ਤੈਅ ਕਰਨ ਤੋਂ ਪਹਿਲਾਂ ਗਲਤੀਆਂ ਦੇਖੋ।';

  @override
  String get reset => 'ਰੀਸੈੱਟ';

  @override
  String get resultsAllExams => 'ਸਾਰੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ';

  @override
  String get resultsSort => 'ਨਤੀਜੇ ਤਰਤੀਬ ਦਿਓ';

  @override
  String get resultsSortNewest => 'ਸਭ ਤੋਂ ਨਵੇਂ';

  @override
  String get resultsSortHighestScore => 'ਸਭ ਤੋਂ ਵੱਧ ਸਕੋਰ';

  @override
  String get resultsSortHighestAccuracy => 'ਸਭ ਤੋਂ ਵੱਧ ਸ਼ੁੱਧਤਾ';

  @override
  String get resultsReviewMistakes => 'ਗਲਤੀਆਂ ਦੇਖੋ';

  @override
  String get resultsReviewAnswers => 'ਜਵਾਬ ਦੇਖੋ';

  @override
  String get resultsRetake => 'ਦੁਬਾਰਾ ਦਿਓ';

  @override
  String resultsAccuracyPct(String value) {
    return '$value% ਸ਼ੁੱਧਤਾ';
  }

  @override
  String resultsCorrectCount(int count) {
    return '$count ਸਹੀ';
  }

  @override
  String resultsIncorrectCount(int count) {
    return '$count ਗਲਤ';
  }

  @override
  String resultsSkippedCount(int count) {
    return '$count ਛੱਡੇ';
  }

  @override
  String resultsScorePercentA11y(String value) {
    return 'ਸਕੋਰ $value ਪ੍ਰਤੀਸ਼ਤ';
  }

  @override
  String get resultsEmptyTitle => 'ਅਜੇ ਕੋਈ ਕੋਸ਼ਿਸ਼ ਪੂਰੀ ਨਹੀਂ ਹੋਈ';

  @override
  String get resultsEmptyBody =>
      'ਸਕੋਰ ਇਤਿਹਾਸ, ਸ਼ੁੱਧਤਾ ਅਤੇ ਜਵਾਬ ਸਮੀਖਿਆ ਦੇਖਣ ਲਈ ਆਪਣਾ ਪਹਿਲਾ ਟੈਸਟ ਪੂਰਾ ਕਰੋ।';

  @override
  String get resultsExploreTests => 'ਟੈਸਟ ਦੇਖੋ';

  @override
  String get resultsNoMatchTitle =>
      'ਇਨ੍ਹਾਂ ਫ਼ਿਲਟਰਾਂ ਨਾਲ ਕੋਈ ਕੋਸ਼ਿਸ਼ ਮੇਲ ਨਹੀਂ ਖਾਂਦੀ';

  @override
  String get resultsNoMatchBody =>
      'ਕੋਈ ਹੋਰ ਟੈਸਟ ਨਾਮ, ਸ਼੍ਰੇਣੀ ਜਾਂ ਤਰਤੀਬ ਅਜ਼ਮਾਓ।';

  @override
  String get resultsResetFilters => 'ਫ਼ਿਲਟਰ ਰੀਸੈੱਟ ਕਰੋ';

  @override
  String get dateUnavailable => 'ਤਾਰੀਖ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get examsCategoriesLoadFailed => 'ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀਆਂ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀਆਂ';

  @override
  String get examsTitle => 'ਪ੍ਰੀਖਿਆਵਾਂ';

  @override
  String get examsLoadFailed => 'ਪ੍ਰੀਖਿਆਵਾਂ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀਆਂ';

  @override
  String examsSearchIn(String category) {
    return '$category ਪ੍ਰੀਖਿਆਵਾਂ ਖੋਜੋ';
  }

  @override
  String examsCategoryExams(String category) {
    return '$category ਪ੍ਰੀਖਿਆਵਾਂ';
  }

  @override
  String examsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਪ੍ਰੀਖਿਆਵਾਂ ਉਪਲਬਧ',
      one: '1 ਪ੍ਰੀਖਿਆ ਉਪਲਬਧ',
    );
    return '$_temp0';
  }

  @override
  String get examsTestSeries => 'ਟੈਸਟ ਸੀਰੀਜ਼';

  @override
  String get examsSeriesLoadFailed => 'ਟੈਸਟ ਸੀਰੀਜ਼ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀ';

  @override
  String get examsAvailableSeries => 'ਉਪਲਬਧ ਟੈਸਟ ਸੀਰੀਜ਼';

  @override
  String get examsNoActiveSeries => 'ਅਜੇ ਕੋਈ ਚਾਲੂ ਟੈਸਟ ਸੀਰੀਜ਼ ਨਹੀਂ';

  @override
  String examsSeriesAvailable(int count) {
    return '$count ਸੀਰੀਜ਼ ਉਪਲਬਧ';
  }

  @override
  String get examsSearchCategories => 'ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀਆਂ ਖੋਜੋ';

  @override
  String get examsCategories => 'ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀਆਂ';

  @override
  String get examsChooseCategory =>
      'ਜਿਸ ਪ੍ਰੀਖਿਆ ਦੀ ਤਿਆਰੀ ਕਰ ਰਹੇ ਹੋ, ਉਸਨੂੰ ਲੱਭਣ ਲਈ ਸ਼੍ਰੇਣੀ ਚੁਣੋ।';

  @override
  String get examsChoosePath => 'ਆਪਣੀ ਪ੍ਰੀਖਿਆ ਦਾ ਰਾਹ ਚੁਣੋ';

  @override
  String get examsChoosePathBody =>
      'ਸ਼੍ਰੇਣੀ ਖੋਲ੍ਹੋ, ਆਪਣੀ ਪ੍ਰੀਖਿਆ ਚੁਣੋ ਅਤੇ ਉਸਦੀ ਟੈਸਟ ਸੀਰੀਜ਼ \'ਤੇ ਜਾਓ।';

  @override
  String examsCategoriesCount(int count) {
    return '$count ਸ਼੍ਰੇਣੀਆਂ';
  }

  @override
  String examsExamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਪ੍ਰੀਖਿਆਵਾਂ',
      one: '1 ਪ੍ਰੀਖਿਆ',
    );
    return '$_temp0';
  }

  @override
  String examsSeriesCount(int count) {
    return '$count ਸੀਰੀਜ਼';
  }

  @override
  String examsLiveTests(int count) {
    return '$count ਉਪਲਬਧ ਟੈਸਟ';
  }

  @override
  String examsTestsCount(int count) {
    return '$count ਟੈਸਟ';
  }

  @override
  String examsTestSeriesCount(int count) {
    return '$count ਟੈਸਟ ਸੀਰੀਜ਼';
  }

  @override
  String examsFullMocks(int count) {
    return '$count ਫੁੱਲ ਮੌਕ';
  }

  @override
  String examsMinPerTest(int minutes) {
    return '~$minutes ਮਿੰਟ/ਟੈਸਟ';
  }

  @override
  String get examsViewTestSeries => 'ਟੈਸਟ ਸੀਰੀਜ਼ ਦੇਖੋ';

  @override
  String get examsNoQuestionsYet => 'ਅਜੇ ਕੋਈ ਸਵਾਲ ਨਹੀਂ';

  @override
  String get examsViewDetails => 'ਵੇਰਵੇ ਦੇਖੋ';

  @override
  String get examsViewSeries => 'ਸੀਰੀਜ਼ ਦੇਖੋ';

  @override
  String get examsEmptyCatalogueTitle =>
      'ਅਜੇ ਕੋਈ ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹੈ।';

  @override
  String get examsEmptyCatalogueBody => 'ਦੁਬਾਰਾ ਦੇਖਣ ਲਈ ਹੇਠਾਂ ਖਿੱਚੋ।';

  @override
  String get examsNoCategoryMatchTitle =>
      'ਤੁਹਾਡੀ ਖੋਜ ਨਾਲ ਕੋਈ ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀ ਮੇਲ ਨਹੀਂ ਖਾਂਦੀ।';

  @override
  String get examsNoCategoryMatchBody =>
      'ਕੋਈ ਹੋਰ ਪ੍ਰੀਖਿਆ ਸਮੂਹ ਅਜ਼ਮਾਓ ਜਾਂ ਖੋਜ ਹਟਾਓ।';

  @override
  String get examsNoExamMatchTitle => 'ਇਸ ਖੋਜ ਨਾਲ ਕੋਈ ਪ੍ਰੀਖਿਆ ਮੇਲ ਨਹੀਂ ਖਾਂਦੀ।';

  @override
  String get examsNoExamMatchBody => 'ਛੋਟਾ ਪ੍ਰੀਖਿਆ ਨਾਮ ਅਜ਼ਮਾਓ ਜਾਂ ਖੋਜ ਹਟਾਓ।';

  @override
  String get examsCategoryUnavailableTitle => 'ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get examsCategoryUnavailableBody =>
      'ਪ੍ਰੀਖਿਆ ਪੰਨੇ ਤੋਂ ਸ਼੍ਰੇਣੀ ਦੁਬਾਰਾ ਖੋਲ੍ਹੋ।';

  @override
  String get examsExamUnavailableTitle => 'ਪ੍ਰੀਖਿਆ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get examsExamUnavailableBody =>
      'ਪ੍ਰੀਖਿਆ ਨੂੰ ਉਸਦੀ ਸ਼੍ਰੇਣੀ ਤੋਂ ਦੁਬਾਰਾ ਖੋਲ੍ਹੋ।';

  @override
  String examsNoneInCategoryTitle(String category) {
    return 'ਅਜੇ ਕੋਈ $category ਪ੍ਰੀਖਿਆ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹੈ।';
  }

  @override
  String get examsNoneInCategoryBody =>
      'ਨਵੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ ਪ੍ਰਕਾਸ਼ਿਤ ਹੁੰਦੇ ਹੀ ਇੱਥੇ ਆਪਣੇ ਆਪ ਦਿਖਣਗੀਆਂ।';

  @override
  String get examsNoSeriesTitle => 'ਅਜੇ ਕੋਈ ਟੈਸਟ ਸੀਰੀਜ਼ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get examsNoSeriesBody =>
      'ਇਸ ਪ੍ਰੀਖਿਆ ਦੀਆਂ ਪ੍ਰਕਾਸ਼ਿਤ ਟੈਸਟ ਸੀਰੀਜ਼ ਇੱਥੇ ਆਪਣੇ ਆਪ ਦਿਖਣਗੀਆਂ।';

  @override
  String get learnCurrentAffairs => 'ਕਰੰਟ ਅਫੇਅਰਜ਼';

  @override
  String get learnCurrentAffairsSubtitle =>
      'ਛੇਤੀ ਦੁਹਰਾਈ ਲਈ ਤਾਜ਼ਾ ਪ੍ਰਕਾਸ਼ਿਤ ਅੱਪਡੇਟ।';

  @override
  String get learnFreePractice => 'ਮੁਫ਼ਤ ਅਭਿਆਸ';

  @override
  String get learnFreePracticeSubtitle =>
      'ਪੜ੍ਹਾਈ ਨੂੰ ਤੁਰੰਤ ਟੈਸਟ ਸੈਸ਼ਨ ਵਿੱਚ ਬਦਲੋ।';

  @override
  String get learnAllTests => 'ਸਾਰੇ ਟੈਸਟ';

  @override
  String get learnNotes => 'ਨੋਟਸ ਅਤੇ ਫ਼ਾਰਮੂਲਾ ਸ਼ੀਟਾਂ';

  @override
  String get learnNotesSubtitle => 'ਤੁਹਾਡੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ ਲਈ ਪ੍ਰਕਾਸ਼ਿਤ ਸਮੱਗਰੀ।';

  @override
  String get learnHeroTitle => 'ਆਪਣੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ ਲਈ ਸਿੱਖੋ';

  @override
  String get learnHeroBody =>
      'ਕਰੰਟ ਅਫੇਅਰਜ਼, ਨੋਟਸ ਅਤੇ ਮੁਫ਼ਤ ਅਭਿਆਸ, ਜੋ ਅਸਲ ਵਿੱਚ ਤੁਹਾਡੇ ਲਈ ਪ੍ਰਕਾਸ਼ਿਤ ਹਨ।';

  @override
  String get learnArticle => 'ਲੇਖ';

  @override
  String learnMinFree(int minutes) {
    return '$minutes ਮਿੰਟ · ਮੁਫ਼ਤ';
  }

  @override
  String get learnLoadFailed => 'ਮੁਫ਼ਤ ਸਿੱਖਣ ਦੀ ਸਮੱਗਰੀ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀ';

  @override
  String get learnEmpty =>
      'ਅਜੇ ਕੋਈ ਮੁਫ਼ਤ ਸਮੱਗਰੀ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹੈ। ਪ੍ਰਕਾਸ਼ਿਤ ਸਮੱਗਰੀ ਇੱਥੇ ਆਪਣੇ ਆਪ ਦਿਖੇਗੀ।';

  @override
  String get learnPartialRefresh =>
      'ਕੁਝ ਸਮੱਗਰੀ ਰੀਫ੍ਰੈਸ਼ ਨਹੀਂ ਹੋ ਸਕੀ। ਉੱਪਰ ਦਿਖਾਈਆਂ ਚੀਜ਼ਾਂ ਅਜੇ ਵੀ ਉਪਲਬਧ ਹਨ।';

  @override
  String get learnOpenFailed => 'ਇਹ ਸਮੱਗਰੀ ਖੋਲ੍ਹੀ ਨਹੀਂ ਜਾ ਸਕੀ।';

  @override
  String get learnSelectedExams => 'ਚੁਣੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ';

  @override
  String get homeExamCategories => 'ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀਆਂ';

  @override
  String get homeTodayActivity => 'ਅੱਜ ਦੀ ਸਰਗਰਮੀ';

  @override
  String get homeActivityTestsCompleted => 'ਪੂਰੇ ਕੀਤੇ ਟੈਸਟ';

  @override
  String get homeActivityViewResults => 'ਨਤੀਜੇ ਵੇਖੋ';

  @override
  String get navCurrentAffairsShort => 'ਕਰੰਟ';

  @override
  String get homeSeeAll => 'ਸਾਰੇ ਦੇਖੋ';

  @override
  String get homeCategoriesFailed => 'ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀਆਂ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀਆਂ';

  @override
  String get homeNoCategories => 'ਅਜੇ ਕੋਈ ਪ੍ਰੀਖਿਆ ਸ਼੍ਰੇਣੀ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹੈ।';

  @override
  String get homeFeaturedSeries => 'ਚੋਣਵੀਆਂ ਟੈਸਟ ਸੀਰੀਜ਼';

  @override
  String get homeSeriesFailed => 'ਟੈਸਟ ਸੀਰੀਜ਼ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀ';

  @override
  String get homeContinueLearning => 'ਸਿੱਖਣਾ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get homeRecommendedLearning => 'ਸੁਝਾਈ ਗਈ ਸਮੱਗਰੀ';

  @override
  String get homeCurrentAffairs => 'ਕਰੰਟ ਅਫੇਅਰਜ਼';

  @override
  String get homeProgressUnavailable => 'ਪ੍ਰਗਤੀ ਅਜੇ ਉਪਲਬਧ ਨਹੀਂ ਹੈ';

  @override
  String get familyPunjab => 'ਪੰਜਾਬ ਸਰਕਾਰ';

  @override
  String get familyBanking => 'ਬੈਂਕਿੰਗ';

  @override
  String get familyRailway => 'ਰੇਲਵੇ';

  @override
  String get familyTeaching => 'ਅਧਿਆਪਨ';

  @override
  String get familyDefence => 'ਰੱਖਿਆ';

  @override
  String get familyStatePcs => 'ਰਾਜ PCS';

  @override
  String get familyOther => 'ਹੋਰ ਪ੍ਰੀਖਿਆਵਾਂ';

  @override
  String get homeExplore => 'ਦੇਖੋ';

  @override
  String get homeTests => 'ਟੈਸਟ';

  @override
  String get homeMins => 'ਮਿੰਟ';

  @override
  String get homeMarks => 'ਅੰਕ';

  @override
  String get homeQuestions => 'ਸਵਾਲ';

  @override
  String get homeDuration => 'ਸਮਾਂ';

  @override
  String minutesShort(int minutes) {
    return '$minutes ਮਿੰਟ';
  }

  @override
  String get homeHeroTitle => 'ਤੁਹਾਡੀ ਤਿਆਰੀ\nਇੱਥੋਂ ਸ਼ੁਰੂ';

  @override
  String get homeHeroBody =>
      'ਮੌਕ ਟੈਸਟ, ਪੜ੍ਹਾਈ ਅਤੇ ਪ੍ਰੀਖਿਆ-ਕੇਂਦਰਿਤ ਅਭਿਆਸ ਇੱਕੋ ਥਾਂ।';

  @override
  String get homeSearchHint => 'ਪ੍ਰੀਖਿਆਵਾਂ, ਟੈਸਟ ਸੀਰੀਜ਼, ਵਿਸ਼ੇ ਖੋਜੋ...';

  @override
  String get homeContinueUnavailable => 'ਸਿੱਖਣਾ ਜਾਰੀ ਰੱਖੋ ਅਜੇ ਉਪਲਬਧ ਨਹੀਂ ਹੈ';

  @override
  String get homeKeepGoing => 'ਲੱਗੇ ਰਹੋ!';

  @override
  String homeTestsCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਹੁਣ ਤੱਕ $count ਟੈਸਟ ਪੂਰੇ।',
      one: 'ਹੁਣ ਤੱਕ 1 ਟੈਸਟ ਪੂਰਾ।',
    );
    return '$_temp0';
  }

  @override
  String get homeSearchTests => 'ਟੈਸਟ ਖੋਜੋ';

  @override
  String get homeOpenProfile => 'ਪ੍ਰੋਫਾਈਲ ਖੋਲ੍ਹੋ';

  @override
  String homeNotificationsUnreadA11y(int count) {
    return 'ਸੂਚਨਾਵਾਂ, $count ਅਣਪੜ੍ਹੀਆਂ';
  }

  @override
  String get homeNotificationsNoneA11y => 'ਸੂਚਨਾਵਾਂ, ਕੋਈ ਨਵੀਂ ਨਹੀਂ';

  @override
  String homeNotificationsUnread(int count) {
    return 'ਸੂਚਨਾਵਾਂ ($count ਅਣਪੜ੍ਹੀਆਂ)';
  }

  @override
  String get homeNotifications => 'ਸੂਚਨਾਵਾਂ';

  @override
  String get homeNextActionFailed => 'ਤੁਹਾਡਾ ਅਗਲਾ ਕਦਮ ਤਿਆਰ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get homeLearn => 'ਸਿੱਖੋ';

  @override
  String get homeRevision => 'ਦੁਹਰਾਈ';

  @override
  String get homeStore => 'ਸਟੋਰ';

  @override
  String get homeStrongMomentum => 'ਵਧੀਆ ਰਫ਼ਤਾਰ';

  @override
  String get homeKeepConsistency => 'ਲਗਾਤਾਰਤਾ ਬਣਾਈ ਰੱਖੋ';

  @override
  String get homeFocusAccuracy => 'ਪਹਿਲਾਂ ਸ਼ੁੱਧਤਾ \'ਤੇ ਧਿਆਨ ਦਿਓ';

  @override
  String get homeAvgScore => 'ਔਸਤ ਸਕੋਰ';

  @override
  String get homePerQuestion => 'ਪ੍ਰਤੀ ਸਵਾਲ';

  @override
  String homeQs(int count) {
    return '$count ਸਵਾਲ';
  }

  @override
  String get homeNoTests => 'ਅਜੇ ਕੋਈ ਟੈਸਟ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹੈ।';

  @override
  String get homeCaughtUp => 'ਤੁਸੀਂ ਸਾਰੇ ਮੌਜੂਦਾ ਸੁਝਾਅ ਪੂਰੇ ਕਰ ਲਏ ਹਨ।';

  @override
  String get homeBrowse => 'ਦੇਖੋ';

  @override
  String homeScorePct(int value) {
    return '$value% ਸਕੋਰ';
  }

  @override
  String homeAccuracyPct(int value) {
    return '$value% ਸ਼ੁੱਧਤਾ';
  }

  @override
  String homeDue(int count) {
    return '$count ਬਾਕੀ';
  }

  @override
  String get homeStudent => 'ਵਿਦਿਆਰਥੀ';

  @override
  String get homeGoodMorning => 'ਸ਼ੁਭ ਸਵੇਰ';

  @override
  String get homeGoodAfternoon => 'ਸਤਿ ਸ੍ਰੀ ਅਕਾਲ';

  @override
  String get homeGoodEvening => 'ਸ਼ੁਭ ਸ਼ਾਮ';

  @override
  String get storeEnterCoupon => 'ਪਹਿਲਾਂ ਕੂਪਨ ਕੋਡ ਦਰਜ ਕਰੋ।';

  @override
  String storeCouponApplied(String amount) {
    return 'ਕੂਪਨ ਲੱਗਿਆ • $amount ਦੀ ਬੱਚਤ';
  }

  @override
  String get storeChoosePlan => 'ਪਲਾਨ ਚੁਣੋ';

  @override
  String get storePlansFailed => 'ਪਲਾਨ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੇ';

  @override
  String get storeAlreadyActive => 'ਇਹ ਟੈਸਟ ਸੀਰੀਜ਼ ਪਹਿਲਾਂ ਹੀ ਚਾਲੂ ਹੈ।';

  @override
  String get storeOpenTestSeries => 'ਟੈਸਟ ਸੀਰੀਜ਼ ਖੋਲ੍ਹੋ';

  @override
  String get storeNoPlan => 'ਅਜੇ ਕੋਈ ਖਰੀਦ ਪਲਾਨ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String storePremiumFree(int premium, int free) {
    return '$premium ਪ੍ਰੀਮੀਅਮ ਟੈਸਟ • $free ਮੁਫ਼ਤ';
  }

  @override
  String get storeChooseAccessPlan => 'ਆਪਣਾ ਐਕਸੈਸ ਪਲਾਨ ਚੁਣੋ';

  @override
  String get storePublishedOnly => 'ਸਿਰਫ਼ ਹੁਣ ਪ੍ਰਕਾਸ਼ਿਤ ਪਲਾਨ ਦਿਖਾਏ ਗਏ ਹਨ।';

  @override
  String get storeHaveCoupon => 'ਕੂਪਨ ਹੈ?';

  @override
  String get storeCouponHint => 'ਕੂਪਨ ਕੋਡ ਦਰਜ ਕਰੋ';

  @override
  String get storeApply => 'ਲਗਾਓ';

  @override
  String get storeSelectedPlan => 'ਚੁਣਿਆ ਪਲਾਨ';

  @override
  String get continueLabel => 'ਜਾਰੀ ਰੱਖੋ';

  @override
  String storeTestsIncluded(int count) {
    return '$count ਸੀਰੀਜ਼ ਟੈਸਟ ਸ਼ਾਮਲ';
  }

  @override
  String storePercentOff(int percent) {
    return '$percent% ਛੋਟ';
  }

  @override
  String get storeOpenPaymentFailed => 'ਸੁਰੱਖਿਅਤ ਭੁਗਤਾਨ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕਿਆ।';

  @override
  String get storeIncompleteConfirmation =>
      'ਭੁਗਤਾਨ ਦੀ ਪੁਸ਼ਟੀ ਅਧੂਰੀ ਮਿਲੀ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਜਾਂਚੋ।';

  @override
  String get storePaymentNotCompleted => 'ਭੁਗਤਾਨ ਪੂਰਾ ਨਹੀਂ ਹੋਇਆ।';

  @override
  String get storeContinueWallet =>
      'ਭੁਗਤਾਨ ਪੂਰਾ ਕਰਨ ਲਈ ਆਪਣੇ ਵਾਲੇਟ ਵਿੱਚ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String storeContinueInWallet(String wallet) {
    return 'ਭੁਗਤਾਨ ਪੂਰਾ ਕਰਨ ਲਈ $wallet ਵਿੱਚ ਜਾਰੀ ਰੱਖੋ।';
  }

  @override
  String get storeActivationProcessing =>
      'ਭੁਗਤਾਨ ਮਿਲ ਗਿਆ ਹੈ ਪਰ ਐਕਟੀਵੇਸ਼ਨ ਅਜੇ ਚੱਲ ਰਹੀ ਹੈ। ਭੁਗਤਾਨ ਜਾਂਚੋ ਦਬਾਓ।';

  @override
  String get storeCheckout => 'ਚੈੱਕਆਊਟ';

  @override
  String get storeCheckoutFailed => 'ਚੈੱਕਆਊਟ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get storePlanUnavailable => 'ਇਹ ਪਲਾਨ ਹੁਣ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String get storeReviewPay => 'ਦੇਖੋ ਅਤੇ ਭੁਗਤਾਨ ਕਰੋ';

  @override
  String get storeCouponRevalidate =>
      'ਕੂਪਨ ਦੀ ਦੁਬਾਰਾ ਜਾਂਚ ਨਹੀਂ ਹੋ ਸਕੀ। ਵਾਪਸ ਜਾ ਕੇ ਦੁਬਾਰਾ ਲਗਾਓ।';

  @override
  String get storeVerifyPayment => 'ਭੁਗਤਾਨ ਜਾਂਚੋ';

  @override
  String storePayAmount(String amount) {
    return '$amount ਦਾ ਭੁਗਤਾਨ ਕਰੋ';
  }

  @override
  String get storeOrderSummary => 'ਆਰਡਰ ਸਾਰ';

  @override
  String storeAccess(String validity) {
    return '$validity ਐਕਸੈਸ';
  }

  @override
  String get storePlanPrice => 'ਪਲਾਨ ਕੀਮਤ';

  @override
  String get storeCouponDiscount => 'ਕੂਪਨ ਛੋਟ';

  @override
  String get storeTotalPayable => 'ਕੁੱਲ ਭੁਗਤਾਨ ਰਕਮ';

  @override
  String get storeUpiCards => 'UPI, ਕਾਰਡ ਅਤੇ ਹੋਰ';

  @override
  String get storeRazorpayBody =>
      'ਸੁਰੱਖਿਅਤ Razorpay ਚੈੱਕਆਊਟ ਵਿੱਚ UPI, ਕਾਰਡ, ਨੈੱਟ ਬੈਂਕਿੰਗ ਜਾਂ ਵਾਲੇਟ ਚੁਣੋ।';

  @override
  String storeCouponSaved(String code, String amount) {
    return '$code ਲੱਗਿਆ • ਤੁਹਾਡੀ ਬੱਚਤ $amount';
  }

  @override
  String get storeActivating => 'ਤੁਹਾਡੀ ਟੈਸਟ ਸੀਰੀਜ਼ ਚਾਲੂ ਹੋ ਰਹੀ ਹੈ…';

  @override
  String get storeKeepOpen => 'ਭੁਗਤਾਨ ਦੀ ਜਾਂਚ ਹੋਣ ਤੱਕ ਇਹ ਸਕ੍ਰੀਨ ਖੁੱਲ੍ਹੀ ਰੱਖੋ।';

  @override
  String get storeRazorpayNote =>
      'ਭੁਗਤਾਨ Razorpay ਰਾਹੀਂ ਸੁਰੱਖਿਅਤ ਢੰਗ ਨਾਲ ਹੁੰਦਾ ਹੈ। Examtree ਤੁਹਾਡੇ ਕਾਰਡ ਜਾਂ UPI ਵੇਰਵੇ ਕਦੇ ਸੇਵ ਨਹੀਂ ਕਰਦਾ।';

  @override
  String get validityAsPublished => 'ਪ੍ਰਕਾਸ਼ਿਤ ਮਿਆਦ ਅਨੁਸਾਰ';

  @override
  String validityMonths(int count) {
    return '$count ਮਹੀਨੇ';
  }

  @override
  String validityDays(int count) {
    return '$count ਦਿਨ';
  }

  @override
  String get paySuccessTitle => 'ਭੁਗਤਾਨ ਸਫਲ!';

  @override
  String get paySuccessBody =>
      'ਤੁਹਾਡੀ ਟੈਸਟ ਸੀਰੀਜ਼ ਅਨਲੌਕ ਹੋ ਗਈ ਹੈ ਅਤੇ ਤਿਆਰੀ ਲਈ ਤਿਆਰ ਹੈ।';

  @override
  String get payAccessActive => 'ਐਕਸੈਸ ਚਾਲੂ';

  @override
  String get payActive => 'ਚਾਲੂ';

  @override
  String get payMockTests => 'ਮੌਕ ਟੈਸਟ';

  @override
  String get payMockTestsBody => 'ਤੁਹਾਡੀ ਖਰੀਦੀ ਸੀਰੀਜ਼ ਦਾ ਪੂਰਾ ਐਕਸੈਸ';

  @override
  String get payAnalysis => 'ਵਿਸਤ੍ਰਿਤ ਵਿਸ਼ਲੇਸ਼ਣ';

  @override
  String get payAnalysisBody => 'ਕੋਸ਼ਿਸ਼ਾਂ, ਸ਼ੁੱਧਤਾ ਅਤੇ ਪ੍ਰਗਤੀ ਦੇਖੋ';

  @override
  String get payBilingual => 'ਦੋ-ਭਾਸ਼ੀ ਸਮੱਗਰੀ';

  @override
  String get payBilingualBody => 'ਪੂਰੀ ਸੀਰੀਜ਼ ਵਿੱਚ ਉਪਲਬਧ ਭਾਸ਼ਾਵਾਂ ਵਰਤੋ';

  @override
  String get paySolutions => 'ਵਿਸਤ੍ਰਿਤ ਹੱਲ';

  @override
  String get paySolutionsBody => 'ਹਰ ਕੋਸ਼ਿਸ਼ ਤੋਂ ਬਾਅਦ ਵਿਆਖਿਆ ਦੇਖੋ';

  @override
  String get paySafe => 'ਤੁਹਾਡੀ ਪ੍ਰਗਤੀ ਸੁਰੱਖਿਅਤ ਹੈ';

  @override
  String get paySafeBody =>
      'ਤੁਹਾਡੇ ਐਕਸੈਸ ਨਾਲ ਕੋਸ਼ਿਸ਼ਾਂ, ਵਿਸ਼ਲੇਸ਼ਣ ਅਤੇ ਬੁੱਕਮਾਰਕ ਸੁਰੱਖਿਅਤ ਰਹਿੰਦੇ ਹਨ।';

  @override
  String get payStart => 'ਹੁਣੇ ਸਿੱਖਣਾ ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get payStartBody =>
      'ਜਿੱਥੇ ਛੱਡਿਆ ਸੀ ਉੱਥੋਂ ਜਾਰੀ ਰੱਖੋ ਅਤੇ ਤਿਆਰੀ ਸਹੀ ਰਾਹ \'ਤੇ ਰੱਖੋ।';

  @override
  String get payOrder => 'ਆਰਡਰ';

  @override
  String get payViewReceipt => 'ਰਸੀਦ ਦੇਖੋ';

  @override
  String get readyTitle => 'ਤੁਸੀਂ ਤਿਆਰ ਹੋ!';

  @override
  String get readyBody =>
      'ਤੁਹਾਡੀ ExamTree ਟੈਸਟ ਸੀਰੀਜ਼ ਚਾਲੂ ਹੈ ਅਤੇ ਵਰਤੋਂ ਲਈ ਤਿਆਰ ਹੈ।';

  @override
  String get readyOpen => 'ਆਪਣੀ ਟੈਸਟ ਸੀਰੀਜ਼ ਖੋਲ੍ਹੋ';

  @override
  String get readyOpenBody =>
      'ਤੁਹਾਡੀ ਖਰੀਦੀ ਸੀਰੀਜ਼ ਹੁਣ ਮੇਰੀ ਟੈਸਟ ਸੀਰੀਜ਼ ਵਿੱਚ ਦਿਖਦੀ ਹੈ।';

  @override
  String get readyChoose => 'ਟੈਸਟ ਚੁਣੋ';

  @override
  String get readyChooseBody =>
      'ਫੁੱਲ ਮੌਕ, ਸੈਕਸ਼ਨਲ, PYQ ਜਾਂ ਵਿਸ਼ਾਵਾਰ ਟੈਸਟ ਨਾਲ ਸ਼ੁਰੂ ਕਰੋ।';

  @override
  String get readyTrack => 'ਆਪਣਾ ਪ੍ਰਦਰਸ਼ਨ ਦੇਖੋ';

  @override
  String get readyTrackBody =>
      'ਆਪਣੀ ਪ੍ਰੋਫਾਈਲ ਤੋਂ ਸਕੋਰ, ਸ਼ੁੱਧਤਾ, ਕੋਸ਼ਿਸ਼ਾਂ ਅਤੇ ਪ੍ਰਗਤੀ ਦੇਖੋ।';

  @override
  String get readyGoMySeries => 'ਮੇਰੀ ਟੈਸਟ ਸੀਰੀਜ਼ \'ਤੇ ਜਾਓ';

  @override
  String get readyViewOrder => 'ਆਰਡਰ ਵੇਰਵੇ ਦੇਖੋ';

  @override
  String get seriesLockedTitle => 'ਇਹ ਟੈਸਟ ਲਾਕ ਹੈ';

  @override
  String seriesFreeAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਇਸ ਸੀਰੀਜ਼ ਵਿੱਚ $count ਮੁਫ਼ਤ ਟੈਸਟ ਉਪਲਬਧ ਹਨ।',
      one: 'ਇਸ ਸੀਰੀਜ਼ ਵਿੱਚ 1 ਮੁਫ਼ਤ ਟੈਸਟ ਉਪਲਬਧ ਹੈ।',
    );
    return '$_temp0';
  }

  @override
  String get seriesTryFree => 'ਮੁਫ਼ਤ ਟੈਸਟ ਅਜ਼ਮਾਓ';

  @override
  String get seriesViewPlansUnlock => 'ਪਲਾਨ ਦੇਖੋ ਅਤੇ ਅਨਲੌਕ ਕਰੋ';

  @override
  String get seriesMaybeLater => 'ਬਾਅਦ ਵਿੱਚ';

  @override
  String seriesStructuredPractice(String exam) {
    return '$exam ਲਈ ਵਿਵਸਥਿਤ ਮੌਕ-ਟੈਸਟ ਅਭਿਆਸ।';
  }

  @override
  String get seriesComingSoon => 'ਜਲਦ ਆ ਰਿਹਾ ਹੈ';

  @override
  String get seriesActive => 'ਚਾਲੂ';

  @override
  String get seriesUnavailable => 'ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get seriesInPreparation => 'ਸਮੱਗਰੀ ਤਿਆਰ ਹੋ ਰਹੀ ਹੈ';

  @override
  String seriesPercentComplete(int percent) {
    return '$percent% ਪੂਰਾ';
  }

  @override
  String seriesTestsFraction(int done, int total) {
    return '$done/$total ਟੈਸਟ';
  }

  @override
  String get seriesPracticeTime => 'ਅਭਿਆਸ ਸਮਾਂ';

  @override
  String get seriesProgress => 'ਪ੍ਰਗਤੀ';

  @override
  String get seriesTabOverview => 'ਝਲਕ';

  @override
  String get seriesTabTestList => 'ਟੈਸਟ ਸੂਚੀ';

  @override
  String get seriesTabSyllabus => 'ਸਿਲੇਬਸ';

  @override
  String get seriesTabPattern => 'ਪ੍ਰੀਖਿਆ ਪੈਟਰਨ';

  @override
  String get seriesTabReviews => 'ਸਮੀਖਿਆਵਾਂ';

  @override
  String get seriesTabFaqs => 'ਸਵਾਲ-ਜਵਾਬ';

  @override
  String get seriesSequential => 'ਤਰਤੀਬ ਨਾਲ ਅੱਗੇ ਵਧੋ';

  @override
  String get seriesScoreGated => 'ਸਕੋਰ ਦੇ ਆਧਾਰ \'ਤੇ ਅੱਗੇ ਵਧੋ';

  @override
  String get seriesOpenProgression => 'ਕਿਸੇ ਵੀ ਤਰਤੀਬ ਵਿੱਚ ਦਿਓ';

  @override
  String get seriesAbout => 'ਇਸ ਸੀਰੀਜ਼ ਬਾਰੇ';

  @override
  String seriesOrganisedFor(String exam) {
    return 'ਇਹ ਸੀਰੀਜ਼ $exam ਦੇ ਵਿਵਸਥਿਤ ਅਭਿਆਸ ਲਈ ਬਣਾਈ ਗਈ ਹੈ।';
  }

  @override
  String get seriesIncluded => 'ਕੀ ਸ਼ਾਮਲ ਹੈ';

  @override
  String seriesRequired(int count) {
    return '$count ਲਾਜ਼ਮੀ';
  }

  @override
  String get seriesWhyChoose => 'ਇਹ ਸੀਰੀਜ਼ ਕਿਉਂ ਚੁਣੋ';

  @override
  String get seriesWhyProgress => 'ਪ੍ਰਗਤੀ ਟ੍ਰੈਕਿੰਗ';

  @override
  String get seriesWhyProgressBody =>
      'ਪੂਰੇ ਹੋਏ ਟੈਸਟ ਅਤੇ ਤੁਹਾਡਾ ਅਗਲਾ ਟੈਸਟ ਹਮੇਸ਼ਾ ਦਿਖਦੇ ਰਹਿੰਦੇ ਹਨ।';

  @override
  String get seriesWhyUnlock => 'ਸਾਫ਼ ਅਨਲੌਕ ਨਿਯਮ';

  @override
  String get seriesWhyUnlockBody =>
      'ਟੈਸਟ ਖੋਲ੍ਹਣ ਤੋਂ ਪਹਿਲਾਂ ਸਮੇਂ ਅਤੇ ਪ੍ਰਗਤੀ ਆਧਾਰਿਤ ਲਾਕ ਦਿਖਾਏ ਜਾਂਦੇ ਹਨ।';

  @override
  String get seriesWhyInstructions => 'ਕੋਸ਼ਿਸ਼ ਤੋਂ ਪਹਿਲਾਂ ਹਦਾਇਤਾਂ';

  @override
  String get seriesWhyInstructionsBody =>
      'ਹਰ ਅਨਲੌਕ ਟੈਸਟ ਟਾਈਮਰ ਸ਼ੁਰੂ ਹੋਣ ਤੋਂ ਪਹਿਲਾਂ ਆਪਣੇ ਵੇਰਵੇ ਅਤੇ ਹਦਾਇਤਾਂ ਦਿਖਾਉਂਦਾ ਹੈ।';

  @override
  String get seriesNoTests => 'ਇਸ ਸੀਰੀਜ਼ ਵਿੱਚ ਅਜੇ ਕੋਈ ਟੈਸਟ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String seriesTypeCountA11y(String label, int count) {
    return '$label, $count ਟੈਸਟ';
  }

  @override
  String get seriesNoPattern => 'ਅਜੇ ਕੋਈ ਟੈਸਟ ਪੈਟਰਨ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String get seriesPattern => 'ਸੀਰੀਜ਼ ਪੈਟਰਨ';

  @override
  String seriesMinTotal(int minutes) {
    return 'ਕੁੱਲ $minutes ਮਿੰਟ';
  }

  @override
  String get seriesBreakdown => 'ਟੈਸਟ-ਵਾਰ ਵੇਰਵਾ';

  @override
  String seriesSyllabusBody(String exam) {
    return '$exam ਦੀ ਵਿਸ਼ਾਵਾਰ ਪੂਰੀ ਤਿਆਰੀ। ਹੇਠਾਂ ਦੇ ਟੈਸਟ ਸਮੂਹ ਪ੍ਰਕਾਸ਼ਿਤ ਸੀਰੀਜ਼ ਸੂਚੀ ਤੋਂ ਬਣੇ ਹਨ।';
  }

  @override
  String get seriesSyllabusEmpty => 'ਟੈਸਟ ਪ੍ਰਕਾਸ਼ਿਤ ਹੋਣ \'ਤੇ ਸਿਲੇਬਸ ਦਿਖੇਗਾ।';

  @override
  String seriesPublishedTestsQuestions(int tests, int questions) {
    return '$tests ਪ੍ਰਕਾਸ਼ਿਤ ਟੈਸਟ · $questions ਸਵਾਲ';
  }

  @override
  String get seriesReviewsEmpty =>
      'ਪ੍ਰਕਾਸ਼ਿਤ ਸਮੀਖਿਆਵਾਂ ਉਪਲਬਧ ਹੋਣ \'ਤੇ ਇੱਥੇ ਦਿਖਣਗੀਆਂ।';

  @override
  String get seriesStudentReviews => 'ਵਿਦਿਆਰਥੀਆਂ ਦੀਆਂ ਸਮੀਖਿਆਵਾਂ';

  @override
  String seriesRatedReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਰੇਟਡ ਸਮੀਖਿਆਵਾਂ',
      one: '1 ਰੇਟਡ ਸਮੀਖਿਆ',
    );
    return '$_temp0';
  }

  @override
  String get faqIncludedQ => 'ਇਸ ਟੈਸਟ ਸੀਰੀਜ਼ ਵਿੱਚ ਕੀ ਸ਼ਾਮਲ ਹੈ?';

  @override
  String faqIncludedA(int tests, int questions) {
    return '$tests ਪ੍ਰਕਾਸ਼ਿਤ ਟੈਸਟ, ਕੁੱਲ $questions ਸਵਾਲ, ਲਾਈਵ ਸੂਚੀ ਅਤੇ ਤੁਹਾਡੇ ਐਕਸੈਸ ਪਲਾਨ ਅਨੁਸਾਰ।';
  }

  @override
  String get faqExplanationsQ => 'ਕੀ ਵਿਆਖਿਆ ਉਪਲਬਧ ਹੈ?';

  @override
  String get faqExplanationsA =>
      'ਪੂਰੀਆਂ ਕੋਸ਼ਿਸ਼ਾਂ ਦੀ ਸਮੀਖਿਆ ਟੈਸਟ ਵਿੱਚ ਉਪਲਬਧ ਵਿਆਖਿਆ ਅਤੇ ਵਿਸ਼ਲੇਸ਼ਣ ਨਾਲ ਕੀਤੀ ਜਾ ਸਕਦੀ ਹੈ।';

  @override
  String get faqMultipleQ => 'ਕੀ ਮੈਂ ਇੱਕ ਟੈਸਟ ਕਈ ਵਾਰ ਦੇ ਸਕਦਾ ਹਾਂ?';

  @override
  String get faqMultipleA =>
      'ਕੋਸ਼ਿਸ਼ਾਂ ਦੀ ਹੱਦ ਟੈਸਟ ਹਦਾਇਤਾਂ ਪੰਨੇ \'ਤੇ ਦਿਖਦੀ ਹੈ ਅਤੇ ਟੈਸਟ ਸੈਟਿੰਗ ਨਾਲ ਲਾਗੂ ਹੁੰਦੀ ਹੈ।';

  @override
  String get faqLanguageQ => 'ਕੀ ਮੈਂ ਸਵਾਲਾਂ ਦੀ ਭਾਸ਼ਾ ਬਦਲ ਸਕਦਾ ਹਾਂ?';

  @override
  String get faqLanguageA =>
      'ਟੈਸਟ ਸ਼ੁਰੂ ਕਰਨ ਤੋਂ ਪਹਿਲਾਂ ਉਪਲਬਧ ਭਾਸ਼ਾਵਾਂ ਦਿਖਾਈਆਂ ਜਾਂਦੀਆਂ ਹਨ। ਇਹ ਪ੍ਰਕਾਸ਼ਿਤ ਸਵਾਲਾਂ \'ਤੇ ਨਿਰਭਰ ਕਰਦਾ ਹੈ।';

  @override
  String get faqExpiryQ => 'ਮੇਰਾ ਐਕਸੈਸ ਖ਼ਤਮ ਹੋਣ \'ਤੇ ਕੀ ਹੋਵੇਗਾ?';

  @override
  String get faqExpiryA =>
      'ਤੁਸੀਂ ਮੇਰੀ ਟੈਸਟ ਸੀਰੀਜ਼ ਤੋਂ ਸੀਰੀਜ਼ ਰੀਨਿਊ ਕਰ ਸਕਦੇ ਹੋ। ਮੌਜੂਦਾ ਪ੍ਰਗਤੀ ਅਤੇ ਵਿਸ਼ਲੇਸ਼ਣ ਤੁਹਾਡੇ ਖਾਤੇ ਨਾਲ ਜੁੜੇ ਰਹਿੰਦੇ ਹਨ।';

  @override
  String get faqPreviousQ => 'ਮੈਂ ਆਪਣੀਆਂ ਪਿਛਲੀਆਂ ਕੋਸ਼ਿਸ਼ਾਂ ਕਿੱਥੇ ਦੇਖ ਸਕਦਾ ਹਾਂ?';

  @override
  String get faqPreviousA =>
      'ਪੂਰੀਆਂ ਕੋਸ਼ਿਸ਼ਾਂ ਅਤੇ ਪ੍ਰਦਰਸ਼ਨ ਦੇਖਣ ਲਈ ਮੇਰੀ ਟੈਸਟ ਸੀਰੀਜ਼, ਪ੍ਰੋਫਾਈਲ ਜਾਂ ਨਤੀਜੇ ਖੋਲ੍ਹੋ।';

  @override
  String get seriesYourProgress => 'ਤੁਹਾਡੀ ਸੀਰੀਜ਼ ਪ੍ਰਗਤੀ';

  @override
  String seriesCompletedOf(int done, int total) {
    return '$total ਵਿੱਚੋਂ $done ਟੈਸਟ ਪੂਰੇ';
  }

  @override
  String get typeFullTitle => 'ਫੁੱਲ ਲੈਂਥ ਮੌਕ ਟੈਸਟ';

  @override
  String get typeFullSubtitle => 'ਨਵੇਂ ਪੈਟਰਨ \'ਤੇ ਪੂਰੇ ਸਿਲੇਬਸ ਦੇ ਟੈਸਟ';

  @override
  String get typeSectionalTitle => 'ਸੈਕਸ਼ਨਲ ਟੈਸਟ';

  @override
  String get typeSectionalSubtitle => 'ਵਿਸ਼ਾਵਾਰ ਅਭਿਆਸ ਟੈਸਟ';

  @override
  String get typeTopicTitle => 'ਟੌਪਿਕ-ਵਾਰ ਟੈਸਟ';

  @override
  String get typeTopicSubtitle => 'ਜ਼ਰੂਰੀ ਟੌਪਿਕਾਂ \'ਤੇ ਕੇਂਦਰਿਤ ਅਭਿਆਸ';

  @override
  String get typePyqTitle => 'ਪਿਛਲੇ ਸਾਲ ਦੇ ਪੇਪਰ';

  @override
  String get typePyqSubtitle => 'ਸਮੀਖਿਆ ਸਮੇਤ ਪਿਛਲੇ ਪ੍ਰੀਖਿਆ ਪੇਪਰ';

  @override
  String get typeFullTab => 'ਫੁੱਲ';

  @override
  String get typeSectionalTab => 'ਸੈਕਸ਼ਨਲ';

  @override
  String get typeTopicTab => 'ਟੌਪਿਕ-ਵਾਰ';

  @override
  String get typePyqTab => 'PYQ';

  @override
  String get seriesStateCompleted => 'ਪੂਰਾ';

  @override
  String get seriesStatePremium => 'ਪ੍ਰੀਮੀਅਮ';

  @override
  String get seriesStateReady => 'ਤਿਆਰ';

  @override
  String get seriesStateLocked => 'ਲਾਕ';

  @override
  String get seriesOptional => 'ਵਿਕਲਪਿਕ';

  @override
  String get seriesRequiredTag => 'ਲਾਜ਼ਮੀ';

  @override
  String seriesBestScore(String score) {
    return 'ਸਭ ਤੋਂ ਵਧੀਆ ਸਕੋਰ: $score';
  }

  @override
  String get seriesOpenAgain => 'ਟੈਸਟ ਦੁਬਾਰਾ ਖੋਲ੍ਹੋ';

  @override
  String get seriesViewInstructions => 'ਹਦਾਇਤਾਂ ਦੇਖੋ';

  @override
  String get seriesUnlockPremium => 'ਪ੍ਰੀਮੀਅਮ ਟੈਸਟ ਅਨਲੌਕ ਕਰੋ';

  @override
  String get seriesProgressLabel => 'ਸੀਰੀਜ਼ ਪ੍ਰਗਤੀ';

  @override
  String get seriesStatus => 'ਸੀਰੀਜ਼ ਸਥਿਤੀ';

  @override
  String get seriesUpNext => 'ਅਗਲਾ';

  @override
  String get seriesPremiumRequired => 'ਪ੍ਰੀਮੀਅਮ ਐਕਸੈਸ ਲਾਜ਼ਮੀ';

  @override
  String seriesFromPrice(String price) {
    return '$price ਤੋਂ';
  }

  @override
  String get seriesAllCompleted => 'ਸਾਰੇ ਟੈਸਟ ਪੂਰੇ';

  @override
  String get seriesNoneAvailable => 'ਅਜੇ ਕੋਈ ਟੈਸਟ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get seriesViewPlans => 'ਪਲਾਨ ਦੇਖੋ';

  @override
  String get seriesReviewTests => 'ਟੈਸਟ ਦੇਖੋ';

  @override
  String get seriesOpenTest => 'ਟੈਸਟ ਖੋਲ੍ਹੋ';

  @override
  String get seriesLoadFailed => 'ਟੈਸਟ ਸੀਰੀਜ਼ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get seriesCheckConnection => 'ਇੰਟਰਨੈੱਟ ਜਾਂਚੋ ਅਤੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginLetSBuildYourExam => 'ਆਓ ਤੁਹਾਡੀ ਪ੍ਰੀਖਿਆ ਸਫਲਤਾ ਬਣਾਈਏ';

  @override
  String get loginMasterConceptsPracticeSmarterGet =>
      'ਕਾਂਸੈਪਟ ਸਮਝੋ। ਸਮਝਦਾਰੀ ਨਾਲ ਅਭਿਆਸ ਕਰੋ। ਅਸਲ ਨਤੀਜੇ ਪਾਓ।';

  @override
  String get loginPracticeTheWayRealExams =>
      'ਉਵੇਂ ਹੀ ਅਭਿਆਸ ਕਰੋ ਜਿਵੇਂ ਅਸਲ ਪ੍ਰੀਖਿਆ ਪੁੱਛਦੀ ਹੈ';

  @override
  String get loginUseFocusedMockTestsAnd =>
      'ਕੇਂਦਰਿਤ ਮੌਕ ਟੈਸਟਾਂ ਅਤੇ ਵਿਸਤ੍ਰਿਤ ਹੱਲਾਂ ਨਾਲ ਤਿਆਰੀ ਨੂੰ ਪ੍ਰੀਖਿਆ ਲਈ ਤਿਆਰ ਬਣਾਓ।';

  @override
  String get loginKnowWhatToReviseNext => 'ਜਾਣੋ ਅੱਗੇ ਕੀ ਦੁਹਰਾਉਣਾ ਹੈ';

  @override
  String get loginContinueWhereYouLeftOff =>
      'ਜਿੱਥੇ ਛੱਡਿਆ ਸੀ ਉੱਥੋਂ ਜਾਰੀ ਰੱਖੋ ਅਤੇ ਆਪਣੀ ਪ੍ਰਗਤੀ ਨਾਲ ਦੁਹਰਾਈ ਨੂੰ ਸਹੀ ਦਿਸ਼ਾ ਦਿਓ।';

  @override
  String get loginTooManyVerificationAttemptsPlease =>
      'ਬਹੁਤ ਜ਼ਿਆਦਾ ਕੋਸ਼ਿਸ਼ਾਂ ਹੋ ਗਈਆਂ। ਥੋੜ੍ਹਾ ਰੁਕ ਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginSmsVerificationIsTemporarilyUnavailable =>
      'SMS ਤਸਦੀਕ ਅਜੇ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। ਬਾਅਦ ਵਿੱਚ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginThisExamtreeBuildIsNot =>
      'ਇਹ ExamTree ਵਰਜ਼ਨ ਫ਼ੋਨ ਸਾਈਨ-ਇਨ ਲਈ ਅਧਿਕਾਰਤ ਨਹੀਂ ਹੈ।';

  @override
  String get loginPhoneVerificationCouldNotBe =>
      'ਫ਼ੋਨ ਤਸਦੀਕ ਦੀ ਪੁਸ਼ਟੀ ਨਹੀਂ ਹੋ ਸਕੀ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginCouldNotReachTheVerification =>
      'ਤਸਦੀਕ ਸੇਵਾ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚ ਸਕੇ। ਇੰਟਰਨੈੱਟ ਜਾਂਚੋ ਅਤੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginThisVerificationSessionHasExpired =>
      'ਇਹ ਤਸਦੀਕ ਸੈਸ਼ਨ ਖ਼ਤਮ ਹੋ ਗਿਆ ਹੈ। ਨਵਾਂ OTP ਮੰਗਵਾਓ।';

  @override
  String get loginPhoneSignInIsNot =>
      'ਇਸ ExamTree ਵਰਜ਼ਨ ਵਿੱਚ ਫ਼ੋਨ ਸਾਈਨ-ਇਨ ਚਾਲੂ ਨਹੀਂ ਹੈ।';

  @override
  String get loginGoogleSignInIsTemporarily =>
      'Google ਸਾਈਨ-ਇਨ ਅਜੇ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। ਬਾਅਦ ਵਿੱਚ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginThisEmailAlreadyHasAn =>
      'ਇਸ ਈਮੇਲ ਦਾ ExamTree ਸਾਈਨ-ਇਨ ਤਰੀਕਾ ਪਹਿਲਾਂ ਤੋਂ ਹੈ। ਪਹਿਲਾਂ ਉਸ ਤਰੀਕੇ ਨਾਲ ਸਾਈਨ ਇਨ ਕਰੋ, ਫਿਰ Google ਦੁਬਾਰਾ ਅਜ਼ਮਾਓ।';

  @override
  String get loginGoogleDidNotProvideA =>
      'Google ਨੇ ਇਸ ਖਾਤੇ ਲਈ ਤਸਦੀਕਸ਼ੁਦਾ ਈਮੇਲ ਨਹੀਂ ਦਿੱਤੀ।';

  @override
  String get loginGoogleSignInCouldNot =>
      'Google ਸਾਈਨ-ਇਨ ਸੇਵਾ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚ ਸਕਿਆ। ਇੰਟਰਨੈੱਟ ਜਾਂਚੋ ਅਤੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginAppleSignInWasCanceled =>
      'Apple ਸਾਈਨ-ਇਨ ਰੱਦ ਹੋਇਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginAppleSignInIsTemporarily =>
      'Apple ਸਾਈਨ-ਇਨ ਅਜੇ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। ਬਾਅਦ ਵਿੱਚ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginThisEmailAlreadyHasAn2 =>
      'ਇਸ ਈਮੇਲ ਦਾ ExamTree ਸਾਈਨ-ਇਨ ਤਰੀਕਾ ਪਹਿਲਾਂ ਤੋਂ ਹੈ। ਪਹਿਲਾਂ ਉਸ ਤਰੀਕੇ ਨਾਲ ਸਾਈਨ ਇਨ ਕਰੋ, ਫਿਰ Apple ਦੁਬਾਰਾ ਅਜ਼ਮਾਓ।';

  @override
  String get loginAppleDidNotProvideA =>
      'Apple ਨੇ ਇਸ ਖਾਤੇ ਲਈ ਵਰਤਣਯੋਗ ਤਸਦੀਕਸ਼ੁਦਾ ਈਮੇਲ ਨਹੀਂ ਦਿੱਤੀ।';

  @override
  String get loginAppleSignInCouldNot =>
      'Apple ਸਾਈਨ-ਇਨ ਸੇਵਾ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚ ਸਕਿਆ। ਇੰਟਰਨੈੱਟ ਜਾਂਚੋ ਅਤੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginResetPassword => 'ਪਾਸਵਰਡ ਰੀਸੈੱਟ ਕਰੋ';

  @override
  String get loginRecoverYourAccount => 'ਆਪਣਾ ਖਾਤਾ ਵਾਪਸ ਪਾਓ';

  @override
  String get loginEnterTheEmailYouUse =>
      'ExamTree ਲਈ ਵਰਤੀ ਈਮੇਲ ਦਰਜ ਕਰੋ, ਅਸੀਂ ਪਾਸਵਰਡ ਰੀਸੈੱਟ ਹਦਾਇਤਾਂ ਭੇਜਾਂਗੇ।';

  @override
  String get loginEmail => 'ਈਮੇਲ';

  @override
  String get loginForPrivacyTheConfirmationScreen =>
      'ਪਰਦੇਦਾਰੀ ਲਈ, ਪੁਸ਼ਟੀ ਸਕ੍ਰੀਨ ਇਹ ਨਹੀਂ ਦੱਸਦੀ ਕਿ ਈਮੇਲ ਰਜਿਸਟਰਡ ਹੈ ਜਾਂ ਨਹੀਂ।';

  @override
  String get loginBackToSignIn => 'ਸਾਈਨ ਇਨ \'ਤੇ ਵਾਪਸ ਜਾਓ';

  @override
  String get loginCheckYourEmail => 'ਆਪਣੀ ਈਮੇਲ ਦੇਖੋ';

  @override
  String get loginCheckYourSpamFolderToo =>
      'ਸਪੈਮ ਫ਼ੋਲਡਰ ਵੀ ਦੇਖੋ। ਪਰਦੇਦਾਰੀ ਲਈ ਅਸੀਂ ਨਹੀਂ ਦੱਸਦੇ ਕਿ ਈਮੇਲ ਰਜਿਸਟਰਡ ਹੈ ਜਾਂ ਨਹੀਂ।';

  @override
  String get loginSendingAnotherResetEmail =>
      'ਇੱਕ ਹੋਰ ਰੀਸੈੱਟ ਈਮੇਲ ਭੇਜੀ ਜਾ ਰਹੀ ਹੈ…';

  @override
  String get loginUseAnotherEmail => 'ਹੋਰ ਈਮੇਲ ਵਰਤੋ';

  @override
  String get loginEnterAValidEmailAddress => 'ਸਹੀ ਈਮੇਲ ਪਤਾ ਦਰਜ ਕਰੋ।';

  @override
  String get loginEnterYourPassword => 'ਆਪਣਾ ਪਾਸਵਰਡ ਦਰਜ ਕਰੋ।';

  @override
  String get loginPreparingSignIn => 'ਸਾਈਨ-ਇਨ ਤਿਆਰ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get loginUnableToSignInPlease =>
      'ਸਾਈਨ ਇਨ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginEnterAValidMobileNumber => 'ਸਹੀ ਮੋਬਾਈਲ ਨੰਬਰ ਦਰਜ ਕਰੋ।';

  @override
  String get loginTheOtpYouEnteredIs => 'ਤੁਹਾਡਾ ਦਰਜ ਕੀਤਾ OTP ਗਲਤ ਹੈ।';

  @override
  String get loginUnableToVerifyThisMobile =>
      'ਇਹ ਮੋਬਾਈਲ ਨੰਬਰ ਤਸਦੀਕ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginEnterAValid10Digit => 'ਸਹੀ 10 ਅੰਕਾਂ ਦਾ ਮੋਬਾਈਲ ਨੰਬਰ ਦਰਜ ਕਰੋ।';

  @override
  String get loginSendingOtp => 'OTP ਭੇਜਿਆ ਜਾ ਰਿਹਾ ਹੈ…';

  @override
  String get loginUnableToSendTheOtp =>
      'OTP ਨਹੀਂ ਭੇਜਿਆ ਜਾ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginRequestANewOtpFirst => 'ਪਹਿਲਾਂ ਨਵਾਂ OTP ਮੰਗਵਾਓ।';

  @override
  String get loginEnterThe6DigitOtp => '6 ਅੰਕਾਂ ਦਾ OTP ਦਰਜ ਕਰੋ।';

  @override
  String get loginVerifyingOtp => 'OTP ਤਸਦੀਕ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get loginUnableToVerifyTheOtp =>
      'OTP ਤਸਦੀਕ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginSendingANewOtp => 'ਨਵਾਂ OTP ਭੇਜਿਆ ਜਾ ਰਿਹਾ ਹੈ…';

  @override
  String get loginUnableToResendTheOtp =>
      'OTP ਦੁਬਾਰਾ ਨਹੀਂ ਭੇਜਿਆ ਜਾ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginPreparingGoogleSignIn => 'Google ਸਾਈਨ-ਇਨ ਤਿਆਰ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get loginGoogleSignInWasCanceled =>
      'Google ਸਾਈਨ-ਇਨ ਰੱਦ ਹੋਇਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginGoogleSignInCouldNot2 =>
      'Google ਸਾਈਨ-ਇਨ ਪੂਰਾ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginUnableToSignInWith =>
      'Google ਨਾਲ ਸਾਈਨ ਇਨ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginPreparingAppleSignIn => 'Apple ਸਾਈਨ-ਇਨ ਤਿਆਰ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get loginAppleSignInCouldNot2 =>
      'Apple ਸਾਈਨ-ਇਨ ਪੂਰਾ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginUnableToSignInWith2 =>
      'Apple ਨਾਲ ਸਾਈਨ ਇਨ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get loginEnterYourName => 'ਆਪਣਾ ਨਾਮ ਦਰਜ ਕਰੋ।';

  @override
  String get loginNameMustBe80Characters =>
      'ਨਾਮ 80 ਅੱਖਰਾਂ ਜਾਂ ਘੱਟ ਦਾ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ।';

  @override
  String get loginUseAtLeast6Characters => 'ਪਾਸਵਰਡ ਵਿੱਚ ਘੱਟੋ-ਘੱਟ 6 ਅੱਖਰ ਰੱਖੋ।';

  @override
  String get loginPasswordsDoNotMatch => 'ਪਾਸਵਰਡ ਮੇਲ ਨਹੀਂ ਖਾਂਦੇ।';

  @override
  String get loginPreparingAccountSetup => 'ਖਾਤਾ ਬਣਾਉਣ ਦੀ ਤਿਆਰੀ ਹੋ ਰਹੀ ਹੈ…';

  @override
  String get loginUnableToCreateYourAccount =>
      'ਤੁਹਾਡਾ ਖਾਤਾ ਨਹੀਂ ਬਣ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get authCreateYourExamtreeAccount => 'ਆਪਣਾ ExamTree ਖਾਤਾ ਬਣਾਓ';

  @override
  String get authSetUpYourAccountAnd => 'ਖਾਤਾ ਬਣਾਓ ਅਤੇ ਆਪਣੀ ਤਿਆਰੀ ਸਿੰਕ ਰੱਖੋ।';

  @override
  String get authSecureSignInYourProgress =>
      'ਸੁਰੱਖਿਅਤ ਸਾਈਨ-ਇਨ। ਤੁਹਾਡੀ ਪ੍ਰਗਤੀ ਸਿੰਕ ਰਹਿੰਦੀ ਹੈ।';

  @override
  String get authLoginWithMobileNumber => 'ਮੋਬਾਈਲ ਨੰਬਰ ਨਾਲ ਲੌਗਇਨ ਕਰੋ';

  @override
  String get authWeLlSendYouA => 'ਅਸੀਂ ਤੁਹਾਨੂੰ ਇੱਕ ਵਾਰ ਦਾ ਪਾਸਵਰਡ (OTP) ਭੇਜਾਂਗੇ';

  @override
  String get authEnterMobileNumber => 'ਮੋਬਾਈਲ ਨੰਬਰ ਦਰਜ ਕਰੋ';

  @override
  String get authGetOtp => 'OTP ਪ੍ਰਾਪਤ ਕਰੋ';

  @override
  String get authEnterOtp => 'OTP ਦਰਜ ਕਰੋ';

  @override
  String get authChange => 'ਬਦਲੋ';

  @override
  String get authVerifyContinue => 'ਤਸਦੀਕ ਕਰੋ ਅਤੇ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get authContinueWithGoogle => 'Google ਨਾਲ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get authContinueWithEmail => 'ਈਮੇਲ ਨਾਲ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get authContinueWithApple => 'Apple ਨਾਲ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get authSignInWithEmail => 'ਈਮੇਲ ਨਾਲ ਸਾਈਨ ਇਨ ਕਰੋ';

  @override
  String get authName => 'ਨਾਮ';

  @override
  String get authPassword => 'ਪਾਸਵਰਡ';

  @override
  String get authConfirmPassword => 'ਪਾਸਵਰਡ ਦੀ ਪੁਸ਼ਟੀ ਕਰੋ';

  @override
  String get authForgotPassword => 'ਪਾਸਵਰਡ ਭੁੱਲ ਗਏ?';

  @override
  String get caThisCurrentAffairsItemCould =>
      'ਇਹ ਕਰੰਟ ਅਫੇਅਰਜ਼ ਆਈਟਮ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕੀ।';

  @override
  String get caUnableToLoadCurrentAffairs => 'ਕਰੰਟ ਅਫੇਅਰਜ਼ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੇ';

  @override
  String get caLatestUpdates => 'ਤਾਜ਼ਾ ਅੱਪਡੇਟ';

  @override
  String get caStayReadyForWhatChanged => 'ਜੋ ਬਦਲਿਆ ਹੈ, ਉਸ ਲਈ ਤਿਆਰ ਰਹੋ।';

  @override
  String get caReadPublishedUpdatesInYour =>
      'ਪ੍ਰਕਾਸ਼ਿਤ ਅੱਪਡੇਟ ਆਪਣੀ ਪਸੰਦੀਦਾ ਭਾਸ਼ਾ ਵਿੱਚ ਪੜ੍ਹੋ ਅਤੇ ਪ੍ਰੀਖਿਆ ਨਾਲ ਜੁੜੀਆਂ ਘਟਨਾਵਾਂ ਨੇੜੇ ਰੱਖੋ।';

  @override
  String get caNoCurrentAffairsArePublished =>
      'ਅਜੇ ਕੋਈ ਕਰੰਟ ਅਫੇਅਰਜ਼ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹੈ।';

  @override
  String get caNewPublishedUpdatesWillAppear =>
      'ਨਵੇਂ ਪ੍ਰਕਾਸ਼ਿਤ ਅੱਪਡੇਟ ਇੱਥੇ ਆਪਣੇ ਆਪ ਦਿਖਣਗੇ।';

  @override
  String get caNoPublishedItemsMatchThis =>
      'ਇਸ ਫਾਰਮੈਟ ਵਿੱਚ ਅਜੇ ਕੋਈ ਪ੍ਰਕਾਸ਼ਿਤ ਆਈਟਮ ਨਹੀਂ ਹੈ।';

  @override
  String get myExamsMyExams => 'ਮੇਰੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ';

  @override
  String get myExamsUnableToLoadYourExam =>
      'ਤੁਹਾਡੀ ਪ੍ਰੀਖਿਆ ਸੂਚੀ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀ';

  @override
  String get myExamsMyExamsUpdated => 'ਮੇਰੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ ਅੱਪਡੇਟ ਹੋਈਆਂ।';

  @override
  String get myExamsUnableToSaveYourSelected =>
      'ਤੁਹਾਡੀਆਂ ਚੁਣੀਆਂ ਪ੍ਰੀਖਿਆਵਾਂ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀਆਂ।';

  @override
  String get myExamsSearchExamsOrExamFamilies =>
      'ਪ੍ਰੀਖਿਆਵਾਂ ਜਾਂ ਪ੍ਰੀਖਿਆ ਸਮੂਹ ਖੋਜੋ';

  @override
  String get myExamsChooseWhatYouArePreparing =>
      'ਚੁਣੋ ਤੁਸੀਂ ਕਿਸ ਦੀ ਤਿਆਰੀ ਕਰ ਰਹੇ ਹੋ';

  @override
  String get myExamsExamtreeWillUseTheseChoices =>
      'ExamTree ਇਨ੍ਹਾਂ ਚੋਣਾਂ ਨਾਲ ਟੈਸਟ, ਮੁਫ਼ਤ ਸਮੱਗਰੀ ਅਤੇ ਜ਼ਰੂਰੀ ਅੱਪਡੇਟ ਵਿਵਸਥਿਤ ਕਰੇਗਾ। ਤੁਸੀਂ ਇਨ੍ਹਾਂ ਨੂੰ ਕਦੇ ਵੀ ਬਦਲ ਸਕਦੇ ਹੋ।';

  @override
  String get myExamsClearSelection => 'ਚੋਣ ਹਟਾਓ';

  @override
  String get myExamsNoExamsMatchThatSearch =>
      'ਇਸ ਖੋਜ ਨਾਲ ਕੋਈ ਪ੍ਰੀਖਿਆ ਮੇਲ ਨਹੀਂ ਖਾਂਦੀ।';

  @override
  String get myExamsTryTheExamNameCode =>
      'ਪ੍ਰੀਖਿਆ ਦਾ ਨਾਮ, ਕੋਡ ਜਾਂ ਪ੍ਰੀਖਿਆ ਸਮੂਹ ਅਜ਼ਮਾਓ।';

  @override
  String get dailyStudyPlanSavedButNotifications =>
      'ਅਧਿਐਨ ਯੋਜਨਾ ਸੇਵ ਹੋਈ, ਪਰ ਸੂਚਨਾਵਾਂ ਬੰਦ ਹਨ।';

  @override
  String get dailyUnableToSaveTheStudy => 'ਅਧਿਐਨ ਯੋਜਨਾ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get dailyDailyCompanion => 'ਰੋਜ਼ਾਨਾ ਸਾਥੀ';

  @override
  String get dailyRefresh => 'ਰੀਫ੍ਰੈਸ਼';

  @override
  String get dailyQuickRevision => 'ਛੇਤੀ ਦੁਹਰਾਈ';

  @override
  String get dailyStudyPlan => 'ਅਧਿਐਨ ਯੋਜਨਾ';

  @override
  String get dailyKeepYourDailyTargetAnd =>
      'ਆਪਣਾ ਰੋਜ਼ਾਨਾ ਟੀਚਾ ਅਤੇ ਰਿਮਾਈਂਡਰ ਵਿਹਾਰਕ ਰੱਖੋ।';

  @override
  String get dailyDailyCompanionIsUnavailable => 'ਰੋਜ਼ਾਨਾ ਸਾਥੀ ਉਪਲਬਧ ਨਹੀਂ ਹੈ';

  @override
  String get dailyYourSavedRevisionQueueIs =>
      'ਤੁਹਾਡੀ ਸੇਵ ਦੁਹਰਾਈ ਸੂਚੀ ਅਜੇ ਵੀ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਹੈ। ਦੁਬਾਰਾ ਲੋਡ ਕਰੋ।';

  @override
  String get dailyRetryDailyCompanion => 'ਰੋਜ਼ਾਨਾ ਸਾਥੀ ਦੁਬਾਰਾ ਲੋਡ ਕਰੋ';

  @override
  String get dailyTodaySRevision => 'ਅੱਜ ਦੀ ਦੁਹਰਾਈ';

  @override
  String get dailyExamDayMode => 'ਪ੍ਰੀਖਿਆ-ਦਿਨ ਮੋਡ';

  @override
  String get dailyCountdownLogisticsChecklistAndLocal =>
      'ਉਲਟੀ ਗਿਣਤੀ, ਤਿਆਰੀ ਚੈੱਕਲਿਸਟ ਅਤੇ ਰਿਮਾਈਂਡਰ';

  @override
  String get dailyCompleteTestsToBuildA =>
      'ਗਲਤ, ਛੱਡੇ, ਨਿਸ਼ਾਨਬੱਧ ਅਤੇ ਹੌਲੀ ਸਵਾਲਾਂ ਤੋਂ ਨਿੱਜੀ ਦੁਹਰਾਈ ਸੂਚੀ ਬਣਾਉਣ ਲਈ ਟੈਸਟ ਪੂਰੇ ਕਰੋ।';

  @override
  String get dailyMyStudyPlan => 'ਮੇਰੀ ਅਧਿਐਨ ਯੋਜਨਾ';

  @override
  String get dailySetARealisticDailyReview =>
      'ਵਿਹਾਰਕ ਰੋਜ਼ਾਨਾ ਟੀਚਾ ਅਤੇ ਵਿਕਲਪਿਕ ਰਿਮਾਈਂਡਰ ਸੈੱਟ ਕਰੋ।';

  @override
  String get dailyLocalStudyReminder => 'ਅਧਿਐਨ ਰਿਮਾਈਂਡਰ';

  @override
  String get dailyChangeReminderTime => 'ਰਿਮਾਈਂਡਰ ਦਾ ਸਮਾਂ ਬਦਲੋ';

  @override
  String get dailyDecreaseDailyQuestionGoal => 'ਰੋਜ਼ਾਨਾ ਸਵਾਲ ਟੀਚਾ ਘਟਾਓ';

  @override
  String get dailyIncreaseDailyQuestionGoal => 'ਰੋਜ਼ਾਨਾ ਸਵਾਲ ਟੀਚਾ ਵਧਾਓ';

  @override
  String get dailyDailyQuestionGoal => 'ਰੋਜ਼ਾਨਾ ਸਵਾਲ ਟੀਚਾ';

  @override
  String get revisionUnableToSaveThisReview => 'ਇਹ ਸਮੀਖਿਆ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get revisionRevisionQueueUnavailable => 'ਦੁਹਰਾਈ ਸੂਚੀ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get revisionTryLoadingYourSavedRevision =>
      'ਆਪਣੇ ਸੇਵ ਕੀਤੇ ਦੁਹਰਾਈ ਸਵਾਲ ਦੁਬਾਰਾ ਲੋਡ ਕਰੋ।';

  @override
  String get revisionReviewTheQuestion => 'ਸਵਾਲ ਦੇਖੋ';

  @override
  String get revisionShowAnswer => 'ਜਵਾਬ ਦਿਖਾਓ';

  @override
  String get revisionRecallFirstRevealTheStored =>
      'ਪਹਿਲਾਂ ਯਾਦ ਕਰੋ। ਤਿਆਰ ਹੋਣ \'ਤੇ ਜਵਾਬ ਦੇਖੋ।';

  @override
  String get revisionCompareThisWithTheReasoning =>
      'ਇਸਨੂੰ ਆਪਣੇ ਯਾਦ ਕੀਤੇ ਤਰਕ ਨਾਲ ਮਿਲਾਓ।';

  @override
  String get revisionHowWellDidYouRemember => 'ਤੁਹਾਨੂੰ ਇਹ ਕਿੰਨਾ ਚੰਗਾ ਯਾਦ ਸੀ?';

  @override
  String get revisionChooseGotItIfYou =>
      'ਜੇ ਤੁਸੀਂ ਹੁਣੇ ਜਵਾਬ ਸਮਝਾ ਸਕਦੇ ਹੋ ਤਾਂ “ਸਮਝ ਗਿਆ” ਚੁਣੋ। ਛੇਤੀ ਦੁਬਾਰਾ ਦੇਖਣ ਲਈ “ਦੁਬਾਰਾ ਦੇਖੋ” ਚੁਣੋ।';

  @override
  String get revisionReviewAgain => 'ਦੁਬਾਰਾ ਦੇਖੋ';

  @override
  String get revisionGotIt => 'ਸਮਝ ਗਿਆ';

  @override
  String get notifAllNotificationsMarkedAsRead =>
      'ਸਾਰੀਆਂ ਸੂਚਨਾਵਾਂ ਪੜ੍ਹੀਆਂ ਨਿਸ਼ਾਨਬੱਧ।';

  @override
  String get notifUnableToMarkNotificationsAs =>
      'ਸੂਚਨਾਵਾਂ ਨੂੰ ਪੜ੍ਹੀਆਂ ਨਿਸ਼ਾਨਬੱਧ ਨਹੀਂ ਕੀਤਾ ਜਾ ਸਕਿਆ।';

  @override
  String get notifMarkAllRead => 'ਸਾਰੀਆਂ ਪੜ੍ਹੀਆਂ ਨਿਸ਼ਾਨਬੱਧ ਕਰੋ';

  @override
  String get notifImportantUpdatesInOnePlace => 'ਜ਼ਰੂਰੀ ਅੱਪਡੇਟ, ਇੱਕ ਥਾਂ।';

  @override
  String get notifExamRemindersLearningUpdatesAnd =>
      'ਪ੍ਰੀਖਿਆ ਰਿਮਾਈਂਡਰ, ਪੜ੍ਹਾਈ ਅੱਪਡੇਟ ਅਤੇ ਟੈਸਟ ਘੋਸ਼ਣਾਵਾਂ ਆਸਾਨੀ ਨਾਲ ਮਿਲਦੀਆਂ ਹਨ।';

  @override
  String get notifOpenLink => 'ਲਿੰਕ ਖੋਲ੍ਹੋ';

  @override
  String get notifNoNotificationsYet => 'ਅਜੇ ਕੋਈ ਸੂਚਨਾ ਨਹੀਂ';

  @override
  String get notifImportantExamtreeUpdatesWillAppear =>
      'ਜ਼ਰੂਰੀ ExamTree ਅੱਪਡੇਟ ਇੱਥੇ ਦਿਖਣਗੇ ਜਦੋਂ ਕੁਝ ਧਿਆਨ ਦੇਣ ਯੋਗ ਹੋਵੇਗਾ।';

  @override
  String get notifUnableToLoadNotifications => 'ਸੂਚਨਾਵਾਂ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀਆਂ';

  @override
  String get notifTryAgain => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get profileMyProfile => 'ਮੇਰੀ ਪ੍ਰੋਫਾਈਲ';

  @override
  String get profileSettings => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get profileUnableToLoadYourPerformance =>
      'ਤੁਹਾਡਾ ਪ੍ਰਦਰਸ਼ਨ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get profileAccount => 'ਖਾਤਾ';

  @override
  String get profilePreferencesPrivacyAndThisDevice =>
      'ਪਸੰਦਾਂ, ਪਰਦੇਦਾਰੀ ਅਤੇ ਇਸ ਡਿਵਾਈਸ ਦਾ ਸੈਸ਼ਨ।';

  @override
  String get profileUsedInTestsAnswerReview =>
      'ਟੈਸਟਾਂ, ਜਵਾਬ ਸਮੀਖਿਆ ਅਤੇ ਸੇਵ ਦੁਹਰਾਈ ਸਵਾਲਾਂ ਵਿੱਚ ਵਰਤੀ ਜਾਂਦੀ ਹੈ। ਅਨੁਵਾਦ ਨਾ ਹੋਣ \'ਤੇ ਅੰਗਰੇਜ਼ੀ ਦਿਖਦੀ ਹੈ।';

  @override
  String get profileUnableToSaveTheQuestion =>
      'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸਵਾਲਾਂ ਦੀ ਭਾਸ਼ਾ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get profileYourProfile => 'ਤੁਹਾਡੀ ਪ੍ਰੋਫਾਈਲ';

  @override
  String get profileMyProgress => 'ਮੇਰੀ ਪ੍ਰਗਤੀ';

  @override
  String get profileAccuracyAttemptsAndPerformance =>
      'ਸ਼ੁੱਧਤਾ, ਕੋਸ਼ਿਸ਼ਾਂ ਅਤੇ ਪ੍ਰਦਰਸ਼ਨ';

  @override
  String get profileOfflineLearningResources => 'ਆਫ਼ਲਾਈਨ ਸਮੱਗਰੀ';

  @override
  String get profileSavedRevisionItems => 'ਸੇਵ ਕੀਤੀਆਂ ਦੁਹਰਾਈ ਆਈਟਮਾਂ';

  @override
  String get profileTestHistory => 'ਟੈਸਟ ਇਤਿਹਾਸ';

  @override
  String get profileCompletedAttemptsAndResults => 'ਪੂਰੀਆਂ ਕੋਸ਼ਿਸ਼ਾਂ ਅਤੇ ਨਤੀਜੇ';

  @override
  String get profileCouponsOffers => 'ਕੂਪਨ ਅਤੇ ਆਫ਼ਰ';

  @override
  String get profileApplyDiscountsDuringCheckout => 'ਚੈੱਕਆਊਟ \'ਤੇ ਛੋਟ ਲਗਾਓ';

  @override
  String get profileEditProfile => 'ਪ੍ਰੋਫਾਈਲ ਬਦਲੋ';

  @override
  String get profileUpdateYourLearnerName => 'ਆਪਣਾ ਨਾਮ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get profileHelpSupport => 'ਸਹਾਇਤਾ';

  @override
  String get profileCommonQuestionsAndAccountHelp => 'ਆਮ ਸਵਾਲ ਅਤੇ ਖਾਤਾ ਸਹਾਇਤਾ';

  @override
  String get profilePerformance => 'ਪ੍ਰਦਰਸ਼ਨ';

  @override
  String get profileYourCompletedTestSignalsAt => 'ਤੁਹਾਡੇ ਪੂਰੇ ਟੈਸਟਾਂ ਦੀ ਝਲਕ।';

  @override
  String get profileFullHistory => 'ਪੂਰਾ ਇਤਿਹਾਸ';

  @override
  String get profileRecentTrend => 'ਹਾਲੀਆ ਰੁਝਾਨ';

  @override
  String get profileYourLatestCompletedTests => 'ਤੁਹਾਡੇ ਹਾਲੀਆ ਪੂਰੇ ਟੈਸਟ।';

  @override
  String get profileAvgTime => 'ਔਸਤ ਸਮਾਂ';

  @override
  String get profileWhatToFocusOn => 'ਕਿਸ \'ਤੇ ਧਿਆਨ ਦਿਓ';

  @override
  String get profileSectionDetailWillAppearAfter =>
      'ਸਵਾਲਾਂ ਦੀ ਸਮੀਖਿਆ ਉਪਲਬਧ ਹੋਣ \'ਤੇ ਸੈਕਸ਼ਨ ਵੇਰਵਾ ਦਿਖੇਗਾ।';

  @override
  String get profileStrongest => 'ਸਭ ਤੋਂ ਮਜ਼ਬੂਤ';

  @override
  String get profileNeedsAttention => 'ਧਿਆਨ ਚਾਹੀਦਾ';

  @override
  String get profileReviewLatest => 'ਨਵੀਨਤਮ ਦੇਖੋ';

  @override
  String get profileYourPerformanceStartsWithYour =>
      'ਤੁਹਾਡਾ ਪ੍ਰਦਰਸ਼ਨ ਪਹਿਲੇ ਟੈਸਟ ਨਾਲ ਸ਼ੁਰੂ ਹੁੰਦਾ ਹੈ';

  @override
  String get profileCompleteATestToBuild =>
      'ਸਕੋਰ, ਸ਼ੁੱਧਤਾ, ਸੈਕਸ਼ਨ ਅਤੇ ਰੁਝਾਨ ਦੇਖਣ ਲਈ ਇੱਕ ਟੈਸਟ ਪੂਰਾ ਕਰੋ।';

  @override
  String get profileBrowseTests => 'ਟੈਸਟ ਦੇਖੋ';

  @override
  String get profileMyResults => 'ਮੇਰੇ ਨਤੀਜੇ';

  @override
  String get profileSearchAndReviewCompletedAttempts =>
      'ਪੂਰੀਆਂ ਕੋਸ਼ਿਸ਼ਾਂ ਖੋਜੋ ਅਤੇ ਦੇਖੋ';

  @override
  String get profileSignOut => 'ਸਾਈਨ ਆਊਟ';

  @override
  String get profileEndThisDeviceSession => 'ਇਸ ਡਿਵਾਈਸ ਦਾ ਸੈਸ਼ਨ ਖ਼ਤਮ ਕਰੋ';

  @override
  String get auxYourProgressStartsWithYour =>
      'ਤੁਹਾਡੀ ਪ੍ਰਗਤੀ ਪਹਿਲੇ ਟੈਸਟ ਨਾਲ ਸ਼ੁਰੂ ਹੁੰਦੀ ਹੈ';

  @override
  String get auxCompleteAMockOrPractice =>
      'ਸ਼ੁੱਧਤਾ, ਸਕੋਰ ਅਤੇ ਸੈਕਸ਼ਨ ਜਾਣਕਾਰੀ ਲਈ ਕੋਈ ਮੌਕ ਜਾਂ ਅਭਿਆਸ ਟੈਸਟ ਪੂਰਾ ਕਰੋ।';

  @override
  String get auxOverallAccuracy => 'ਕੁੱਲ ਸ਼ੁੱਧਤਾ';

  @override
  String get auxAverageScore => 'ਔਸਤ ਸਕੋਰ';

  @override
  String get auxAppPreferences => 'ਐਪ ਪਸੰਦਾਂ';

  @override
  String get auxLanguage => 'ਭਾਸ਼ਾ';

  @override
  String get auxLearning => 'ਪੜ੍ਹਾਈ';

  @override
  String get auxProfileUpdated => 'ਪ੍ਰੋਫਾਈਲ ਅੱਪਡੇਟ ਹੋਈ।';

  @override
  String get auxUnableToUpdateYourProfile =>
      'ਹੁਣੇ ਤੁਹਾਡੀ ਪ੍ਰੋਫਾਈਲ ਅੱਪਡੇਟ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get auxVerifiedContact => 'ਤਸਦੀਕਸ਼ੁਦਾ ਸੰਪਰਕ';

  @override
  String get auxEmailAndPhoneChangesRequire =>
      'ਈਮੇਲ ਅਤੇ ਫ਼ੋਨ ਬਦਲਣ ਲਈ ਤਸਦੀਕ ਲਾਜ਼ਮੀ ਹੈ; ਇਹ ਤੁਹਾਡੇ ਸਾਈਨ-ਇਨ ਖਾਤੇ ਤੋਂ ਬਦਲਦੇ ਹਨ।';

  @override
  String get auxApplyCouponsAtCheckout => 'ਚੈੱਕਆਊਟ \'ਤੇ ਕੂਪਨ ਲਗਾਓ';

  @override
  String get auxAvailableCouponCodesCanBe =>
      'ਟੈਸਟ ਸੀਰੀਜ਼ ਪਲਾਨ ਚੁਣਦੇ ਜਾਂ ਰੀਨਿਊ ਕਰਦੇ ਸਮੇਂ ਕੂਪਨ ਕੋਡ ਦਰਜ ਕੀਤੇ ਜਾ ਸਕਦੇ ਹਨ।';

  @override
  String get auxExploreTestSeries => 'ਟੈਸਟ ਸੀਰੀਜ਼ ਦੇਖੋ';

  @override
  String get accountAccountDeletionCouldNotBe =>
      'ਖਾਤਾ ਹਟਾਉਣਾ ਪੂਰਾ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get accountSignInAgainToContinue => 'ਜਾਰੀ ਰੱਖਣ ਲਈ ਦੁਬਾਰਾ ਸਾਈਨ ਇਨ ਕਰੋ';

  @override
  String get accountYouWillReturnHereAfter =>
      'ਦੁਬਾਰਾ ਸਾਈਨ ਇਨ ਕਰਨ ਤੋਂ ਬਾਅਦ ਤੁਸੀਂ ਇੱਥੇ ਹੀ ਵਾਪਸ ਆਓਗੇ।';

  @override
  String get accountCancel => 'ਰੱਦ ਕਰੋ';

  @override
  String get accountSignInAgain => 'ਦੁਬਾਰਾ ਸਾਈਨ ਇਨ ਕਰੋ';

  @override
  String get accountDeleteYourExamtreeAccount =>
      'ਆਪਣਾ ExamTree ਖਾਤਾ ਹਟਾਉਣਾ ਹੈ?';

  @override
  String get accountThisCannotBeUndoneType =>
      'ਇਹ ਵਾਪਸ ਨਹੀਂ ਹੋਵੇਗਾ। ਜਾਰੀ ਰੱਖਣ ਲਈ DELETE MY ACCOUNT ਲਿਖੋ।';

  @override
  String get accountConfirmation => 'ਪੁਸ਼ਟੀ';

  @override
  String get accountKeepMyAccount => 'ਮੇਰਾ ਖਾਤਾ ਰੱਖੋ';

  @override
  String get accountDeleteAccount => 'ਖਾਤਾ ਹਟਾਓ';

  @override
  String get accountThisPageCouldNotBe =>
      'ਇਹ ਪੰਨਾ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕਿਆ। ਬਾਅਦ ਵਿੱਚ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get accountYourLearnerData => 'ਤੁਹਾਡਾ ਡਾਟਾ';

  @override
  String get accountClearInformationAboutWhatExamtree =>
      'ExamTree ਕੀ ਵਰਤਦਾ ਹੈ ਅਤੇ ਪੂਰੀ ਨੀਤੀ ਕਿੱਥੇ ਪੜ੍ਹੋ, ਇਸਦੀ ਸਾਫ਼ ਜਾਣਕਾਰੀ।';

  @override
  String get accountLearningActivity => 'ਪੜ੍ਹਾਈ ਗਤੀਵਿਧੀ';

  @override
  String get accountExamtreeUsesYourAccountInformation =>
      'ExamTree ਤੁਹਾਡੀ ਖਾਤਾ ਜਾਣਕਾਰੀ ਨਾਲ ਤੁਹਾਡੀ ਪਛਾਣ ਕਰਦਾ ਹੈ, ਟੈਸਟ ਕੋਸ਼ਿਸ਼ਾਂ ਸੇਵ ਕਰਦਾ ਹੈ, ਨਤੀਜੇ ਦਿਖਾਉਂਦਾ ਹੈ ਅਤੇ ਵਿਸ਼ਲੇਸ਼ਣ ਦਿੰਦਾ ਹੈ। ਇਸ਼ਤਿਹਾਰਾਂ ਲਈ ਸਾਨੂੰ ਤੁਹਾਡੇ ਜਵਾਬਾਂ ਦੀ ਲੋੜ ਨਹੀਂ।';

  @override
  String get accountPrivacyPolicy => 'ਪਰਦੇਦਾਰੀ ਨੀਤੀ';

  @override
  String get accountReadTheProductionPolicyCovering =>
      'ਡਾਟਾ ਵਰਤੋਂ, ਰੱਖ-ਰਖਾਅ, ਹਟਾਉਣ ਅਤੇ ਪਰਦੇਦਾਰੀ ਸੰਪਰਕ ਦੀ ਪੂਰੀ ਨੀਤੀ ਪੜ੍ਹੋ।';

  @override
  String get accountOpenPrivacyPolicy => 'ਪਰਦੇਦਾਰੀ ਨੀਤੀ ਖੋਲ੍ਹੋ';

  @override
  String get accountAccountDeletionOnTheWeb => 'ਵੈੱਬ \'ਤੇ ਖਾਤਾ ਹਟਾਉਣਾ';

  @override
  String get accountYouCanAlsoStartAn =>
      'ਤੁਸੀਂ ExamTree ਦੇ ਜਨਤਕ ਵੈੱਬ ਪੰਨੇ ਤੋਂ ਵੀ ਖਾਤਾ ਹਟਾਉਣ ਦੀ ਬੇਨਤੀ ਕਰ ਸਕਦੇ ਹੋ।';

  @override
  String get accountOpenDeletionPage => 'ਹਟਾਉਣ ਵਾਲਾ ਪੰਨਾ ਖੋਲ੍ਹੋ';

  @override
  String get accountYourPrivacyYourAccount => 'ਤੁਹਾਡੀ ਪਰਦੇਦਾਰੀ, ਤੁਹਾਡਾ ਖਾਤਾ';

  @override
  String get accountReviewHowLearnerDataIs =>
      'ਦੇਖੋ ਤੁਹਾਡਾ ਡਾਟਾ ਕਿਵੇਂ ਵਰਤਿਆ ਜਾਂਦਾ ਹੈ ਅਤੇ ਖਾਤਾ ਪੱਕੇ ਤੌਰ \'ਤੇ ਹਟਾਉਣ ਦਾ ਪ੍ਰਬੰਧ ਕਰੋ।';

  @override
  String get accountDeletingYourAccountPermanentlyRemoves =>
      'ਖਾਤਾ ਹਟਾਉਣ ਨਾਲ ਤੁਹਾਡੀਆਂ ਕੋਸ਼ਿਸ਼ਾਂ, ਨਤੀਜੇ, ਪ੍ਰੋਫਾਈਲ ਡਾਟਾ ਅਤੇ ਚਾਲੂ ਐਕਸੈਸ ਪੱਕੇ ਤੌਰ \'ਤੇ ਹਟ ਜਾਂਦੇ ਹਨ। ਜਿੱਥੇ ਵਿੱਤੀ ਜਾਂ ਸੁਰੱਖਿਆ ਰਿਕਾਰਡ ਰੱਖਣਾ ਲਾਜ਼ਮੀ ਹੈ, ਉੱਥੇ ਸਿਰਫ਼ ਇੱਕ ਗੁਮਨਾਮ ਰਿਕਾਰਡ ਰਹਿ ਸਕਦਾ ਹੈ।';

  @override
  String get accountYouWillBeAskedTo =>
      'ਕੁਝ ਵੀ ਹਟਾਉਣ ਤੋਂ ਪਹਿਲਾਂ ਤੁਹਾਨੂੰ DELETE MY ACCOUNT ਲਿਖਣ ਲਈ ਕਿਹਾ ਜਾਵੇਗਾ।';

  @override
  String get examDayExamTargetSavedButNotification =>
      'ਪ੍ਰੀਖਿਆ ਟੀਚਾ ਸੇਵ ਹੋਇਆ, ਪਰ ਸੂਚਨਾ ਇਜਾਜ਼ਤ ਬੰਦ ਹੈ।';

  @override
  String get examDayUnableToSaveTheExam => 'ਪ੍ਰੀਖਿਆ ਟੀਚਾ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕਿਆ।';

  @override
  String get examDayUnableToUpdateTheChecklist =>
      'ਚੈੱਕਲਿਸਟ ਅੱਪਡੇਟ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get examDayAddChecklistItem => 'ਚੈੱਕਲਿਸਟ ਆਈਟਮ ਜੋੜੋ';

  @override
  String get examDayEGBusTicketSaved => 'ਜਿਵੇਂ: ਬੱਸ ਟਿਕਟ ਆਫ਼ਲਾਈਨ ਸੇਵ';

  @override
  String get examDayAdd => 'ਜੋੜੋ';

  @override
  String get examDayRemoveExamTarget => 'ਪ੍ਰੀਖਿਆ ਟੀਚਾ ਹਟਾਉਣਾ ਹੈ?';

  @override
  String get examDayThisRemovesTheLocalCountdown =>
      'ਇਸ ਨਾਲ ਇਸ ਡਿਵਾਈਸ ਤੋਂ ਉਲਟੀ ਗਿਣਤੀ, ਚੈੱਕਲਿਸਟ ਅਤੇ ਪ੍ਰੀਖਿਆ-ਦਿਨ ਰਿਮਾਈਂਡਰ ਹਟ ਜਾਣਗੇ। ਟੈਸਟ ਇਤਿਹਾਸ ਨਹੀਂ ਬਦਲੇਗਾ।';

  @override
  String get examDayRemoveTarget => 'ਟੀਚਾ ਹਟਾਓ';

  @override
  String get examDayUnableToRemoveTheExam => 'ਪ੍ਰੀਖਿਆ ਟੀਚਾ ਹਟਾਇਆ ਨਹੀਂ ਜਾ ਸਕਿਆ।';

  @override
  String get examDayEditTarget => 'ਟੀਚਾ ਬਦਲੋ';

  @override
  String get examDayExamDayModeIsUnavailable => 'ਪ੍ਰੀਖਿਆ-ਦਿਨ ਮੋਡ ਉਪਲਬਧ ਨਹੀਂ ਹੈ';

  @override
  String get examDayTryLoadingYourSavedTarget =>
      'ਆਪਣਾ ਸੇਵ ਟੀਚਾ ਦੁਬਾਰਾ ਲੋਡ ਕਰੋ।';

  @override
  String get examDayRetryExamDayMode => 'ਪ੍ਰੀਖਿਆ-ਦਿਨ ਮੋਡ ਦੁਬਾਰਾ ਲੋਡ ਕਰੋ';

  @override
  String get examDaySetOneActiveExamTarget => 'ਇੱਕ ਚਾਲੂ ਪ੍ਰੀਖਿਆ ਟੀਚਾ ਸੈੱਟ ਕਰੋ';

  @override
  String get examDayKeepAPrivateCountdownLogistics =>
      'ਇਸ ਫ਼ੋਨ \'ਤੇ ਨਿੱਜੀ ਉਲਟੀ ਗਿਣਤੀ, ਤਿਆਰੀ ਚੈੱਕਲਿਸਟ ਅਤੇ ਵਿਕਲਪਿਕ ਰਿਮਾਈਂਡਰ ਰੱਖੋ।';

  @override
  String get examDaySetExamTarget => 'ਪ੍ਰੀਖਿਆ ਟੀਚਾ ਸੈੱਟ ਕਰੋ';

  @override
  String get examDayYouProvideTheExamDetails => 'ਪ੍ਰੀਖਿਆ ਵੇਰਵੇ ਤੁਸੀਂ ਦਿੰਦੇ ਹੋ';

  @override
  String get examDayExamtreeDoesNotInventExam =>
      'ExamTree ਪ੍ਰੀਖਿਆ ਦੀ ਤਾਰੀਖ, ਰਿਪੋਰਟਿੰਗ ਸਮਾਂ, ਕੇਂਦਰ ਜਾਂ ਤਿਆਰੀ ਸਕੋਰ ਨਹੀਂ ਬਣਾਉਂਦਾ। ਸੇਵ ਵੇਰਵੇ ਹਮੇਸ਼ਾ ਅਧਿਕਾਰਤ ਸੂਚਨਾ ਜਾਂ ਐਡਮਿਟ ਕਾਰਡ ਨਾਲ ਮਿਲਾਓ।';

  @override
  String get examDayReportingCountdown => 'ਰਿਪੋਰਟਿੰਗ ਉਲਟੀ ਗਿਣਤੀ';

  @override
  String get examDayUsefulNow => 'ਹੁਣੇ ਕੰਮ ਦਾ';

  @override
  String get examDayKeepTheLastMileActions =>
      'ਆਖਰੀ ਤਿਆਰੀ ਕੇਂਦਰਿਤ ਅਤੇ ਜਾਣੀ-ਪਛਾਣੀ ਰੱਖੋ।';

  @override
  String get examDaySavedLogistics => 'ਸੇਵ ਵੇਰਵੇ';

  @override
  String get examDayOnlyTheDetailsYouEntered =>
      'ਸਿਰਫ਼ ਉਹੀ ਵੇਰਵੇ ਜੋ ਤੁਸੀਂ ਇਸ ਟੀਚੇ ਲਈ ਦਰਜ ਕੀਤੇ।';

  @override
  String get examDayEdit => 'ਬਦਲੋ';

  @override
  String get examDayOfficialInstructionsRemainAuthoritative =>
      'ਅਧਿਕਾਰਤ ਹਦਾਇਤਾਂ ਹੀ ਮੰਨਣਯੋਗ ਹਨ';

  @override
  String get examDayThisChecklistIsAPersonal =>
      'ਇਹ ਚੈੱਕਲਿਸਟ ਨਿੱਜੀ ਮਦਦ ਹੈ। ਰਿਪੋਰਟਿੰਗ ਸਮਾਂ, ਦਸਤਾਵੇਜ਼, ਮਨਜ਼ੂਰ ਸਮਾਨ ਅਤੇ ਕੇਂਦਰ ਨਿਯਮਾਂ ਲਈ ਹਮੇਸ਼ਾ ਅਧਿਕਾਰਤ ਸੂਚਨਾ ਜਾਂ ਐਡਮਿਟ ਕਾਰਡ ਦੇਖੋ।';

  @override
  String get examDayExam => 'ਪ੍ਰੀਖਿਆ';

  @override
  String get examDayReporting => 'ਰਿਪੋਰਟਿੰਗ';

  @override
  String get examDayVenueNote => 'ਕੇਂਦਰ ਨੋਟ';

  @override
  String get examDayExamDayChecklist => 'ਪ੍ਰੀਖਿਆ-ਦਿਨ ਚੈੱਕਲਿਸਟ';

  @override
  String get examDayRemoveCustomItem => 'ਆਪਣੀ ਆਈਟਮ ਹਟਾਓ';

  @override
  String get examDayAddMyOwnItem => 'ਆਪਣੀ ਆਈਟਮ ਜੋੜੋ';

  @override
  String get examDayChooseAFutureExamDate =>
      'ਅੱਗੇ ਦੀ ਪ੍ਰੀਖਿਆ ਤਾਰੀਖ ਅਤੇ ਸਮਾਂ ਚੁਣੋ।';

  @override
  String get examDayReportingTimeMustBeBefore =>
      'ਰਿਪੋਰਟਿੰਗ ਸਮਾਂ ਪ੍ਰੀਖਿਆ ਸਮੇਂ ਤੋਂ ਪਹਿਲਾਂ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ।';

  @override
  String get examDaySaveOnlyTheDetailsYou =>
      'ਸਿਰਫ਼ ਉਹੀ ਵੇਰਵੇ ਸੇਵ ਕਰੋ ਜੋ ਤੁਸੀਂ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਚਾਹੁੰਦੇ ਹੋ।';

  @override
  String get examDayExamName => 'ਪ੍ਰੀਖਿਆ ਦਾ ਨਾਮ';

  @override
  String get examDayEGSscCglTier => 'ਜਿਵੇਂ: SSC CGL Tier I';

  @override
  String get examDayExamDate => 'ਪ੍ਰੀਖਿਆ ਤਾਰੀਖ';

  @override
  String get examDayExamTime => 'ਪ੍ਰੀਖਿਆ ਸਮਾਂ';

  @override
  String get examDayReportingTimeOptional => 'ਰਿਪੋਰਟਿੰਗ ਸਮਾਂ (ਵਿਕਲਪਿਕ)';

  @override
  String get examDayClearReportingTime => 'ਰਿਪੋਰਟਿੰਗ ਸਮਾਂ ਹਟਾਓ';

  @override
  String get examDayVenueNoteOptional => 'ਕੇਂਦਰ ਨੋਟ (ਵਿਕਲਪਿਕ)';

  @override
  String get examDaySaveTheVenueOrAddress =>
      'ਕੇਂਦਰ ਜਾਂ ਪਤਾ ਉਵੇਂ ਹੀ ਸੇਵ ਕਰੋ ਜਿਵੇਂ ਯਾਦ ਰੱਖਣਾ ਹੈ';

  @override
  String get examDayExamDayReminders => 'ਪ੍ਰੀਖਿਆ-ਦਿਨ ਰਿਮਾਈਂਡਰ';

  @override
  String get examDayRequestLocalNotificationsAbout24 =>
      'ਸੇਵ ਰਿਪੋਰਟਿੰਗ ਜਾਂ ਪ੍ਰੀਖਿਆ ਸਮੇਂ ਤੋਂ ਲਗਭਗ 24 ਘੰਟੇ ਅਤੇ 2 ਘੰਟੇ ਪਹਿਲਾਂ ਸੂਚਨਾਵਾਂ ਪਾਓ।';

  @override
  String get examDaySaveExamTarget => 'ਪ੍ਰੀਖਿਆ ਟੀਚਾ ਸੇਵ ਕਰੋ';

  @override
  String get accountReauthBody =>
      'ਸੁਰੱਖਿਆ ਲਈ ਖਾਤਾ ਹਟਾਉਣ ਤੋਂ ਪਹਿਲਾਂ ਹਾਲ ਹੀ ਵਿੱਚ ਸਾਈਨ ਇਨ ਲਾਜ਼ਮੀ ਹੈ। ਦੁਬਾਰਾ ਸਾਈਨ ਇਨ ਕਰਨ ਤੋਂ ਬਾਅਦ ਤੁਸੀਂ ਇੱਥੇ ਹੀ ਵਾਪਸ ਆਓਗੇ।';

  @override
  String get mySeriesMyTestSeries => 'ਮੇਰੀ ਟੈਸਟ ਸੀਰੀਜ਼';

  @override
  String get mySeriesHelp => 'ਸਹਾਇਤਾ';

  @override
  String get mySeriesYouHavenTPurchasedAny =>
      'ਤੁਸੀਂ ਅਜੇ ਤੱਕ ਕੋਈ ਟੈਸਟ ਸੀਰੀਜ਼ ਨਹੀਂ ਖਰੀਦੀ';

  @override
  String get mySeriesGetFullLengthMockTests =>
      'ਤਿਆਰੀ ਮਜ਼ਬੂਤ ਕਰਨ ਲਈ ਫੁੱਲ ਮੌਕ, ਸੈਕਸ਼ਨਲ ਟੈਸਟ, ਪਿਛਲੇ ਸਾਲ ਦੇ ਪੇਪਰ ਅਤੇ ਵਿਸਤ੍ਰਿਤ ਵਿਸ਼ਲੇਸ਼ਣ ਪਾਓ।';

  @override
  String get mySeriesYourAccessHasExpired => 'ਤੁਹਾਡਾ ਐਕਸੈਸ ਖ਼ਤਮ ਹੋ ਗਿਆ ਹੈ';

  @override
  String get mySeriesRenewToContinueTestsYour =>
      'ਟੈਸਟ ਜਾਰੀ ਰੱਖਣ ਲਈ ਰੀਨਿਊ ਕਰੋ। ਤੁਹਾਡੀ ਪ੍ਰਗਤੀ ਅਤੇ ਵਿਸ਼ਲੇਸ਼ਣ ਸੁਰੱਖਿਅਤ ਹਨ।';

  @override
  String get mySeriesTestsAttempted => 'ਦਿੱਤੇ ਟੈਸਟ';

  @override
  String get mySeriesTopicTests => 'ਟੌਪਿਕ ਟੈਸਟ';

  @override
  String get mySeriesMySeries => 'ਮੇਰੀ ਸੀਰੀਜ਼';

  @override
  String get mySeriesDownloads => 'ਡਾਊਨਲੋਡ';

  @override
  String get mySeriesHistory => 'ਇਤਿਹਾਸ';

  @override
  String get mySeriesUnableToLoadYourTest =>
      'ਤੁਹਾਡੀ ਟੈਸਟ ਸੀਰੀਜ਼ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get orderOrderDetails => 'ਆਰਡਰ ਵੇਰਵੇ';

  @override
  String get orderPaymentSuccessful => 'ਭੁਗਤਾਨ ਸਫਲ';

  @override
  String get orderYourTestSeriesIsNow => 'ਤੁਹਾਡੀ ਟੈਸਟ ਸੀਰੀਜ਼ ਹੁਣ ਚਾਲੂ ਹੈ!';

  @override
  String get orderTransactionDetails => 'ਲੈਣ-ਦੇਣ ਵੇਰਵੇ';

  @override
  String get orderOrderId => 'ਆਰਡਰ ID';

  @override
  String get orderTransactionId => 'ਲੈਣ-ਦੇਣ ID';

  @override
  String get orderStatus => 'ਸਥਿਤੀ';

  @override
  String get orderIncludedInYourAccess => 'ਤੁਹਾਡੇ ਐਕਸੈਸ ਵਿੱਚ ਸ਼ਾਮਲ';

  @override
  String get renewContinueYourPractice => 'ਆਪਣਾ ਅਭਿਆਸ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get renewGetLatestUpdates => 'ਨਵੀਨਤਮ ਅੱਪਡੇਟ ਪਾਓ';

  @override
  String get renewKeepYourProgress => 'ਆਪਣੀ ਪ੍ਰਗਤੀ ਬਣਾਈ ਰੱਖੋ';

  @override
  String get renewDetailedSolutions => 'ਵਿਸਤ੍ਰਿਤ ਹੱਲ';

  @override
  String get storeBatchesAreNotPublishedYet => 'ਬੈਚ ਅਜੇ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹਨ';

  @override
  String get storeExamtreeWillShowBatchesHere =>
      'ਅਸਲ ਬੈਚ, ਸਮਾਂ-ਸਾਰਣੀ ਅਤੇ ਐਕਸੈਸ ਨਿਯਮ ਉਪਲਬਧ ਹੋਣ \'ਤੇ ਹੀ ExamTree ਇੱਥੇ ਬੈਚ ਦਿਖਾਵੇਗਾ।';

  @override
  String get storePreparationProducts => 'ਤਿਆਰੀ ਉਤਪਾਦ';

  @override
  String get storePublishedTestSeriesAndFuture =>
      'ਪ੍ਰਕਾਸ਼ਿਤ ਟੈਸਟ ਸੀਰੀਜ਼ ਅਤੇ ਅੱਗੇ ਦੇ ਬੈਚ, ਵੱਖ-ਵੱਖ।';

  @override
  String get storeTestSeries => 'ਟੈਸਟ ਸੀਰੀਜ਼';

  @override
  String get storeBatches => 'ਬੈਚ';

  @override
  String get storeStoreCatalogueUnavailable => 'ਸਟੋਰ ਸੂਚੀ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get storeExamtreeCouldNotLoadPublished =>
      'ExamTree ਹੁਣੇ ਪ੍ਰਕਾਸ਼ਿਤ ਉਤਪਾਦ ਲੋਡ ਨਹੀਂ ਕਰ ਸਕਿਆ।';

  @override
  String get storeNoTestProductsOnSale => 'ਵਿਕਰੀ ਲਈ ਕੋਈ ਟੈਸਟ ਉਤਪਾਦ ਨਹੀਂ';

  @override
  String get storeThereAreNoActiveProducts =>
      'ਪ੍ਰਕਾਸ਼ਿਤ ਸੂਚੀ ਵਿੱਚ ਅਜੇ ਕੋਈ ਚਾਲੂ ਉਤਪਾਦ ਨਹੀਂ ਹੈ। ਮੁਫ਼ਤ ਅਤੇ ਪਹਿਲਾਂ ਤੋਂ ਉਪਲਬਧ ਟੈਸਟ ਟੈਸਟ ਸੈਕਸ਼ਨ ਵਿੱਚ ਮਿਲਣਗੇ।';

  @override
  String get storeViewTests => 'ਟੈਸਟ ਦੇਖੋ';

  @override
  String get storePricesValidityAndAvailabilityCome =>
      'ਕੀਮਤ, ਮਿਆਦ ਅਤੇ ਉਪਲਬਧਤਾ ਪ੍ਰਕਾਸ਼ਿਤ ExamTree ਸੂਚੀ ਤੋਂ ਆਉਂਦੀ ਹੈ। ਮੋਬਾਈਲ ਚੈੱਕਆਊਟ ਅਜੇ ਜੁੜਿਆ ਨਹੀਂ, ਇਸ ਲਈ ਇਹ ਸਕ੍ਰੀਨ ਖਰੀਦ ਨਹੀਂ ਕਰਦੀ।';

  @override
  String get learnSubReadyLessons => 'ਤਿਆਰ ਪਾਠ';

  @override
  String get learnSubChapters => 'ਅਧਿਆਇ';

  @override
  String get learnSubReading => 'ਪੜ੍ਹਾਈ';

  @override
  String get learnSubModuleUnavailable => 'ਮੋਡੀਊਲ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get learnSubChooseATopicArea => 'ਵਿਸ਼ਾ ਖੇਤਰ ਚੁਣੋ';

  @override
  String get learnSubOpenAnAreaToContinue =>
      'ਸਿੱਖਣਾ ਅਤੇ ਅਭਿਆਸ ਜਾਰੀ ਰੱਖਣ ਲਈ ਕੋਈ ਖੇਤਰ ਖੋਲ੍ਹੋ।';

  @override
  String get learnSubUntimed => 'ਬਿਨਾਂ ਸਮਾਂ ਹੱਦ';

  @override
  String get learnSubComingSoon => 'ਜਲਦ ਆ ਰਿਹਾ ਹੈ';

  @override
  String get learnSubSubModuleUnavailable => 'ਉਪ-ਮੋਡੀਊਲ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get learnSubVocabulary => 'ਸ਼ਬਦਾਵਲੀ';

  @override
  String get learnSubBuildStrongerWordPowerWith =>
      'ਕੇਂਦਰਿਤ ਅਭਿਆਸ ਨਾਲ ਸ਼ਬਦ-ਸ਼ਕਤੀ ਮਜ਼ਬੂਤ ਕਰੋ।';

  @override
  String get learnSubBuildVocabularyWithShortUntimed =>
      'ਛੋਟੇ, ਬਿਨਾਂ ਸਮਾਂ ਹੱਦ ਵਾਲੇ ਸੈਸ਼ਨਾਂ ਨਾਲ ਸ਼ਬਦਾਵਲੀ ਵਧਾਓ। ਹਰ ਜਵਾਬ ਤੁਰੰਤ ਜਾਂਚਿਆ ਜਾਂਦਾ ਹੈ ਅਤੇ ਵਿਆਖਿਆ ਮਿਲਦੀ ਹੈ।';

  @override
  String get learnSubPracticeMappingForThisSub =>
      'ਇਸ ਉਪ-ਮੋਡੀਊਲ ਦਾ ਅਭਿਆਸ Question Studio ਨਾਲ ਜੋੜਿਆ ਜਾ ਰਿਹਾ ਹੈ।';

  @override
  String get learnSubPolity => 'ਰਾਜ ਪ੍ਰਬੰਧ';

  @override
  String get learnSubIndianConstitutionInstitutionsAndGovernance =>
      'ਭਾਰਤੀ ਸੰਵਿਧਾਨ, ਸੰਸਥਾਵਾਂ ਅਤੇ ਸ਼ਾਸਨ।';

  @override
  String get learnSubChooseAChapterToRead =>
      'ਨੋਟਸ ਪੜ੍ਹਨ ਜਾਂ ਛੋਟਾ ਅਭਿਆਸ ਸੈਸ਼ਨ ਸ਼ੁਰੂ ਕਰਨ ਲਈ ਅਧਿਆਇ ਚੁਣੋ। ਹਰ ਸਵਾਲ ਤੋਂ ਬਾਅਦ ਜਵਾਬ ਅਤੇ ਵਿਆਖਿਆ ਤੁਰੰਤ ਦਿਖਦੀ ਹੈ।';

  @override
  String get learnSub1520QuestionsUntimed => '15–20 ਸਵਾਲ · ਬਿਨਾਂ ਸਮਾਂ ਹੱਦ';

  @override
  String get learnSubReviewLesson => 'ਪਾਠ ਦੇਖੋ';

  @override
  String get learnSubPracticeTopicUnavailable => 'ਅਭਿਆਸ ਵਿਸ਼ਾ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get learnSubPracticeQuestionsAreNotAvailable =>
      'ਇਸ ਵਿਸ਼ੇ ਦੇ ਅਭਿਆਸ ਸਵਾਲ ਅਜੇ ਉਪਲਬਧ ਨਹੀਂ ਹਨ।';

  @override
  String get learnSubUnableToLoadPracticeQuestions =>
      'ਹੁਣੇ ਅਭਿਆਸ ਸਵਾਲ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੇ। ਤੁਹਾਡੀ ਪ੍ਰਗਤੀ ਸੁਰੱਖਿਅਤ ਹੈ।';

  @override
  String get learnSubSubmitPractice => 'ਅਭਿਆਸ ਸਬਮਿਟ ਕਰਨਾ ਹੈ?';

  @override
  String get learnSubKeepPracticing => 'ਅਭਿਆਸ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get learnSubSubmit => 'ਸਬਮਿਟ ਕਰੋ';

  @override
  String get learnSubBack => 'ਵਾਪਸ';

  @override
  String get learnSubPracticeResult => 'ਅਭਿਆਸ ਨਤੀਜਾ';

  @override
  String get learnSubAllTopics => 'ਸਾਰੇ ਵਿਸ਼ੇ';

  @override
  String get learnSubSuggestedNextTopic => 'ਸੁਝਾਇਆ ਅਗਲਾ ਵਿਸ਼ਾ';

  @override
  String get learnSub20QuestionsUntimedInstantExplanations =>
      '20 ਸਵਾਲ · ਬਿਨਾਂ ਸਮਾਂ ਹੱਦ · ਤੁਰੰਤ ਵਿਆਖਿਆ';
}
