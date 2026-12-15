// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get favourites => 'Obľúbené';

  @override
  String get sortError => 'Poradie sa nepodarilo uložiť.';

  @override
  String get wishlist => 'Zoznam želaní';

  @override
  String get addAlbum => 'Pridať album';

  @override
  String get loadError =>
      'Zbierku sa nepodarilo načítať. Uložené údaje zostali nezmenené.';

  @override
  String get emptyCollection => 'Zbierka je zatiaľ prázdna.';

  @override
  String get searchCollection => 'Hľadať v zbierke';

  @override
  String get clearSearch => 'Vymazať vyhľadávanie';

  @override
  String get sortAndFilter => 'Zoradiť a filtrovať';

  @override
  String get clearFilters => 'Vymazať filtre';

  @override
  String get noAlbums => 'Nenašli sa žiadne albumy.';

  @override
  String get discoverHint => 'Vyhľadajte album alebo interpreta.';

  @override
  String get enterSearch => 'Zadajte názov albumu alebo interpreta.';

  @override
  String get noReleases => 'Nenašli sa žiadne vinylové vydania.';

  @override
  String get serverBusy =>
      'MusicBrainz je práve preťažený. Skúste to o chvíľu znova.';

  @override
  String get searchFailed => 'Vyhľadávanie zlyhalo. Skontrolujte pripojenie.';

  @override
  String get chooseEdition => 'Vyberte vydanie';

  @override
  String get saved => 'Uložené';

  @override
  String get discover => 'Objavovať';

  @override
  String get addManually => 'Pridať ručne';

  @override
  String get searchHint => 'Album alebo interpret';

  @override
  String get search => 'Hľadať';

  @override
  String editions(int count) {
    return 'Vydania: $count';
  }

  @override
  String get details => 'Detail albumu';

  @override
  String get releaseError => 'Vydanie sa nepodarilo načítať.';

  @override
  String get retry => 'Skúsiť znova';

  @override
  String get saveError => 'Zmenu sa nepodarilo uložiť.';

  @override
  String get removeTitle => 'Odobrať album?';

  @override
  String removeQuestion(String title) {
    return 'Album „$title“ sa odstráni spolu s poznámkami a hodnotením.';
  }

  @override
  String get cancel => 'Zrušiť';

  @override
  String get remove => 'Odobrať';

  @override
  String get back => 'Späť';

  @override
  String get editAlbum => 'Upraviť album';

  @override
  String get unfavourite => 'Odobrať z obľúbených';

  @override
  String get favourite => 'Pridať medzi obľúbené';

  @override
  String get missingAlbum => 'Album sa nenašiel.';

  @override
  String get addOwned => 'Pridať do zbierky';

  @override
  String get addWanted => 'Pridať do zoznamu želaní';

  @override
  String get moveOwned => 'Presunúť do zbierky';

  @override
  String get notes => 'Poznámky';

  @override
  String get tracks => 'Skladby';

  @override
  String get removeWanted => 'Odobrať zo zoznamu želaní';

  @override
  String get removeOwned => 'Odobrať zo zbierky';

  @override
  String get noTracks => 'Zoznam skladieb nie je dostupný.';

  @override
  String side(String label) {
    return 'Strana $label';
  }

  @override
  String get imageError => 'Obrázok sa nepodarilo načítať.';

  @override
  String get pickCover => 'Vybrať obal z galérie';

  @override
  String get cancelPick => 'Zrušiť výber';

  @override
  String get removeCover => 'Odstrániť vlastný obal';

  @override
  String get albumError => 'Album sa nepodarilo uložiť.';

  @override
  String get newAlbum => 'Nový album';

  @override
  String get titleField => 'Názov albumu *';

  @override
  String get titleRequired => 'Zadajte názov albumu.';

  @override
  String get artistField => 'Interpret *';

  @override
  String get artistRequired => 'Zadajte interpreta.';

  @override
  String get year => 'Rok vydania';

  @override
  String get yearInvalid => 'Zadajte štvorciferný rok.';

  @override
  String get recordCount => 'Počet platní';

  @override
  String get countInvalid => 'Zadajte kladné celé číslo.';

  @override
  String get genre => 'Žáner';

  @override
  String get destination => 'Uložiť do';

  @override
  String get collection => 'Zbierka';

  @override
  String get save => 'Uložiť';

  @override
  String starRating(int stars) {
    return '$stars z 5';
  }

  @override
  String get clearRating => 'Zrušiť hodnotenie';

  @override
  String get emptyWishlist => 'Zoznam želaní je prázdny.';

  @override
  String get wishlistHint =>
      'Cez tlačidlo + vyhľadajte album, ktorý si chcete kúpiť.';

  @override
  String get artist => 'Interpret';

  @override
  String get title => 'Názov';

  @override
  String get added => 'Dátum pridania';

  @override
  String get rating => 'Hodnotenie';

  @override
  String get sortBy => 'Zoradiť podľa';

  @override
  String get filters => 'Filtre';

  @override
  String get onlyFavourites => 'Iba obľúbené';

  @override
  String get allArtists => 'Všetci interpreti';

  @override
  String get allGenres => 'Všetky žánre';

  @override
  String get apply => 'Použiť';

  @override
  String get randomAlbum => 'Náhodný album';

  @override
  String get albums => 'Albumy';

  @override
  String get records => 'Platne';

  @override
  String get artists => 'Interpreti';

  @override
  String get noteHint => 'Napíšte poznámku…';

  @override
  String get noteError => 'Poznámky sa nepodarilo uložiť.';

  @override
  String get settings => 'Nastavenia';

  @override
  String get language => 'Jazyk';

  @override
  String get clearLists => 'Vymazať zbierku a zoznam želaní';

  @override
  String get restoreDemo => 'Obnoviť ukážkovú zbierku';

  @override
  String get clearWarning =>
      'Odstránia sa všetky albumy z oboch zoznamov vrátane poznámok, vlastných textov a hodnotení. Tento krok sa nedá vrátiť.';

  @override
  String get restoreWarning =>
      'Ukážkové albumy nahradia zbierku aj zoznam želaní. Prídete o vlastné poznámky, vlastné texty a hodnotenia. Tento krok sa nedá vrátiť.';

  @override
  String get clear => 'Vymazať';

  @override
  String get restore => 'Obnoviť';

  @override
  String get exportBackup => 'Uložiť zálohu JSON';

  @override
  String get importBackup => 'Obnoviť zo zálohy JSON';

  @override
  String get backupInfo =>
      'Záloha obsahuje oba zoznamy, poznámky, vlastné texty aj uložené obaly. Uchovajte ju v súkromí.';

  @override
  String get backupSaved => 'Záloha bola uložená.';

  @override
  String get backupError =>
      'Zálohu sa nepodarilo vytvoriť. Skontrolujte obaly a voľné miesto.';

  @override
  String get invalidBackup =>
      'Zálohu sa nepodarilo načítať. Skontrolujte súbor JSON.';

  @override
  String replaceLists(int owned, int wanted) {
    return 'Zbierka: $owned • Zoznam želaní: $wanted\n\nZáloha nahradí oba zoznamy vrátane poznámok, vlastných textov a hodnotení. Tento krok sa nedá vrátiť.';
  }

  @override
  String get booklet => 'Text skladby';

  @override
  String get trackIndex => 'Zoznam skladieb';

  @override
  String get myLyrics => 'Vlastný text';

  @override
  String get editLyrics => 'Upraviť vlastný text';

  @override
  String get addLyrics => 'Pridať vlastný text';

  @override
  String get deleteLyrics => 'Odstrániť vlastný text?';

  @override
  String get lyricsCount => 'Počet vlastných textov na odstránenie';

  @override
  String get another => 'Nájsť inú verziu';

  @override
  String get chooseLyrics => 'Vybrať verziu';

  @override
  String get sourceLink => 'Otvoriť zdroj';

  @override
  String get instrumental => 'Inštrumentálna skladba';

  @override
  String get missingLyrics => 'Text sa nenašiel.';

  @override
  String get lyricsError => 'Nepodarilo sa načítať text z LRCLIB.';

  @override
  String get fontSize => 'Veľkosť písma';

  @override
  String get alignLyrics => 'Zarovnanie textu';

  @override
  String get stayAwake => 'Ponechať zapnutú obrazovku';

  @override
  String get flipSide => 'Otočte platňu';

  @override
  String get changeDisc => 'Vymeňte platňu';

  @override
  String get prevSong => 'Predošlá';

  @override
  String get nextSong => 'Ďalšia';

  @override
  String get smallText => 'Malé';

  @override
  String get mediumText => 'Stredné';

  @override
  String get largeText => 'Veľké';

  @override
  String get leftText => 'Vľavo';

  @override
  String get centerText => 'Na stred';
}
