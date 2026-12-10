# Riskonacci — Marketing-log

## 2026-12-10 (inbox-run 13:2x)
- **MARKETING-PLAN §0 status gecorrigeerd**: stond nog op "macOS REJECTED, Mac nergens claimen" en "Play-status bevestigen". Nu: Mac LIVE (~31 okt, universal purchase) en Android LIVE op Play (sinds 11 sep, link toegevoegd). Geen nieuwe posts gemaakt: er liggen nog 16 ongeposte LinkedIn-drafts (batch #01/#02).

## 2026-11-18
- **LinkedIn-post (NL) GEPOST door Ed** — thema: security-opties van Riskonacci + de 5×5-risicomatrix als afbeelding
  (`riskonacci-risk-matrix.png`). Punten: geen account (anoniem ID per toestel), meedoen alleen met een room-code van
  5 tekens, alleen jij kunt je eigen stem zetten/verwijderen (Firestore-rules), deelnemer- en stemgegevens gewist bij
  verlaten, geen eigen server + dagelijkse security-check (CodeQL/Dependabot). Platforms iPhone/iPad/Mac/Android
  (Mac is live). Store-links in de eerste reactie. Hashtags: #agile #scrum #riskmanagement #indiedev.

## 2026-09-25
- **ASO-lokalisaties (draft)** — `marketing/ASO-LOCALIZATIONS.md` (bron + limietcheck: `marketing/aso_locales.py`).
  13 store-locales (en-US, en-GB, nl-NL, de-DE, fr-FR, es-ES, es-MX, it, pt-BR, ru, ja, ko, zh-Hans): subtitle,
  keywords, promotional text. Store had alleen en-US + nl-NL terwijl de app 10 talen spreekt. en-US-keywords
  verspilden ruimte aan 'planning poker'/'risk' (staan al in naam/subtitle) → vervangen.
  Live zetten kan pas op een bewerkbare versie → meenemen bij de volgende release. ru/ja/ko/zh-Hans: native check gewenst.
- **LinkedIn-batch #01 (draft)** — `marketing/linkedin-batch-01.md`: 10 posts (NL/EN, 6 waarde + 4 app), ritme,
  eerste-reactie-linktekst, 20s-videoscript voor post 4. Posten = Ed.
- Open voor Ed: posts inplannen; beslissing Pro/Team-tier (MARKETING-PLAN §7) staat nog open.

## 2026-09-25 (18:15-run)
- **Artikel #01 (draft, NL+EN)** — `marketing/article-01-estimate-risk.md`: "Story points measure effort. Your sprint dies
  of risk." — waarde-eerst (60-seconden kans×impact-ronde), app pas in slotalinea. Voor LinkedIn-artikel, dev.to/Hashnode;
  Reddit alleen zonder app-alinea.
- **Launch-kit (draft)** — `marketing/LAUNCH-KIT.md`: feitenblad, Product Hunt (tagline/description/maker-comment/gallery-plan),
  Show HN (titel + tech-reactie, repo als URL), Indie Hackers-invalshoek, AlternativeTo-listing, volgorde + Ed-checklist.
  Claims geverifieerd: 11 talen (en + 10), geen ad-SDK, open source GPL-3.0, Android-poort = Kotlin. Mac/Play-beschikbaarheid
  bewust NIET geclaimd tot Ed bevestigt.
- Open voor Ed: accounts PH/HN/IH/AlternativeTo, akkoord Oscar Sarruco voor credit, beheerde sessie voor gallery-beelden.

## 2026-09-26 (00:12-run)
- **Short-video-scripts #01 + screenshot-overlays (draft)** — `marketing/short-video-scripts-01.md`: 10 clips (15–30 s,
  9:16) voor LinkedIn/Shorts met tijdlijn + in-beeldtekst, gebaseerd op echte UI-labels/decks uit de code; postvolgorde.
  Plus overlayteksten voor een 6-schermen-App Store-set in alle 11 app-talen (ja/ko/zh-Hans/ru: native check).
  Opnemen kan alleen in een beheerde sessie.
