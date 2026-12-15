// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get favourites => 'Favourites';

  @override
  String get sortError => 'Could not save the sort order.';

  @override
  String get wishlist => 'Wishlist';

  @override
  String get addAlbum => 'Add album';

  @override
  String get loadError =>
      'Could not load the collection. Your saved data is unchanged.';

  @override
  String get emptyCollection => 'Your collection is empty.';

  @override
  String get searchCollection => 'Search collection';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get sortAndFilter => 'Sort and filter';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noAlbums => 'No albums found.';

  @override
  String get discoverHint => 'Search for an album or artist.';

  @override
  String get enterSearch => 'Enter an album title or artist.';

  @override
  String get noReleases => 'No vinyl releases found.';

  @override
  String get serverBusy => 'MusicBrainz is busy. Please try again in a moment.';

  @override
  String get searchFailed => 'Search failed. Check your connection.';

  @override
  String get chooseEdition => 'Choose an edition';

  @override
  String get saved => 'Saved';

  @override
  String get discover => 'Discover';

  @override
  String get addManually => 'Add manually';

  @override
  String get searchHint => 'Album or artist';

  @override
  String get search => 'Search';

  @override
  String editions(int count) {
    return 'Editions: $count';
  }

  @override
  String get details => 'Album details';

  @override
  String get releaseError => 'Could not load this release.';

  @override
  String get retry => 'Try again';

  @override
  String get saveError => 'Could not save changes.';

  @override
  String get removeTitle => 'Remove album?';

  @override
  String removeQuestion(String title) {
    return '“$title” will be removed along with its notes and rating.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get back => 'Back';

  @override
  String get editAlbum => 'Edit album';

  @override
  String get unfavourite => 'Remove from favourites';

  @override
  String get favourite => 'Add to favourites';

  @override
  String get missingAlbum => 'Album not found.';

  @override
  String get addOwned => 'Add to collection';

  @override
  String get addWanted => 'Add to wishlist';

  @override
  String get moveOwned => 'Move to collection';

  @override
  String get notes => 'Notes';

  @override
  String get tracks => 'Tracks';

  @override
  String get removeWanted => 'Remove from wishlist';

  @override
  String get removeOwned => 'Remove from collection';

  @override
  String get noTracks => 'Tracklist unavailable.';

  @override
  String side(String label) {
    return 'Side $label';
  }

  @override
  String get imageError => 'Could not load the image.';

  @override
  String get pickCover => 'Choose cover from gallery';

  @override
  String get cancelPick => 'Cancel selection';

  @override
  String get removeCover => 'Remove custom cover';

  @override
  String get albumError => 'Could not save album.';

  @override
  String get newAlbum => 'New album';

  @override
  String get titleField => 'Album title *';

  @override
  String get titleRequired => 'Enter an album title.';

  @override
  String get artistField => 'Artist *';

  @override
  String get artistRequired => 'Enter an artist.';

  @override
  String get year => 'Release year';

  @override
  String get yearInvalid => 'Enter a four-digit year.';

  @override
  String get recordCount => 'Number of records';

  @override
  String get countInvalid => 'Enter a positive whole number.';

  @override
  String get genre => 'Genre';

  @override
  String get destination => 'Save to';

  @override
  String get collection => 'Collection';

  @override
  String get save => 'Save';

  @override
  String starRating(int stars) {
    return '$stars out of 5';
  }

  @override
  String get clearRating => 'Clear rating';

  @override
  String get emptyWishlist => 'Your wishlist is empty.';

  @override
  String get wishlistHint => 'Tap + to find an album you want to buy.';

  @override
  String get artist => 'Artist';

  @override
  String get title => 'Title';

  @override
  String get added => 'Date added';

  @override
  String get rating => 'Rating';

  @override
  String get sortBy => 'Sort by';

  @override
  String get filters => 'Filters';

  @override
  String get onlyFavourites => 'Favourites only';

  @override
  String get allArtists => 'All artists';

  @override
  String get allGenres => 'All genres';

  @override
  String get apply => 'Apply';

  @override
  String get randomAlbum => 'Random album';

  @override
  String get albums => 'Albums';

  @override
  String get records => 'Records';

  @override
  String get artists => 'Artists';

  @override
  String get noteHint => 'Write a note…';

  @override
  String get noteError => 'Could not save notes.';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get clearLists => 'Clear collection and wishlist';

  @override
  String get restoreDemo => 'Restore demo collection';

  @override
  String get clearWarning =>
      'All albums, notes, personal lyrics and ratings in both lists will be deleted. This cannot be undone.';

  @override
  String get restoreWarning =>
      'Demo albums will replace both lists. Your notes, personal lyrics and ratings will be lost. This cannot be undone.';

  @override
  String get clear => 'Clear';

  @override
  String get restore => 'Restore';

  @override
  String get exportBackup => 'Save JSON backup';

  @override
  String get importBackup => 'Restore from JSON backup';

  @override
  String get backupInfo =>
      'The backup includes both lists, notes, personal lyrics and saved covers. Keep it private.';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupError =>
      'Could not create the backup. Check your covers and free space.';

  @override
  String get invalidBackup => 'Could not read the backup. Check the JSON file.';

  @override
  String replaceLists(int owned, int wanted) {
    return 'Collection: $owned • Wishlist: $wanted\n\nThis backup will replace both lists, including notes, personal lyrics and ratings. This cannot be undone.';
  }

  @override
  String get booklet => 'Lyrics';

  @override
  String get trackIndex => 'Track index';

  @override
  String get myLyrics => 'Personal lyrics';

  @override
  String get editLyrics => 'Edit personal lyrics';

  @override
  String get addLyrics => 'Add personal lyrics';

  @override
  String get deleteLyrics => 'Delete personal lyrics?';

  @override
  String get lyricsCount => 'Personal lyrics to delete';

  @override
  String get another => 'Find another version';

  @override
  String get chooseLyrics => 'Choose a version';

  @override
  String get sourceLink => 'Open source';

  @override
  String get instrumental => 'Instrumental';

  @override
  String get missingLyrics => 'No lyrics found.';

  @override
  String get lyricsError => 'Couldn’t load lyrics from LRCLIB.';

  @override
  String get fontSize => 'Text size';

  @override
  String get alignLyrics => 'Text alignment';

  @override
  String get stayAwake => 'Keep screen awake';

  @override
  String get flipSide => 'Flip the record';

  @override
  String get changeDisc => 'Change the record';

  @override
  String get prevSong => 'Previous';

  @override
  String get nextSong => 'Next';

  @override
  String get smallText => 'Small';

  @override
  String get mediumText => 'Medium';

  @override
  String get largeText => 'Large';

  @override
  String get leftText => 'Left';

  @override
  String get centerText => 'Centre';
}
