# Vinyl Vault

A Flutter app for keeping track of vinyl records on Android and iPhone.

## Run locally

Start an Android emulator or iOS simulator, then run

```sh
flutter pub get
flutter run
```

## Lyric booklet

Tap a track to open its page. Swipe between songs or use the index to jump to a different LP or side. The book button resumes the last page while the album stays open. Use the text controls to change size, alignment and whether the screen stays awake.

Opening a song sends its artist, title, album and available duration or its selected entry ID to [LRCLIB](https://lrclib.net/docs). Choose another version from the menu if the recording differs. A missing result can also mean the song has no entry.

For collection and wishlist albums, the menu lets you add personal lyrics. They work offline and take priority over the online version. Removing your entry restores the selected version. Discover previews are read-only.

Private JSON backups include personal text and match IDs. Online lyrics stay in memory while the album is open. The public demo contains no lyrics.

## Demo tracklists

The offline examples use vinyl side labels from these releases. Other editions can differ.

- [Random Access Memories](https://www.vinylmalta.com/product/daft-punk-random-access-memories-88883716861)
- [Communiqué](https://recordtribe.com/albums/dire-straits-communique/)
- [Love Over Gold](https://petesmusic.co.uk/product/dire-straits-love-over-gold-3/)
- [Brothers in Arms](https://ministryofculture.io/collection/770027)
- [Rumours](https://musicbrainz.org/release/7ec069c0-4424-3169-8ed0-d5e2473e0e84)
- [The Dark Side of the Moon](https://musicbrainz.org/release/25f12df1-e0d3-4ce0-a64f-da1cbd1c0cbb)
