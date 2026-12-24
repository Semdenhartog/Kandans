# Opdracht voor de sessie op Sems pc: makers benaderen voor Kadans

Akkoord van Sem (24-12): 3 rondes van 10 per dag, om **08:00, 09:00 en 10:00**, tekst uit `app.json`, werkwijze van Routely.
Gebruik de skill `app-marketing` (`references/makers-benaderen.md`), met het script `tools/insta/dm.py` uit deze repo:
dat kent de datum 7 januari, de versie in de skill weigert die.

1. **Klaarzetten.** `git pull` in de map van Kandans. Kopieer `marketing-2026-12/app.json` naar een werkmap **buiten de repo**
   (bijvoorbeeld `Desktop\Kadans\outreach-2026-12`) en draai `python -I tools/insta/dm.py start <werkmap>`.
   Namen van makers komen nooit in de repo, want die is openbaar.
2. **Zoeken in Chrome.** 30 Nederlandse of Vlaamse hardlopers voor de volgende dag: 800 tot 10.000 volgers, 18 of ouder, plaatst zelf
   over hardlopen. Bekijk elk profiel en noteer één echt gezien ding voor de eerste zin. Niets over gezondheid, blessures, gewicht of
   familie. Het script slaat iedereen over die al bericht van Routely kreeg; staan de Routely-lijsten er niet, stop dan en meld het.
3. **Voorleggen.** `dm.py bij`, laat Sem de lijst zien (naam, volgers, eerste zin, code). Pas na zijn ja: `dm.py akkoord`.
4. **Versturen** om 08:00, 09:00 en 10:00, steeds 10, als **@kadans.app**. Controleer dat account vóór elke ronde; @routely.run is
   ook ingelogd. Nooit tegelijk met een ronde van Routely in dezelfde Chrome. Na elk bericht `dm.py klaar`.
   Loopt een ronde uit, dan begint de volgende pas als die klaar is.
5. **Stoppen.** Bij een waarschuwing, blokkade, captcha of inlogscherm van Instagram: `STOP.txt` in de werkmap, niets meer versturen
   die dag en Sem laten weten wat er stond. Niet omzeilen.
6. **Na een ja:** stuur `marketing-2026-12/video/kadans_promo.mp4`, vraag of ze Android of iPhone hebben (Kadans start op Android) en
   stem de code af. Code aanmaken in Supabase: `select public.create_maker_code('CODE', 'accountnaam');`
   Een nee: bedanken en klaar. Geen herinnering na stilte. Andere bedragen of afspraken eerst aan Sem voorleggen.
7. **'s Avonds** een kort verslag: verstuurd, mislukt, ja, nee, vragen.
