# 🍺 Ølrating

**Fasit ølguide** – en enkel nettside for å rangere og anmelde øl.

Siden ligger ute på **[olrating.no](https://olrating.no)**.

## Ølrating?

Ølrating er en personlig ølguide der hver øl får en score fra 1 til 10, en kort anmeldelse og et bilde. Besøkende kan bla gjennom alle øl, søke og sortere, og hvem som helst kan opprette en bruker og lage sin egen ølguide på «Rediger guide»-siden.

## Funksjoner

### Forsiden (`index.html`)
- Viser alle øl som kort med bilde, navn, bryggeri, type, alkoholprosent og score
- Score vises både som tall (f.eks. `8.3/10`) og som stjerner (`★★★★☆`)
- **Søk** på navn, bryggeri eller øltype
- **Sortering** etter høyeste score, laveste score, navn (A–Å) eller nyeste først
- **Filtrering** på øltype – listen fylles automatisk med typene som finnes i databasen
- Klikk på et kort for å åpne en popup med full anmeldelse, land og større bilde
- Klikk på bildet for å se det i fullskjerm
- Tilpasset både mobil og PC

### «Rediger guide» (`admin.html`)
- Innlogging med e-post og passord
- **Opprett bruker** direkte på nettsiden, med eget navn på ølguiden (lenke fra forsiden: `admin.html?mode=signup`)
- Legg til ny øl med navn, bryggeri, type, ABV, land, score (slider) og anmeldelse
- Last opp bilde direkte fra PC-en
- Rediger eller slett eksisterende øl (bildet slettes også fra lagringen)
- Oversikt over alle øl i databasen, sortert etter score

## Teknologi

| Del | Verktøy |
| --- | --- |
| Frontend | Ren HTML, CSS og JavaScript (ingen rammeverk eller byggesteg) |
| Database | [Supabase](https://supabase.com) (PostgreSQL) |
| Innlogging | Supabase Auth |
| Bildelagring | Supabase Storage |
| Hosting | GitHub Pages med eget domene (`olrating.no`) |

Supabase-biblioteket lastes inn via CDN (`@supabase/supabase-js@2`), så det trengs ingen installasjon.

## Prosjektstruktur

```
olrating/
├── index.html   # Forsiden: viser, søker i og sorterer øl
├── admin.html   # «Rediger guide»: innlogging, legg til, rediger og slett øl
├── CNAME        # Eget domene for GitHub Pages (olrating.no)
└── README.md
```

## Datamodell

Alle øl ligger i tabellen `beers` i Supabase:

| Kolonne | Type | Beskrivelse |
| --- | --- | --- |
| `id` | id | Unik ID (settes automatisk) |
| `name` | tekst | Navnet på ølen (påkrevd) |
| `brewery` | tekst | Bryggeri |
| `type` | tekst | Øltype, f.eks. Stout eller IPA |
| `abv` | tall | Alkoholprosent |
| `country` | tekst | Land |
| `score` | tall | Score fra 1 til 10 |
| `review` | tekst | Anmeldelse |
| `image_url` | tekst | Offentlig lenke til bildet |
| `created_at` | tidspunkt | Når ølen ble lagt til (settes automatisk) |

Bildene lastes opp i Storage-bøtten `beer-images`.

## Kjøre lokalt

Siden er statisk, så det holder å servere mappen med en enkel webserver:

```bash
git clone https://github.com/snorrebjortuft/olrating.git
cd olrating
python3 -m http.server 8000
```

Åpne deretter [http://localhost:8000](http://localhost:8000) i nettleseren. Siden kobler seg til den samme Supabase-databasen som nettsiden bruker.

## Publisering

Endringer som merges til `main` publiseres automatisk til [olrating.no](https://olrating.no) via GitHub Pages.

## Videre arbeid

Planlagte forbedringer følges opp i [Issues](https://github.com/snorrebjortuft/olrating/issues), blant annet:

- Kommentarfelt
- Tidspunkt for smaking
- Søk på «Rediger guide»-siden
- Visning av antall øl
- Støtte for flere brukere

## Laget av

Snorre Bjørtuft
