# Kopie van de skill app-marketing; enige verschil: app.json mag met "datum_mag" één datum toestaan (Sem, 24-12: 7 januari).
# Houdt bij wie een bericht krijgt. Verstuurt zelf niets. Uitleg: references/makers-benaderen.md
# python -I dm.py start|bij|akkoord|volgende|klaar|mislukt|antwoord|stand <werkmap> [...]
import collections, csv, datetime, json, os, re, shutil, sys
sys.stdout.reconfigure(encoding="utf-8")
KOL = ["nr", "handle", "naam", "volgers", "code", "bericht", "status", "verstuurd_op", "gevolgd", "antwoord", "afspraak", "opmerking"]
if len(sys.argv) < 3: sys.exit("Gebruik: dm.py start|bij|akkoord|volgende|klaar|mislukt|antwoord|stand <werkmap> [...]")
doe, W, a = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3:]
pad = lambda n: os.path.join(W, n)
norm = lambda h: h.strip().lstrip("@").lower()
nu = datetime.datetime.now()
# Een dag loopt van 06:00 tot 06:00, zodat een late ronde bij dezelfde dag telt.
dag = lambda d: (d - datetime.timedelta(hours=6)).date()

if doe == "start":
    os.makedirs(W, exist_ok=True)
    if not os.path.exists(pad("app.json")):
        shutil.copyfile(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "app-voorbeeld.json"), pad("app.json"))
    for n, t in (("verzendlijst.csv", ";".join(KOL) + "\n"), ("niet-benaderen.txt", ""), ("antwoorden.md", "# Antwoorden\n"), ("VOORTGANG.md", "# Voortgang\n\n## Besloten (met datum)\n\n## Gedaan\n\n## Open\n")):
        if not os.path.exists(pad(n)):
            with open(pad(n), "w", encoding="utf-8-sig" if n.endswith(".csv") else "utf-8", newline="") as f: f.write(t)
    print("klaar:", W); sys.exit()

cfg = json.load(open(pad("app.json"), encoding="utf-8-sig"))
with open(pad("verzendlijst.csv"), encoding="utf-8-sig", newline="") as f: rows = list(csv.DictReader(f, delimiter=";"))

def schrijf():
    t = pad("verzendlijst.csv.tmp")
    with open(t, "w", encoding="utf-8-sig", newline="") as f:
        w = csv.DictWriter(f, KOL, delimiter=";"); w.writeheader(); w.writerows(rows)
    os.replace(t, pad("verzendlijst.csv"))

def namen(p):
    "Alle accountnamen uit een tekstbestand of een csv met kolom handle. Ontbreekt het bestand, dan stoppen: anders krijgt iemand dubbel."
    if not os.path.exists(p): sys.exit("STOP: overslaan-lijst niet gevonden: " + p)
    t = open(p, encoding="utf-8-sig", newline="").read()
    if not p.lower().endswith(".csv"): return {norm(x) for x in t.splitlines() if x.strip()}
    d = ";" if t.split("\n")[0].count(";") > t.split("\n")[0].count(",") else ","
    r = csv.DictReader(t.splitlines(True), delimiter=d)
    if "handle" not in (r.fieldnames or []): sys.exit("STOP: geen kolom handle in " + p)
    return {norm(x["handle"]) for x in r if x["handle"]}

def overslaan():
    s = namen(pad("niet-benaderen.txt"))
    for p in cfg["ook_overslaan"]: s |= namen(p)
    return s

def fouten(t, code):
    f = []
    if len(t) > 1000: f.append(f"te lang ({len(t)})")
    if t.count(code) != 1: f.append("code staat er niet precies één keer in")
    if "VUL IN" in t or re.search(r"\{\w*\}", t): f.append("nog niet ingevuld")
    if "http" in t or "www." in t: f.append("link in eerste bericht")
    f += [f"'{w}' ontbreekt" for w in cfg["moet_erin"] if w.lower() not in t.lower()]
    if re.search(r"\b(de|het) (eerste|enige|beste) (app|hardloopapp)\b", t, re.I): f.append("claim eerste/enige/beste")
    if re.search(r"\b\d{1,2} (januari|februari|maart|april|mei|juni|juli|augustus|september|oktober|november|december)\b", " ".join(t.split("\n\n")[1:]).replace(cfg.get("datum_mag") or "\0", ""), re.I): f.append("vaste datum")
    return f

def zoek(h):
    r = [x for x in rows if norm(x["handle"]) == norm(h)]
    if not r: sys.exit("onbekend: " + h)
    return r[0]

