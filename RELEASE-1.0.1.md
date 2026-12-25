# Riskonacci 1.0.1 — niet vergeten (uit de pre-release-check van 19 nov 2026)

Stand 25 dec 2026: iOS 1.0.1 (build 8) is goedgekeurd en live sinds 06:22 (NL-tijd). macOS 1.0.1 is op 24 dec ingediend;
daar is nog geen uitslag van gezien. Tot die er is, draait de Mac-versie 1.0 zonder de Firestore-TLS-patch.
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

## Pre-release-check 23 dec 2026 (build 8): GO na de toesteltest
- [x] Samen spelen gerepareerd (build 6 was daarom NO-GO); getest met twee iPhone-simulators en met Android.
- [x] De maker van een room blijft host zolang die aanwezig is; getest met twee iPhone-simulators en Android samen.
- [x] Geen crash meer als aanmelden mislukt; meldingen bij geen verbinding en onbekende roomcode.
- [x] Sleutelhangerrecht toegevoegd voor aanmelden op de Mac; hosten op de Mac getest.
- [x] Richtlijn 2.3.10: Google Play-link in de room-uitnodiging vervangen door de website (build 5 was daarom NO-GO).
- [x] Versie 1.0.1 aangemaakt voor iOS en macOS, build 8 gekoppeld, teksten en release-notes EN + NL gezet.
- [x] Samen spelen op echte toestellen getest door Ed (bevestigd 24 dec 2026).
- [ ] App Privacy-label nalopen in App Store Connect.
- [x] Ingediend op 24 dec 2026 (iOS + macOS), op Eds akkoord. Wordt na goedkeuring automatisch vrijgegeven.
      Android 1.0.5 (vc7) is dezelfde dag naar productie op Google Play gestuurd.

**Zoekwoorden:** in App Store Connect staan nog de oude. De nieuwe set in `fastlane/metadata` (7 dec) hoort bij de nieuwe
naam "Riskonacci: Planning Poker" en ondertitel; alleen samen doorvoeren, anders vallen "planning poker" en "scrum" weg.

**Bouwen:** draai `fastlane beta` en `fastlane mac` na elkaar. Tegelijk gestart krijgen ze hetzelfde archiefpad.
