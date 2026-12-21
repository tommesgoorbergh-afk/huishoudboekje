# Ons Huishoudboekje – handleiding

Een eenvoudig huishoudboekje voor twee personen. Ieder heeft een **eigen account**,
maar jullie zien samen alle cijfers van het huishouden.

## Wat zit er in deze map?

| Bestand | Wat is het? |
|---|---|
| `index.html` | De app zelf. Openen in je browser (dubbelklikken). |
| `supabase/schema.sql` | Het script dat de database klaarzet in Supabase. |
| `LEESMIJ.md` | Deze handleiding. |

## Stap 0 – Eerst proberen (zonder Supabase)

Open `index.html` door erop te dubbelklikken. De app start in **demo-modus**, met
voorbeeldgegevens. Bovenaan kun je wisselen tussen "Partner A" en "Partner B" om
te zien hoe het werkt voor jullie allebei. Niets wordt verstuurd; alles blijft in je browser.

## Stap 1 – Een Supabase-project maken

1. Ga naar **supabase.com** en maak een gratis account.
2. Klik op **New project**. Kies een naam (bijv. `huishoudboekje`), een sterk
   database-wachtwoord (bewaar het goed) en regio **Europe (Frankfurt)** of een andere regio in Europa.
3. Wacht ongeveer 2 minuten tot het project klaar is.

## Stap 2 – De database klaarzetten

1. Klik in Supabase links op **SQL Editor**.
2. Klik op **New query**.
3. Open `supabase/schema.sql` (versie 2) (bijv. met Kladblok), selecteer alles (Ctrl+A), kopieer (Ctrl+C)
   en plak het in de SQL Editor (Ctrl+V).
4. Klik op **Run** (rechtsonder). Je ziet "Success". Klaar!

## Stap 3 – Inloggen makkelijker maken (aanbevolen)

Standaard stuurt Supabase een bevestigingsmail bij een nieuw account. Dat werkt, maar
voor jullie tweeën is het makkelijker om dit uit te zetten:

1. **Authentication** → **Sign In / Providers** → **Email**.
2. Zet **Confirm email** uit en klik **Save**.

(Laat je dit aan, dan moet je na het aanmaken van je account eerst op de link in de mail klikken.)

## Stap 4 – De app koppelen aan Supabase

1. In Supabase: klik op **Project Settings** (tandwiel) → **API** (of **Data API / API Keys**).
2. Kopieer de **Project URL** (begint met `https://` en eindigt op `.supabase.co`).
3. Kopieer de **anon public** key (of **publishable key**). ⚠️ Gebruik **nooit** de
   `service_role` / `secret` key – die is geheim.
4. Open `index.html` met Kladblok (rechtermuisknop → Openen met → Kladblok).
5. Zoek bovenin dit stukje en plak jouw gegevens tussen de aanhalingstekens:

   ```js
   const CONFIG = {
     SUPABASE_URL: "https://jouwproject.supabase.co",
     SUPABASE_ANON_KEY: "eyJhbGciOi...jouw-lange-sleutel..."
   };
   ```
6. Opslaan en `index.html` opnieuw openen. Nu zie je een inlogscherm.

## Stap 5 – Accounts maken

**Persoon 1:**
1. Vul e-mail + wachtwoord in → **Nieuw account maken**.
2. Kies **Nieuw huishouden maken**, vul je voornaam in → **Aanmaken**.
3. Ga naar **Instellingen** en geef de **uitnodigingscode** (6 tekens) aan je partner.

**Persoon 2:**
1. Open dezelfde `index.html` (stuur het bestand bijvoorbeeld via mail of WhatsApp).
2. Maak een eigen account → kies **Meedoen met je partner** → vul de code in.

Nu zien jullie allebei hetzelfde huishouden. 🎉

## Hoe gebruik je de app?

Bovenaan kies je de **maand** (‹ ›). Alles wat je ziet hoort bij die maand.

| Tabblad | Wat doe je daar? |
|---|---|
| 🏠 **Overzicht** | In één zin: wat kwam er binnen, wat ging eruit, wat is gespaard en wat is er vrij over. Eén gekleurde balk laat zien *waar het geld heen ging*, daaronder per groep (Wonen, Vaste lasten, Dagelijks, Vervoer, Vrije tijd). Ook: wie wie moet terugbetalen, jullie vermogen en de 3 belangrijkste tips. |
| ➕ **Invoeren** | Een losse uitgave, inkomst of spaarstorting toevoegen. Vink **🔁 Dit komt vaker terug** aan, dan wordt het een vaste post. |
| 🔁 **Vaste posten** | Salaris, huur/hypotheek, energie, verzekeringen, abonnementen en vast sparen. Eén keer invoeren, daarna **lopen ze elke maand automatisch door**. Kan ook per kwartaal, half jaar of jaar. Verandert een bedrag? Klik op *Wijzig*: eerdere maanden houden het oude bedrag. Opgezegd? Klik op *Stop*. |
| 💰 **Sparen & huis** | Spaar- en beleggingsrekeningen met **vast spaarbedrag per maand**, spaardoel en rendement. Plus de hypotheek: restschuld, hoeveel al is afgelost, rente/aflossing per maand en per jaar, en een grafiek tot het einde van de looptijd. |
| 📋 **Alle posten** | Alles van de maand terugzoeken en exporteren naar Excel. Een vaste post die deze ene maand anders is (bijv. een hogere energierekening)? Klik op *Aanpassen* of *Overslaan*. |
| 💡 **Advies** | Automatische tips: tekort, spaarquote, over budget, stijgende kosten, buffer, spaardoelen, rentevaste periode, hypotheekrente voor de belastingaangifte. Algemene tips, geen professioneel advies. |
| ⚙️ **Instellingen** | Uitnodigingscode, namen, 50/50 of naar inkomen verdelen, categorieën en budgetten. |

