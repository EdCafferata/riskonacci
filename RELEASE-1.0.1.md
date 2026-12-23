# Riskonacci 1.0.1 — niet vergeten (uit de pre-release-check van 19 nov 2026)

Stand: iOS 1.0 en macOS 1.0 zijn live. Build 6 (1.0.1) is op 23 dec 2026 geüpload voor iOS en macOS.
Er hangt een lege, niet-ingediende reviewSubmission (READY_FOR_REVIEW, 0 items) — mag weg of hergebruikt worden.

**Al geregeld in de repo:**
- [x] Store-URL's in `fastlane/metadata/*/{support,marketing,privacy}_url.txt`. De live iOS-versie wijst nog naar
      `github.com/EdCafferata/riskonacci` (NL-support), `cafferata.info/riskonacci-support.html` (EN) en
      `cafferata.info` als marketing-URL; met deze bestanden zet `fastlane` ze bij 1.0.1 goed.
- [x] Release-notes 1.0.1 (stond nog "First public release").

**Opgelost 19 nov (via API, live, geen build nodig):**
- [x] Derde fooi (Aperitivo) werkte niet: `tip.aperetivo` stond op DEVELOPER_REMOVED_FROM_SALE. Weer in de verkoop
      gezet (175 landen, APPROVED, naam terug naar "Aperitivo Tip"); het halve NON_CONSUMABLE `tip.aperitivo` verwijderd.
      De code (`TipProduct.aperitivo` = `tip.aperetivo`) klopt dus en blijft zo.

**Verder:**
- [ ] Minimaal iOS/macOS 26.0 — overwegen omlaag te gaan (zoals Duski → 18.0) voor meer bereik.
- [ ] Testen op een echt toestel, daarna pre-release-check (skill `pre-release-app-review`) en indienen (iOS + macOS).

## Pre-release-check 23 dec 2026 (build 6): NO-GO, niet indienen
- [ ] **Samen spelen werkt niet:** niemand wordt host, dus onthullen, resetten en van kaartset wisselen kan niet
      (`MultiplayerRoomViewModel.swift`, deelnemer krijgt een lege id). Android heeft de oplossing al.
- [ ] Crash bij hosten of meedoen als aanmelden bij Firebase mislukt (lege document-id).
- [ ] Extra tik na beide rondes overschrijft Impact met een Likelihood-kaart.
- [x] Richtlijn 2.3.10: Google Play-link in de room-uitnodiging vervangen door de website (build 5 was daarom NO-GO).
- [x] Versie 1.0.1 aangemaakt voor iOS en macOS, build 6 gekoppeld, teksten en release-notes EN + NL gezet.
- [ ] Testen op een echte iPhone en Mac (alleen in de simulator getest: room hosten en meedoen werkt).
- [ ] App Privacy-label nalopen in App Store Connect.
- [ ] Indienen (iOS + macOS), na akkoord van Ed. Staat op automatisch vrijgeven na goedkeuring.

**Zoekwoorden:** in App Store Connect staan nog de oude. De nieuwe set in `fastlane/metadata` (7 dec) hoort bij de nieuwe
naam "Riskonacci: Planning Poker" en ondertitel; alleen samen doorvoeren, anders vallen "planning poker" en "scrum" weg.

**Bouwen:** draai `fastlane beta` en `fastlane mac` na elkaar. Tegelijk gestart krijgen ze hetzelfde archiefpad.
