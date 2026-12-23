# Riskonacci — LinkedIn-log

Wekelijkse LinkedIn-posts (routine `weekly-linkedin-monetized-apps`, rotatie Duski / Dicom Viewer / Riskonacci).
Nieuwste entry bovenaan. Store-links altijd in de eerste reactie, max. 3–4 hashtags.

## 2026-12-23 — Riskonacci
**Status:** klaargezet in composer (nog niet verzonden door Ed) — ingebouwde browser van de Claude-app, ingelogd als in/ed-cafferata. Beurt via rotatie: Riskonacci laatst op 2 dec (Duski 9 dec, Dicom Viewer 16 dec). Let op: 1.0.1 (iOS/Mac) en 1.0.5 (Android) zijn nog niet uit; de tekst zegt dat ook. Na de release de alinea "De update is nog niet uit" aanpassen.
**Eerste reactie:** App Store (iPhone, iPad, Mac): https://apps.apple.com/app/riskonacci/id6807144804 · Google Play: https://play.google.com/store/apps/details?id=info.cafferata.riskonacci

Sommige bugs zie je pas als je een app test zoals een team hem gebruikt: met meerdere deelnemers tegelijk.

Dat bleek deze week bij Riskonacci, mijn app voor planning poker met een ingebouwde risicomatrix. Bij het testen van de volgende versie ging het samen spelen in één room op iPhone mis.

Dus is dat deel onder handen genomen. Kaarten en stemmen horen nu altijd bij dezelfde ronde, wie de room maakt blijft host zolang die aanwezig is, en een onbekende roomcode geeft een duidelijke melding.

De update is nog niet uit. Eerst volgt een test op echte toestellen, daarna gaat hij naar de stores.

Een app voor teams test je dus niet in je eentje.

Riskonacci is gratis, met een vrijwillige fooienpot. Links in de eerste reactie.

#agile #scrum #indiedev #buildinpublic

## 2026-12-02 — Riskonacci
**Status:** gepost door Ed (zonder afbeelding); eerste reactie met store-links op Eds verzoek door Claude geplaatst
**Eerste reactie:** App Store (iPhone, iPad, Mac): https://apps.apple.com/app/riskonacci/id6807144804 · Google Play: https://play.google.com/store/apps/details?id=info.cafferata.riskonacci

In bijna elk team zit iemand die bij het schatten nooit als eerste iets zegt. Juist die stem wil je horen.

Daarom draait in Riskonacci iedereen zijn kaart tegelijk om. Geen ankereffect, geen meepraten: ligt er ineens een 13 tussen de vijven, dan weet je waar het gesprek begint. Bij risico's werkt het net zo: kans en impact apart gescoord, alle stemmen samen in een 5×5-heatmap.

Sinds vorige week bevat de uitnodiging die je vanuit de Android-app deelt ook de downloadlinks. Een collega zonder de app zit zo met de 5-tekencode in je room, zonder account of inlog.

Gratis op iPhone, iPad, Mac en Android, met een vrijwillige fooienpot. Links in de eerste reactie.

#scrum #agile #teamwork #indiedev

## 2026-11-18 — Riskonacci
**Status:** gepost door Ed (met afbeelding `riskonacci-risk-matrix.png`, store-links in de eerste reactie)

Een risico scoren is één ding. Maar hoe veilig is de tool waarmee je dat doet?

Riskonacci is planning poker met een ingebouwde risicomatrix. Het team stemt eerst op kans en dan op impact, en ieders stem verschijnt als bolletje in een 5×5-heatmap (zie de afbeelding). Zo zie je meteen wie een 20 ziet waar de rest een 4 ziet, en daar zit het gesprek.

Omdat je er ook gevoelige risico's mee bespreekt, heb ik de app zelf zo zuinig mogelijk gebouwd:
🔒 Geen account of inlog: elk toestel krijgt een anoniem ID
🔑 Meedoen kan alleen met een room-code van 5 tekens
✋ Je stem kan alleen door jou worden gezet of verwijderd
🧹 Verlaat je de room, dan worden je deelnemer- en stemgegevens gewist
🛡️ Geen eigen server, en de code krijgt elke dag een security-check (CodeQL en Dependabot)

Gratis op iPhone, iPad, Mac en Android, met een vrijwillige fooienpot. Link in de eerste reactie.

#agile #scrum #riskmanagement #indiedev
