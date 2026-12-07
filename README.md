# MDO Dartstoernooi

Webpagina voor het meerdaagse darttoernooi. Op de pagina staan het wedstrijdschema, het bracket, de stand, statistieken, de spelregels en een dartcounter. Iedereen met de link kijkt live mee, zonder account. Scorers en de organisator loggen in op de pagina zelf.

De pagina is één bestand (`index.html`). De uitslagen worden opgeslagen in een gratis [Supabase](https://supabase.com)-database.

## Wat je nodig hebt

- Een gratis Supabase-account
- Een git-repository met webhosting, bijvoorbeeld GitHub met GitHub Pages. Op het gratis GitHub-abonnement moet de repository daarvoor **openbaar** zijn.

Reken op ongeveer 15 minuten.

## 1. Supabase-project aanmaken

1. Log in op supabase.com en maak een **nieuw project** aan. Kies een regio in Europa, bijvoorbeeld Frankfurt.
2. Wacht tot het project klaar is.

## 2. Database aanmaken

1. Open `supabase.sql` en vervang `organisator@voorbeeld.nl` (3 keer) door het e-mailadres dat je voor het organisator-account wilt gebruiken.
2. Ga in Supabase naar **SQL Editor** → **New query**, plak de inhoud van `supabase.sql` en klik op **Run**.

## 3. Accounts aanmaken

Ga naar **Authentication** → **Users** → **Add user** → **Create new user** en maak twee accounts aan. Zet bij allebei **Auto Confirm User** aan.

| Account | E-mailadres | Wachtwoord |
|---|---|---|
| Organisator | hetzelfde adres als in stap 2 | bijvoorbeeld `pieterspoor` (liever iets sterkers) |
| Scorer | een tweede adres, bijvoorbeeld `jouwnaam+scorer@…` | een wachtwoord dat je met de scheidsrechters deelt |

Het e-mailadres van de scorer hoeft niet te bestaan. Er wordt geen mail naartoe gestuurd.

**Belangrijk:** zet daarna onder **Authentication** → **Sign In / Providers** de optie **Allow new users to sign up** **uit**. Anders kan iedereen zelf een account aanmaken en uitslagen wijzigen.

## 4. Gegevens in de pagina zetten

Ga in Supabase naar **Project Settings** → **API** (of **API Keys**) en kopieer:

- de **Project URL**
- de **publishable key** (bij oudere projecten heet die de **anon** key)

Open `index.html`. Bijna bovenaan staat dit blok. Vul het in:

```js
window.MDO_CONFIG={
  supabaseUrl:'https://jouwproject.supabase.co',
  supabaseAnonKey:'sb_publishable_…',
  organizerEmail:'organisator@voorbeeld.nl',
  scorerEmail:'jouwnaam+scorer@voorbeeld.nl',
  lockHash:''
};
```

De publishable/anon key mag openbaar in je repository staan. De database is beveiligd met de regels uit `supabase.sql` en met de uitgeschakelde aanmelding. Zet **nooit** de `service_role`- of secret key in de pagina.

## 5. Publiceren (GitHub Pages)

1. Zet `index.html` in de root van je repository en push.
2. Ga in GitHub naar **Settings** → **Pages**. Kies bij **Source** de optie **Deploy from a branch**, met branch `main` en map `/ (root)`.
3. Na een minuut staat de pagina op `https://<gebruikersnaam>.github.io/<repository>/`.

Gebruik je een andere git-host met webhosting (GitLab Pages, Netlify, Cloudflare Pages)? Dan werkt het net zo, want het is één statisch bestand.

## Gebruik tijdens het toernooi

- **Kijken:** iedereen met de link, zonder account.
- **Scoren:** klik op **Inloggen om te scoren** (rechtsboven), kies **Scorer** en vul het scorerwachtwoord in. Een tablet blijft ingelogd tot je uitlogt.
- **Beheer:** spelers invullen, de loting, de speelvorm per ronde, wedstrijden wissen en uitslagen corrigeren. Hiervoor log je in als **Organisator**.
- **Tv in de zaal:** open het tabblad **Bracket** en kies **Schermvullend (tv)**.
- **Aantal spelers en speeldagen:** stel je in bij **Beheer** (4 tot 64 spelers, 1 tot 14 speeldagen). Schema en bracket bouwen zich dan opnieuw op. Het aantal spelers kun je alleen wijzigen zolang er nog geen wedstrijden gespeeld zijn.
- **Stem:** de counter roept elke score om, op het apparaat dat scoort. Taal en eigen uitroepen (bijvoorbeeld `26 = homo`) stel je in bij **Beheer**. Met de luidsprekerknop in de counter zet je het geluid per apparaat aan of uit.

## Bijwerken naar een nieuwe versie

Vervang `index.html` en neem je eigen configuratieblok bovenaan over uit je oude bestand. Staat er een `supabase-fix.sql` bij de nieuwe versie, voer die dan één keer uit in de SQL Editor.

## Goed om te weten

- **Gratis Supabase-projecten worden gepauzeerd na een week zonder gebruik.** Open de pagina of het Supabase-dashboard een paar dagen voor het toernooi. Is het project gepauzeerd, dan zet je het in het dashboard met één klik weer aan.
- Bewaar na het toernooi een back-up: in Supabase kun je de tabellen `matches` en `settings` exporteren via **Table Editor** → **Export to CSV**.
- Laat je het blok in stap 4 leeg, dan bewaart de pagina alles alleen in de browser van dat ene apparaat.