### Bonnetjes en facturen inlezen

Klik bovenaan op **Bon scannen** (of sleep een foto/PDF naar het vak bij *Invoeren*).
De app leest de **winkel, het bedrag en de datum** en kiest zelf een categorie
(bijv. Albert Heijn → Boodschappen). Jij controleert het en klikt op **Opslaan**.

- 🔒 De foto of PDF wordt **alleen in je eigen browser** gelezen. Hij wordt nergens naartoe
  gestuurd en **direct daarna verwijderd**. Alleen de bedragen die jij opslaat worden bewaard.
- De eerste keer duurt het lezen wat langer: dan wordt de leessoftware (een paar MB) geladen.
  Daarvoor is internet nodig.
- Tip voor een goede scan: foto recht van boven, goed licht, hele bon in beeld.
- Herkent de app een winkel niet? Kies de categorie zelf. De volgende keer onthoudt de app
  die keuze voor dezelfde winkel.

### Hoe werkt het vaste spaarbedrag?

Bij 💰 Sparen & huis → *Rekening toevoegen* (of *Wijzig* bij een bestaande rekening) vul je
**Vast spaarbedrag per maand** in. Dat bedrag telt elke maand automatisch mee als "gespaard"
in het overzicht en wordt bij de stand van de rekening opgeteld. Af en toe controleer je de
echte stand in je bank-app via **Stand bijwerken**.

### Het aflossingsplan van de hypotheek

1. Voeg bij 💰 Sparen & huis → *Hypotheek toevoegen* je leningdeel toe (bedrag, rente, startdatum,
   looptijd). De app rekent meteen een schema uit. Heb je meerdere leningdelen? Voeg ze los toe.
2. Wil je het **exacte** schema van de bank? Open bij het leningdeel **📄 Aflossingsplan importeren**
   en kies de **PDF van de bank**. De app leest de tabel, jij controleert de eerste regel en klikt
   op *Schema vervangen*. Lukt het niet goed? Stuur mij de PDF, dan kijk ik mee.

## Veiligheid

- In de database staat **Row Level Security** aan: iemand ziet alleen de gegevens van zijn
  of haar eigen huishouden. Dit is getest.
- De "anon"-sleutel in `index.html` mag openbaar zijn; de beveiliging zit in de database.
- Kies een sterk wachtwoord.

## Later: op je telefoon gebruiken

Wil je de app op je telefoon openen via een internetadres? Dan kun je `index.html`
gratis online zetten, bijvoorbeeld via **Netlify Drop** (app.netlify.com/drop: map
erin slepen) of **GitHub Pages**. Vraag gerust om hulp bij deze stap.

## Partner kan niet meedoen? (overstappen)
Heeft je partner per ongeluk op **Aanmaken** getikt in plaats van op **Meedoen**? Dan heeft die een eigen, leeg huishouden.
Oplossing: je partner gaat in de app naar **Instellingen → "Toch meedoen met je partner?"** en vult daar jouw code in.

Eenmalig nodig: voer het bestand `supabase/update-overstappen.sql` uit in Supabase (**SQL Editor → New query → plakken → Run**).

## Gezamenlijke rekening & eigen rekeningen
Jullie hebben ieder een eigen rekening (waar het salaris op komt) en samen een gezamenlijke rekening waar de meeste kosten vanaf gaan.

- **Inleg**: geld dat je van je eigen rekening naar de gezamenlijke rekening overmaakt. Zet het als **Vaste inleg** bij 🔁 Vaste posten, dan loopt het elke maand door. Inleg telt niet als uitgave.
- **Betaald van**: bij elke uitgave kies je 🏦 Gezamenlijke rekening of 👤 Eigen rekening. Wat je van je eigen rekening betaalt, wordt niet verrekend.
- **Saldo**: vul bij ⚙️ Instellingen één keer het saldo van de gezamenlijke rekening op een datum in. Daarna rekent de app het saldo zelf bij.
- Het **Overzicht** toont de kaart *Gezamenlijke rekening* (inleg, uitgaven, saldo) en *Eigen rekeningen* (inkomen − inleg − eigen uitgaven = over).

Eenmalig nodig: voer `supabase/update-gezamenlijke-rekening.sql` uit in Supabase (**SQL Editor → New query → plakken → Run**).

## Wachtwoord vergeten
Tik op het inlogscherm op **Wachtwoord vergeten?** (vul eerst je e-mailadres in). Je krijgt een mail met een link; daarmee kies je een nieuw wachtwoord. Ingelogd kun je je wachtwoord ook wijzigen bij ⚙️ Instellingen.

Eenmalig nodig in Supabase: **Authentication → URL Configuration** → zet **Site URL** op `https://tommesgoorbergh-afk.github.io/huishoudboekje/` en voeg hetzelfde adres toe bij **Redirect URLs**.