if doe == "bij":
    skip = overslaan(); al = {norm(x["handle"]) for x in rows}; codes = {x["code"] for x in rows}; ok = 0
    with open(a[0], encoding="utf-8-sig", newline="") as f: nieuw = list(csv.DictReader(f, delimiter=";"))
    for x in nieuw:
        h, code = norm(x["handle"]), x["code"].strip().upper(); i = len(rows); f = []
        if h in al: f.append("staat al in de lijst")
        if h in skip: f.append("niet benaderen of eerder benaderd")
        if not cfg["volgers_min"] <= int(x["volgers"]) <= cfg["volgers_max"]: f.append("aantal volgers")
        if not re.fullmatch(r"[A-Z0-9]{3,20}", code): f.append("ongeldige code")
        if code in codes: f.append("code bestaat al")
        if len(x["zag"].strip()) < 20: f.append("niets persoonlijks ingevuld bij 'zag'")
        # Per alinea een andere stap, zodat berichten niet samen van variant wisselen.
        t = "\n\n".join(v[(i // (k % 3 + 1)) % len(v)].format(naam=x["naam"].strip(), zag=x["zag"].strip(), app=cfg["app"], code=code) for k, v in enumerate(cfg["alineas"]))
        f += fouten(t, code)
        if f: print("NIET", h, "-", "; ".join(f)); continue
        al.add(h); codes.add(code); ok += 1
        rows.append(dict.fromkeys(KOL, "") | dict(nr=i + 1, handle=h, naam=x["naam"].strip(), volgers=x["volgers"], code=code, bericht=t, status="voorstel", afspraak=cfg["afspraak"]))
    schrijf(); print(f"{ok} toegevoegd als voorstel, {len(nieuw) - ok} geweigerd")
elif doe == "akkoord":
    if not cfg["akkoord_eigenaar"]: sys.exit("STOP: vul eerst akkoord_eigenaar in app.json in (datum en wat de gebruiker goedkeurde).")
    wie = None if a[0] == "alle" else {norm(h) for h in a[0].split(",")}; n = 0
    for x in rows:
        if x["status"] == "voorstel" and (wie is None or norm(x["handle"]) in wie): x["status"] = "akkoord"; n += 1
    schrijf(); print(n, "op akkoord")
elif doe == "volgende":
    if os.path.exists(pad("STOP.txt")): sys.exit("STOP: STOP.txt bestaat. Eerst de gebruiker laten beslissen.")
    if not cfg["akkoord_eigenaar"]: sys.exit("STOP: geen akkoord van de eigenaar in app.json.")
    al = sum(bool(x["verstuurd_op"]) and dag(datetime.datetime.strptime(x["verstuurd_op"], "%Y-%m-%d %H:%M")) == dag(nu) for x in rows)
    n = max(0, min(int(a[0]) if a else cfg["per_ronde"], cfg["per_ronde"], cfg["per_dag"] - al)); skip = overslaan()
    uit = [x for x in rows if x["status"] == "akkoord" and norm(x["handle"]) not in skip][:n]
    print(json.dumps({"account": cfg["account"], "vandaag_al": al, "berichten": [{"handle": x["handle"], "naam": x["naam"], "alineas": x["bericht"].replace("\r", "").split("\n\n")} for x in uit]}, ensure_ascii=False, indent=1))
elif doe == "stand":
    print(cfg["app"], dict(collections.Counter(x["status"] for x in rows)))
    v = sum(x["status"] == "verstuurd" for x in rows); an = collections.Counter(x["antwoord"] for x in rows if x["antwoord"])
    print(f"antwoorden: {sum(an.values())} van {v}", dict(an))
elif doe in ("klaar", "mislukt", "antwoord"):
    x = zoek(a[0])
    if doe == "antwoord":
        if x["status"] != "verstuurd" or a[1] not in ("ja", "nee", "vraag", "kijkt"): sys.exit("alleen na versturen, met ja|nee|vraag|kijkt")
        x["antwoord"] = a[1]; x["opmerking"] = " ".join(a[2:]) or x["opmerking"]
        if a[1] == "nee" and norm(x["handle"]) not in namen(pad("niet-benaderen.txt")):
            with open(pad("niet-benaderen.txt"), "a", encoding="utf-8") as f: f.write("\n" + x["handle"] + "\n")
    else:
        if x["status"] != "akkoord": sys.exit("status is al " + x["status"])
        if doe == "klaar": x["status"], x["verstuurd_op"], x["gevolgd"] = "verstuurd", nu.strftime("%Y-%m-%d %H:%M"), a[1] if len(a) > 1 else "nee"
        else: x["status"], x["opmerking"] = "mislukt", " ".join(a[1:])
    schrijf(); print("ok", x["handle"], x["status"], x["antwoord"])
else: sys.exit("onbekende opdracht: " + doe)
