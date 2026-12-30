# Kadans marketing – voortgang

Werkwijze: skill `app-marketing` (staat op Sems pc in `C:\Users\sbden\.claude\skills\app-marketing\`).
Eigen regels van Kadans gaan voor: `docs/instagram-stijl.md`.

## Besloten (Sem, 24-12-2026)
1. Plaatsen: net zo vaak als Routely (elke dag foto/carrousel 17:30, reel 18:00, verhaal 18:30).
2. Makers benaderen: op dezelfde manier als Routely (eerst alleen tekst, iets noemen wat je echt op het profiel zag, video na een ja).
3. Wie en hoeveel: zoals Routely (800–10.000 volgers, max. 30 per dag in rondes van 10). Wie Routely al benaderde wordt overgeslagen.
4. Vergoeding: overnemen. Tot Premium te koop is gratis Premium als bedankje; daarna de Routely-afspraak (€20 per volledig jaar).
5. Volger krijgt: eerste maand gratis + codewoord WEER.
7. Startdatum: **7 januari 2027** (Sem, 24-12). Risico: hangt af van goedkeuring Google (test tot minstens 2-1, daarna beoordeling).
6. **Beeld: alle AI-beelden weg. Alleen echte lopers, liefst met een telefoon in de hand.** Gratis bronnen (Pexels, Free License), bron in `bronnen.txt`.
   Teksten van bestaande berichten blijven zoals ze zijn.

## Gedaan
- 24-12: @kadans.app is bereikbaar (via de Composio-koppeling, lezen werkt). Let op: de standaard-account in die koppeling is @routely.run;
  bij plaatsen altijd het Kadans-account kiezen.
- 24-12: de laatste 20 berichten nagekeken: 11 met AI-beeld (zie `beeldvervanging.md`), per bericht een echte foto gekozen.

## Open (fase 0, eerst oplossen)
- Premium kopen werkt nog niet: `REVENUECAT_ANDROID_KEY` ontbreekt in GitHub Secrets.
- Site kadans.fit noemt nog "1 december" als lanceerdatum → "binnenkort", zonder datum.
- Winkeltekst noemt prijzen (€5/€40) → eruit.
- Geen vaste lanceerdatum noemen: gesloten test sinds 19-12, daarna beoordeling Google.
- Akkoord Sem op de nieuwe beelden, daarna pas iets vervangen of plaatsen.

## Planning vervangen (Sem akkoord 24-12): 3 per avond, oudste AI-bericht eerst
Plaatsen gaat automatisch (geplande taken in de Kadans-sessie). **24-12 avond: Sem heeft zelf de AI-berichten gearchiveerd die weg moesten; de rest (o.a. #2, #3, #13) blijft staan. Bij de volgende posts hoeft niets meer verwijderd te worden.** Verwijderen kan niet via de koppeling (24-12 getest: Instagram-API geeft "Unsupported delete request"): Sem doet dat met de hand.

| Nr | Wanneer | Nieuw | Verwijder (oud AI-bericht) | Status |
|---|---|---|---|---|
| 1 | 24-12 17:30 | Eerst de wind tegen. | #20 Running, defined (30-10) | geplaatst 17:31 ([link](https://www.instagram.com/p/DhVoveooWqW/)), oud #20 wissen |
| 2 | 24-12 18:00 | Windstil. Droog. | #13 Om 7:10 droog, windstil (26-11) | geplaatst 18:01 ([link](https://www.instagram.com/p/DhVsM8dIWl6/)), oud #13 wissen |
| 3 | 24-12 18:30 | De straat is nog nat. | #12 Drijfnat (27-11) | geplaatst 18:30 ([link](https://www.instagram.com/p/DhVvmYAobxH/)), oud #12 wissen |
| 4 | 25-12 17:30 | Nog even schuilen? | #11 Regen? Kadans weet wanneer (27-11) | geplaatst 17:30 ([link](https://www.instagram.com/p/DhYNhx1ob1y/)) |
| 5 | 25-12 18:00 | Samen lopen? | #9 Zaterdag: droog en windstil (28-11) | geplaatst 18:00 ([link](https://www.instagram.com/p/DhYQ8zeoZXM/)) |
| 6 | 25-12 18:30 | Nog licht genoeg? | #7 Droog vertrekken? (28-11) | geplaatst 18:30 ([link](https://www.instagram.com/p/DhYUYWwIbIp/)) |
| 7 | 26-12 17:30 | Even checken. | #6 Zondag: rustig vertrekken? (29-11) | geplaatst 17:31 ([link](https://www.instagram.com/p/DhayVxZlP3F/)) |
| 8 | 26-12 18:00 | Nu, of straks? | #4 Droog vertrekken? (29-11) | geplaatst 18:00 ([link](https://www.instagram.com/p/Dha1vu1lEMa/)) |
| 9 | 26-12 18:30 | Het licht komt door. | #3 Maandag: start schoon (30-11) | geplaatst 18:30 ([link](https://www.instagram.com/p/Dha5KqkFJEw/)) |
| 10 | 27-12 17:30 | Wanneer ga je? | #2 Maandag: wanneer ga je? (30-11) | gemist (taak kwam pas 28-12 binnen), wacht op nieuwe datum van Sem |
| 11 | 27-12 18:00 | Blijft het droog? | #1 Maandag, droog? (30-11) | gemist (taak kwam pas 28-12 binnen), wacht op nieuwe datum van Sem |
- Instagram-bio aanpassen (Sem, op telefoon of via de pc-sessie in Chrome): "Voor lopers in Nederland · start 7 januari" i.p.v. "start 1 december".

## Verhalen
- `verhalen/01_nu-of-straks.jpg`: voorstel (24-12), foto Pexels 4436296, kaart uit `site/app/vandaag.jpg`. Maken: `tools/insta/verhaal.py`.
- 24-12: verhaal 1 geplaatst (media-id 17962701615270519), op verzoek van Sem meteen in plaats van 25-12.

## Makers benaderen
- 24-12: Sem akkoord met de berichttekst in `app.json`: jaar gratis Premium, €1 per betaalde maand per volger in het eerste jaar, samen maximaal €20 bij een vol jaar (bonus €8), 7 januari noemen, later op 24-12 gewijzigd in 3 x 10 per dag (08:00, 09:00, 10:00). Nog niemand benaderd. Filmpje klaar: `video/kadans_promo.mp4`.
- Gebruik `tools/insta/dm.py` uit deze repo (niet die van de skill: die weigert "7 januari").
- Lijsten met namen staan in `.gitignore`: de repo is openbaar.
- Eerst nodig: Premium te koop, een makercode getest in de app, korte video. Tellen per code is gebouwd (0046). Zie `PLANNING.md`.
- 24-12: Sem akkoord met de 11 berichten van 28 t/m 31 december (`week-28-12/schema.json`); alle 11 ingepland op 17:30/18:00/18:30.
- 24-12: tweede film in futuristische stijl klaar: `video/kadans_tech.mp4` (20 s, alles code, maker `tools/insta/tech/`). Nog niet ingepland, wacht op Sem.
- 25-12: versie 2 klaar: `video/kadans_tech2.mp4` (27 s, 1.440 minuten, echte loopbeelden van Pexels, zie `bronnen.txt`; maker `tools/insta/tech/render2.sh`). Vervangt versie 1. Nog niet ingepland, wacht op Sem.
- 25-12: versie 3 klaar, heel andere stijl: `video/kadans_1440.mp4` (27,6 s, papier en inkt, echte weerdag 6-11-2022, geluid = voetstappen/regen/wind; maker `tools/insta/loper/`). Vervangt versie 2. Nog niet ingepland, wacht op Sem.
- 25-12: versie 3 afgekeurd door Sem (veel lopers, getekende wind/regen). Versie 4: `video/kadans_zelfde_rondje.mp4` (26,4 s, alleen echte beelden, dag spoelt terug van 17:10 naar 10:35; maker `tools/insta/terug/`). Akkoord van Sem: reel ingepland 25-12 20:00 (tekst in `video/kadans_zelfde_rondje.txt`). Geplaatst 20:01 ([link](https://www.instagram.com/reel/DhYesePhwDi/)). Eerste reel via Composio: verwerken duurde ongeveer een minuut; status via INSTAGRAM_GET_POST_STATUS (creation_id).
- 25-12: 1 t/m 7 januari gemaakt (`week-01-01/`, 20 berichten waarvan 6 reels; makers `tools/insta/januari/` + `tools/insta/week/maak.js`). Akkoord van Sem 25-12, ingepland (19 stuks). 7-1 alleen plaatsen als de winkelpagina open is.
- 28-12: 28_foto geplaatst 17:30 ([link](https://www.instagram.com/p/Dhf75pyoWlC/)). Door Sem gearchiveerd: vond hem niet leuk (man met boodschappentas in een drukke straat, geen herkenbare hardloper). Niet opnieuw plaatsen en zulke foto's niet meer kiezen.
- 28-12: 28_reel geplaatst 18:22 ([link](https://www.instagram.com/reel/DhgBq35uM8_/)).
- 28-12: 28_verhaal geplaatst 18:30 (media-id 18234859462333930).
- 29-12: 29_wind geplaatst 17:31 ([link](https://www.instagram.com/p/Dhigv_5odFT/)).
- 29-12: 29_reel geplaatst 18:01 ([link](https://www.instagram.com/reel/DhikLBJM6DW/)).
- 29-12: 29_verhaal geplaatst 18:30 (media-id 17893927452623988).
- 30-12: 30_types geplaatst 17:31 ([link](https://www.instagram.com/p/DhlFkaeId5i/)).
- 30-12: 30_reel geplaatst 18:01 ([link](https://www.instagram.com/reel/DhlI9hFNeDH/)).
- **30-12 18:06, PAUZE op verzoek van Sem:** "Niks meer posten tot de 12 testers is gedaan". Alle geplande taken van 30_verhaal t/m 07_reel (22 stuks) staan uit, niets verwijderd. Niets plaatsen, ook geen gemiste of losse berichten (post 10 en 11), tot Sem zegt dat het weer mag. Daarna eerst nieuwe datums afspreken: veel teksten noemen 7 januari.
- 30-12: Sem koos "na de testronde van vanavond". Pas als die ronde klaar is gaan de 21 taken vanaf 31_foto weer aan (controle om 21:15). 30_verhaal vervalt.
