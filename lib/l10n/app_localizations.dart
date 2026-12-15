import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sk'),
  ];

  /// No description provided for @favourites.
  ///
  /// In sk, this message translates to:
  /// **'Obľúbené'**
  String get favourites;

  /// No description provided for @sortError.
  ///
  /// In sk, this message translates to:
  /// **'Poradie sa nepodarilo uložiť.'**
  String get sortError;

  /// No description provided for @wishlist.
  ///
  /// In sk, this message translates to:
  /// **'Zoznam želaní'**
  String get wishlist;

  /// No description provided for @addAlbum.
  ///
  /// In sk, this message translates to:
  /// **'Pridať album'**
  String get addAlbum;

  /// No description provided for @loadError.
  ///
  /// In sk, this message translates to:
  /// **'Zbierku sa nepodarilo načítať. Uložené údaje zostali nezmenené.'**
  String get loadError;

  /// No description provided for @emptyCollection.
  ///
  /// In sk, this message translates to:
  /// **'Zbierka je zatiaľ prázdna.'**
  String get emptyCollection;

  /// No description provided for @searchCollection.
  ///
  /// In sk, this message translates to:
  /// **'Hľadať v zbierke'**
  String get searchCollection;

  /// No description provided for @clearSearch.
  ///
  /// In sk, this message translates to:
  /// **'Vymazať vyhľadávanie'**
  String get clearSearch;

  /// No description provided for @sortAndFilter.
  ///
  /// In sk, this message translates to:
  /// **'Zoradiť a filtrovať'**
  String get sortAndFilter;

  /// No description provided for @clearFilters.
  ///
  /// In sk, this message translates to:
  /// **'Vymazať filtre'**
  String get clearFilters;

  /// No description provided for @noAlbums.
  ///
  /// In sk, this message translates to:
  /// **'Nenašli sa žiadne albumy.'**
  String get noAlbums;

  /// No description provided for @discoverHint.
  ///
  /// In sk, this message translates to:
  /// **'Vyhľadajte album alebo interpreta.'**
  String get discoverHint;

  /// No description provided for @enterSearch.
  ///
  /// In sk, this message translates to:
  /// **'Zadajte názov albumu alebo interpreta.'**
  String get enterSearch;

  /// No description provided for @noReleases.
  ///
  /// In sk, this message translates to:
  /// **'Nenašli sa žiadne vinylové vydania.'**
  String get noReleases;

  /// No description provided for @serverBusy.
  ///
  /// In sk, this message translates to:
  /// **'MusicBrainz je práve preťažený. Skúste to o chvíľu znova.'**
  String get serverBusy;

  /// No description provided for @searchFailed.
  ///
  /// In sk, this message translates to:
  /// **'Vyhľadávanie zlyhalo. Skontrolujte pripojenie.'**
  String get searchFailed;

  /// No description provided for @chooseEdition.
  ///
  /// In sk, this message translates to:
  /// **'Vyberte vydanie'**
  String get chooseEdition;

  /// No description provided for @saved.
  ///
  /// In sk, this message translates to:
  /// **'Uložené'**
  String get saved;

  /// No description provided for @discover.
  ///
  /// In sk, this message translates to:
  /// **'Objavovať'**
  String get discover;

  /// No description provided for @addManually.
  ///
  /// In sk, this message translates to:
  /// **'Pridať ručne'**
  String get addManually;

  /// No description provided for @searchHint.
  ///
  /// In sk, this message translates to:
  /// **'Album alebo interpret'**
  String get searchHint;

  /// No description provided for @search.
  ///
  /// In sk, this message translates to:
  /// **'Hľadať'**
  String get search;

  /// No description provided for @editions.
  ///
  /// In sk, this message translates to:
  /// **'Vydania: {count}'**
  String editions(int count);

  /// No description provided for @details.
  ///
  /// In sk, this message translates to:
  /// **'Detail albumu'**
  String get details;

  /// No description provided for @releaseError.
  ///
  /// In sk, this message translates to:
  /// **'Vydanie sa nepodarilo načítať.'**
  String get releaseError;

  /// No description provided for @retry.
  ///
  /// In sk, this message translates to:
  /// **'Skúsiť znova'**
  String get retry;

  /// No description provided for @saveError.
  ///
  /// In sk, this message translates to:
  /// **'Zmenu sa nepodarilo uložiť.'**
  String get saveError;

  /// No description provided for @removeTitle.
  ///
  /// In sk, this message translates to:
  /// **'Odobrať album?'**
  String get removeTitle;

  /// No description provided for @removeQuestion.
  ///
  /// In sk, this message translates to:
  /// **'Album „{title}“ sa odstráni spolu s poznámkami a hodnotením.'**
  String removeQuestion(String title);

  /// No description provided for @cancel.
  ///
  /// In sk, this message translates to:
  /// **'Zrušiť'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In sk, this message translates to:
  /// **'Odobrať'**
  String get remove;

  /// No description provided for @back.
  ///
  /// In sk, this message translates to:
  /// **'Späť'**
  String get back;

  /// No description provided for @editAlbum.
  ///
  /// In sk, this message translates to:
  /// **'Upraviť album'**
  String get editAlbum;

  /// No description provided for @unfavourite.
  ///
  /// In sk, this message translates to:
  /// **'Odobrať z obľúbených'**
  String get unfavourite;

  /// No description provided for @favourite.
  ///
  /// In sk, this message translates to:
  /// **'Pridať medzi obľúbené'**
  String get favourite;

  /// No description provided for @missingAlbum.
  ///
  /// In sk, this message translates to:
  /// **'Album sa nenašiel.'**
  String get missingAlbum;

  /// No description provided for @addOwned.
  ///
  /// In sk, this message translates to:
  /// **'Pridať do zbierky'**
  String get addOwned;

  /// No description provided for @addWanted.
  ///
  /// In sk, this message translates to:
  /// **'Pridať do zoznamu želaní'**
  String get addWanted;

  /// No description provided for @moveOwned.
  ///
  /// In sk, this message translates to:
  /// **'Presunúť do zbierky'**
  String get moveOwned;

  /// No description provided for @notes.
  ///
  /// In sk, this message translates to:
  /// **'Poznámky'**
  String get notes;

  /// No description provided for @tracks.
  ///
  /// In sk, this message translates to:
  /// **'Skladby'**
  String get tracks;

  /// No description provided for @removeWanted.
  ///
  /// In sk, this message translates to:
  /// **'Odobrať zo zoznamu želaní'**
  String get removeWanted;

  /// No description provided for @removeOwned.
  ///
  /// In sk, this message translates to:
  /// **'Odobrať zo zbierky'**
  String get removeOwned;

  /// No description provided for @noTracks.
  ///
  /// In sk, this message translates to:
  /// **'Zoznam skladieb nie je dostupný.'**
  String get noTracks;

  /// No description provided for @side.
  ///
  /// In sk, this message translates to:
  /// **'Strana {label}'**
  String side(String label);

  /// No description provided for @imageError.
  ///
  /// In sk, this message translates to:
  /// **'Obrázok sa nepodarilo načítať.'**
  String get imageError;

  /// No description provided for @pickCover.
  ///
  /// In sk, this message translates to:
  /// **'Vybrať obal z galérie'**
  String get pickCover;

  /// No description provided for @cancelPick.
  ///
  /// In sk, this message translates to:
  /// **'Zrušiť výber'**
  String get cancelPick;

  /// No description provided for @removeCover.
  ///
  /// In sk, this message translates to:
  /// **'Odstrániť vlastný obal'**
  String get removeCover;

  /// No description provided for @albumError.
  ///
  /// In sk, this message translates to:
  /// **'Album sa nepodarilo uložiť.'**
  String get albumError;

  /// No description provided for @newAlbum.
  ///
  /// In sk, this message translates to:
  /// **'Nový album'**
  String get newAlbum;

  /// No description provided for @titleField.
  ///
  /// In sk, this message translates to:
  /// **'Názov albumu *'**
  String get titleField;

  /// No description provided for @titleRequired.
  ///
  /// In sk, this message translates to:
  /// **'Zadajte názov albumu.'**
  String get titleRequired;

  /// No description provided for @artistField.
  ///
  /// In sk, this message translates to:
  /// **'Interpret *'**
  String get artistField;

  /// No description provided for @artistRequired.
  ///
  /// In sk, this message translates to:
  /// **'Zadajte interpreta.'**
  String get artistRequired;

  /// No description provided for @year.
  ///
  /// In sk, this message translates to:
  /// **'Rok vydania'**
  String get year;

  /// No description provided for @yearInvalid.
  ///
  /// In sk, this message translates to:
  /// **'Zadajte štvorciferný rok.'**
  String get yearInvalid;

  /// No description provided for @recordCount.
  ///
  /// In sk, this message translates to:
  /// **'Počet platní'**
  String get recordCount;

  /// No description provided for @countInvalid.
  ///
  /// In sk, this message translates to:
  /// **'Zadajte kladné celé číslo.'**
  String get countInvalid;

  /// No description provided for @genre.
  ///
  /// In sk, this message translates to:
  /// **'Žáner'**
  String get genre;

  /// No description provided for @destination.
  ///
  /// In sk, this message translates to:
  /// **'Uložiť do'**
  String get destination;

  /// No description provided for @collection.
  ///
  /// In sk, this message translates to:
  /// **'Zbierka'**
  String get collection;

  /// No description provided for @save.
  ///
  /// In sk, this message translates to:
  /// **'Uložiť'**
  String get save;

  /// No description provided for @starRating.
  ///
  /// In sk, this message translates to:
  /// **'{stars} z 5'**
  String starRating(int stars);

  /// No description provided for @clearRating.
  ///
  /// In sk, this message translates to:
  /// **'Zrušiť hodnotenie'**
  String get clearRating;

  /// No description provided for @emptyWishlist.
  ///
  /// In sk, this message translates to:
  /// **'Zoznam želaní je prázdny.'**
  String get emptyWishlist;

  /// No description provided for @wishlistHint.
  ///
  /// In sk, this message translates to:
  /// **'Cez tlačidlo + vyhľadajte album, ktorý si chcete kúpiť.'**
  String get wishlistHint;

  /// No description provided for @artist.
  ///
  /// In sk, this message translates to:
  /// **'Interpret'**
  String get artist;

  /// No description provided for @title.
  ///
  /// In sk, this message translates to:
  /// **'Názov'**
  String get title;

  /// No description provided for @added.
  ///
  /// In sk, this message translates to:
  /// **'Dátum pridania'**
  String get added;

  /// No description provided for @rating.
  ///
  /// In sk, this message translates to:
  /// **'Hodnotenie'**
  String get rating;

  /// No description provided for @sortBy.
  ///
  /// In sk, this message translates to:
  /// **'Zoradiť podľa'**
  String get sortBy;

  /// No description provided for @filters.
  ///
  /// In sk, this message translates to:
  /// **'Filtre'**
  String get filters;

  /// No description provided for @onlyFavourites.
  ///
  /// In sk, this message translates to:
  /// **'Iba obľúbené'**
  String get onlyFavourites;

  /// No description provided for @allArtists.
  ///
  /// In sk, this message translates to:
  /// **'Všetci interpreti'**
  String get allArtists;

  /// No description provided for @allGenres.
  ///
  /// In sk, this message translates to:
  /// **'Všetky žánre'**
  String get allGenres;

  /// No description provided for @apply.
  ///
  /// In sk, this message translates to:
  /// **'Použiť'**
  String get apply;

  /// No description provided for @randomAlbum.
  ///
  /// In sk, this message translates to:
  /// **'Náhodný album'**
  String get randomAlbum;

  /// No description provided for @albums.
  ///
  /// In sk, this message translates to:
  /// **'Albumy'**
  String get albums;

  /// No description provided for @records.
  ///
  /// In sk, this message translates to:
  /// **'Platne'**
  String get records;

  /// No description provided for @artists.
  ///
  /// In sk, this message translates to:
  /// **'Interpreti'**
  String get artists;

  /// No description provided for @noteHint.
  ///
  /// In sk, this message translates to:
  /// **'Napíšte poznámku…'**
  String get noteHint;

  /// No description provided for @noteError.
  ///
  /// In sk, this message translates to:
  /// **'Poznámky sa nepodarilo uložiť.'**
  String get noteError;

  /// No description provided for @settings.
  ///
  /// In sk, this message translates to:
  /// **'Nastavenia'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In sk, this message translates to:
  /// **'Jazyk'**
  String get language;

  /// No description provided for @clearLists.
  ///
  /// In sk, this message translates to:
  /// **'Vymazať zbierku a zoznam želaní'**
  String get clearLists;

  /// No description provided for @restoreDemo.
  ///
  /// In sk, this message translates to:
  /// **'Obnoviť ukážkovú zbierku'**
  String get restoreDemo;

  /// No description provided for @clearWarning.
  ///
  /// In sk, this message translates to:
  /// **'Odstránia sa všetky albumy z oboch zoznamov vrátane poznámok, vlastných textov a hodnotení. Tento krok sa nedá vrátiť.'**
  String get clearWarning;

  /// No description provided for @restoreWarning.
  ///
  /// In sk, this message translates to:
  /// **'Ukážkové albumy nahradia zbierku aj zoznam želaní. Prídete o vlastné poznámky, vlastné texty a hodnotenia. Tento krok sa nedá vrátiť.'**
  String get restoreWarning;

  /// No description provided for @clear.
  ///
  /// In sk, this message translates to:
  /// **'Vymazať'**
  String get clear;

  /// No description provided for @restore.
  ///
  /// In sk, this message translates to:
  /// **'Obnoviť'**
  String get restore;

  /// No description provided for @exportBackup.
  ///
  /// In sk, this message translates to:
  /// **'Uložiť zálohu JSON'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In sk, this message translates to:
  /// **'Obnoviť zo zálohy JSON'**
  String get importBackup;

  /// No description provided for @backupInfo.
  ///
  /// In sk, this message translates to:
  /// **'Záloha obsahuje oba zoznamy, poznámky, vlastné texty aj uložené obaly. Uchovajte ju v súkromí.'**
  String get backupInfo;

  /// No description provided for @backupSaved.
  ///
  /// In sk, this message translates to:
  /// **'Záloha bola uložená.'**
  String get backupSaved;

  /// No description provided for @backupError.
  ///
  /// In sk, this message translates to:
  /// **'Zálohu sa nepodarilo vytvoriť. Skontrolujte obaly a voľné miesto.'**
  String get backupError;

  /// No description provided for @invalidBackup.
  ///
  /// In sk, this message translates to:
  /// **'Zálohu sa nepodarilo načítať. Skontrolujte súbor JSON.'**
  String get invalidBackup;

  /// No description provided for @replaceLists.
  ///
  /// In sk, this message translates to:
  /// **'Zbierka: {owned} • Zoznam želaní: {wanted}\n\nZáloha nahradí oba zoznamy vrátane poznámok, vlastných textov a hodnotení. Tento krok sa nedá vrátiť.'**
  String replaceLists(int owned, int wanted);

  /// No description provided for @booklet.
  ///
  /// In sk, this message translates to:
  /// **'Text skladby'**
  String get booklet;

  /// No description provided for @trackIndex.
  ///
  /// In sk, this message translates to:
  /// **'Zoznam skladieb'**
  String get trackIndex;

  /// No description provided for @myLyrics.
  ///
  /// In sk, this message translates to:
  /// **'Vlastný text'**
  String get myLyrics;

  /// No description provided for @editLyrics.
  ///
  /// In sk, this message translates to:
  /// **'Upraviť vlastný text'**
  String get editLyrics;

  /// No description provided for @addLyrics.
  ///
  /// In sk, this message translates to:
  /// **'Pridať vlastný text'**
  String get addLyrics;

  /// No description provided for @deleteLyrics.
  ///
  /// In sk, this message translates to:
  /// **'Odstrániť vlastný text?'**
  String get deleteLyrics;

  /// No description provided for @lyricsCount.
  ///
  /// In sk, this message translates to:
  /// **'Počet vlastných textov na odstránenie'**
  String get lyricsCount;

  /// No description provided for @another.
  ///
  /// In sk, this message translates to:
  /// **'Nájsť inú verziu'**
  String get another;

  /// No description provided for @chooseLyrics.
  ///
  /// In sk, this message translates to:
  /// **'Vybrať verziu'**
  String get chooseLyrics;

  /// No description provided for @sourceLink.
  ///
  /// In sk, this message translates to:
  /// **'Otvoriť zdroj'**
  String get sourceLink;

  /// No description provided for @instrumental.
  ///
  /// In sk, this message translates to:
  /// **'Inštrumentálna skladba'**
  String get instrumental;

  /// No description provided for @missingLyrics.
  ///
  /// In sk, this message translates to:
  /// **'Text sa nenašiel.'**
  String get missingLyrics;

  /// No description provided for @lyricsError.
  ///
  /// In sk, this message translates to:
  /// **'Nepodarilo sa načítať text z LRCLIB.'**
  String get lyricsError;

  /// No description provided for @fontSize.
  ///
  /// In sk, this message translates to:
  /// **'Veľkosť písma'**
  String get fontSize;

  /// No description provided for @alignLyrics.
  ///
  /// In sk, this message translates to:
  /// **'Zarovnanie textu'**
  String get alignLyrics;

  /// No description provided for @stayAwake.
  ///
  /// In sk, this message translates to:
  /// **'Ponechať zapnutú obrazovku'**
  String get stayAwake;

  /// No description provided for @flipSide.
  ///
  /// In sk, this message translates to:
  /// **'Otočte platňu'**
  String get flipSide;

  /// No description provided for @changeDisc.
  ///
  /// In sk, this message translates to:
  /// **'Vymeňte platňu'**
  String get changeDisc;

  /// No description provided for @prevSong.
  ///
  /// In sk, this message translates to:
  /// **'Predošlá'**
  String get prevSong;

  /// No description provided for @nextSong.
  ///
  /// In sk, this message translates to:
  /// **'Ďalšia'**
  String get nextSong;

  /// No description provided for @smallText.
  ///
  /// In sk, this message translates to:
  /// **'Malé'**
  String get smallText;

  /// No description provided for @mediumText.
  ///
  /// In sk, this message translates to:
  /// **'Stredné'**
  String get mediumText;

  /// No description provided for @largeText.
  ///
  /// In sk, this message translates to:
  /// **'Veľké'**
  String get largeText;

  /// No description provided for @leftText.
  ///
  /// In sk, this message translates to:
  /// **'Vľavo'**
  String get leftText;

  /// No description provided for @centerText.
  ///
  /// In sk, this message translates to:
  /// **'Na stred'**
  String get centerText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'sk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sk':
      return AppLocalizationsSk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