- **Outreach-pitchtemplates (draft)** — `marketing/OUTREACH-PITCHES.md`: spelregels tegen spam, doelgroepentabel,
  templates lijstje-auteur (EN+NL), nieuwsbrief, coach-DM, podcast, 1 follow-up. Niets verstuurd; eerst concrete contacten.
- Open voor Ed: beheerde opname-sessie, afzender kiezen, artikel #01 publiceren.

## 2026-10-10 (12:12-run, na ~2 weken stilstand — app stond dicht van 26 sep t/m 10 okt)
- **ASC-status gecheckt:** iOS 1.0 = READY_FOR_SALE (live); **macOS 1.0 = REJECTED** → Mac App Store nergens claimen.
  Afwijzingsreden staat alleen in het Resolution Center/Eds iCloud-mail (niet via de API leesbaar) → gemaild aan Ed.
- **Artikel #02 (draft, NL+EN)** — `marketing/article-02-effort-vs-risk-round.md`: "Effort round or risk round: which one
  does this backlog item need?" — vergelijking op methode-niveau (inspanning / risico / kans × impact) met vuistregel-tabel;
  app pas in slotalinea, geen concurrenten bij naam. Kaartlabels gecheckt tegen `Deck.swift`.
- Open voor Ed: macOS-afwijzing bekijken, artikel #01 + #02 publiceren, beslissing Pro/Team-tier.

## 2026-10-10 (15:12-run)
- Geen nieuwe opdracht van Ed (2 "Claude???"-mails = paywall-screenshots Duski, al verwerkt); OG Consent nog geblokkeerd.
- **Mac-claims verwijderd uit de kant-en-klare drafts** — macOS 1.0 is REJECTED, dus "iPhone, iPad en Mac" was niet meer waar:
  `linkedin-batch-01.md` (posts 2, 10 + eerste-reactie-tekst), `article-01-estimate-risk.md` (NL+EN-slotalinea),
  `ASO-LOCALIZATIONS.md` + bron `aso_locales.py` (promo en-GB, es-MX; limietcheck opnieuw OK), `LAUNCH-KIT.md`
  (feitenblad, PH-description, AlternativeTo). Tech-vermelding "Mac Catalyst" in de Show-HN-reactie blijft (feit over de code).
- **LinkedIn-batch #02 (draft)** — `marketing/linkedin-batch-02.md`: posts 11–18 (4 EN-waarde, 2 NL-waarde, 2 app), sluit aan
  op artikel #01/#02; kaartlabels (None→Critical) en GPL-3.0/publieke repo gecheckt. Plan-doel "15–20 posts" hiermee gehaald (18).
- Open voor Ed: macOS-afwijzing bekijken (reden staat in Resolution Center), batch #01 + #02 inplannen, artikelen publiceren,
  beslissing Pro/Team-tier.

## 2026-10-10 (18:12-run)
- Geen nieuwe mail van Ed; OG Consent nog geblokkeerd; ASC ongewijzigd (iOS live, macOS REJECTED).
- **Facilitator-guide "Een risicoronde in 15 minuten" (draft, EN+NL)** — `marketing/facilitator-guide-risk-round.md`:
  plan §4 "sjablonen". Bruikbaar zonder de app (schalen, 6 stappen, 4 acties, ingevuld voorbeeld), app alleen in de slotregel;
  hergebruik als LinkedIn-carrousel/dev.to/PDF. Schalen en NL-labels gecheckt tegen `RiskAxis.swift` + `Localizable.xcstrings`.
- `MARKETING-PLAN.md` §0 bijgewerkt: macOS = REJECTED, Mac niet claimen.
- Open voor Ed: publicatievorm kiezen, beheerde sessie voor matrix-screenshot; verder ongewijzigd (macOS-afwijzing, Pro/Team-tier).
