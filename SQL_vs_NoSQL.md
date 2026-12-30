# SQL vs NoSQL

> **OBS**, det är lite ostrukturerar och behöver skrivas om lite.
> Tänker att det kanske går att göra när vi sätter ihop presentationen och manus så vi vet hur mycket av texten vi behöver.

---

## Del 2 – NoSQL

### Uppgift

- Skriv i egna ord när och varför NoSQL skapades.
- Beskriv användningsområden för NoSQL inklusive för/nackdelar.
- När passar NoSQL? När passar den inte?

> **OBS:** NoSQL Databasen behöver endast redovisas under presentationen.
> Den behöver inte laddas upp till portalen

### Live Demo

Ni visar och förklarar en Document NoSQL Databas för kunden.

**Visitkortsexempel** – jämför att exempelvis scanna in ett visitkort och stoppa in det i en JSON, vs. Att göra det i en SQL-query.

---

### Skriv i egna ord när och varför NoSQL skapades

NoSQL skapades under 90-talet, 98 som en light-version. Då användes begreppet NoSQL för första gången om en databas. Det tog fart under 2000-talet då stora företag som Google och Amazon utvecklade större databaser som hanterade väldigt stora mängder.

2009 var då begreppet på riktigt etablerades i allmänhet.

NoSQL är inte EN typ av databas, utan allt som är icke-relationsdatabaser.

#### Varför?

**Den stora mängden data**

En traditionell SQL är mer låst i hur stor den kan bli. Under internets framväxt krävdes stora datamängder när företag som Facebook, Amazon och Google växte fram som hanterade väldiga mängder data. Det kunde också bli kostsamt och svårare att skala upp traditionella SQL-databaser.

**Snabbare skalning**

NoSQL togs fram för att kunna fördela data över flera servrar på ett enklare sätt. Det här kallar man horisontell skalning.

**Mer flexibel datastruktur**

SQL är mer fyrkantigt och använder tabeller med förutbestämda kolumner. NoSQL kan lagra olika poster i olika fält, i t ex en JSON-fil. I dokumentdatabaser kan man då alltså ha olika innehåll och struktur, med olika entiteter och datatyper.

**För att hantera ostrukturerad data**

Ett bra sätt att hantera information som inte naturligt passar in i tabeller och kolumner.

Exempel på detta är sociala medier, loggar och produktionformation som alla kan ha varierande datastrukturer. Med NoSQL är det därför passande när man inte har en lika tydlig ram att förhålla sig till.

**För att kunna jobba med ads** – "Modern capitalism baby"

---

### Beskriv användningsområden för NoSQL inklusive för/nackdelar

NoSQL – används främst vid stora mängder data och när man behöver ha en flexibel datastruktur. När det är många samtidiga användare är det också en fördel.

Exempelvis på några områden är sociala medier, webbshoppar, IoT, realtidsapplikationer, rekommendationssystem.

- **Sociala medier:** I sociala medier som instagram och facebook används det för att hantera stora mängder inlägg, kommentarer och användardata.
- **Webbshoppar:** Webbshoppar använder produktkataloger som har olika egenskaper och egna fält/entiteter.
- **Realtidsapplikationer:** Realtidsapplikationer som t ex chattar och onlinespel använder det för att få snabb åtkomst till data.
- **IoT:** Iot:er som smarta hem och sensorer använder det för att hantera stora mängder data från de olika uppkopplade enheterna.
- **Rekommendationssystem:** Rekommendationssystem som till exempel produktrekommendationer kan genom grafdatabaser behandla avancerade relationer mellan produkter och användare.

---

### När passar NoSQL? När passar den inte?

NoSQL passar inte när man behöver en mer strikt struktur på sin data.

Då är SQL mer passande. Exempelvis ett ekonomisystem, där det är viktigt att informationen är konsekvent och korrekt strukturerad. Där är det också viktigt med relationerna mellan transaktioner, användare, saldo etc.

> (En kvart per grupp ca för redovisning)

---

## Del 1 – SQL

### Uppgift

- Skriv i egna ord när och varför SQL skapades.
- Beskriv användningsområden för SQL inklusive för/nackdelar.
- Beskriv skillnaden och användningsområden mellan en transaktionsdatabas och En Star Schema databas

---

### 1. När och varför skapades SQL?

SQL (Structured Query Language) började utvecklas på 1970-talet av IBM. Språket skapades för att göra det enklare att lagra, hantera och söka information i relationsdatabaser.

SQL byggde på den relationsmodell som Edgar F. Codd presenterade 1970. IBM utvecklade sedan ett språk som först kallades SEQUEL, vilket senare blev SQL.

År 1986 blev SQL en officiell ANSI-standard.

#### Varför skapades SQL?

- För att kunna lagra och organisera stora mängder data.
- För att enkelt kunna söka, lägga till, ändra och ta bort information.
- För att hantera relationer mellan olika tabeller.
- För att minska behovet av komplicerad programmering vid databashantering.

**Sammanfattning:** SQL skapades på 1970-talet för att göra det enklare och effektivare att arbeta med strukturerad data i relationsdatabaser.

---

### 2. Beskriv användningsområden för SQL inklusive fördelar och nackdelar

SQL används framför allt för att hantera strukturerad information i relationsdatabaser.

#### Användningsområden

- **Banker:** Hantera konton, transaktioner och kunduppgifter.
- **Webbutiker:** Lagra produkter, kunder och beställningar.
- **Sjukvård:** Hantera patientuppgifter och bokningar.
- **Företag:** Hantera personal, löner och ekonomiska uppgifter.
- **Statistik och analys:** Sammanställa information och skapa rapporter.

Exempel på databashanterare som använder SQL är Microsoft SQL Server, MySQL och PostgreSQL.

#### Fördelar

- ✅ **Strukturerad data:** Informationen organiseras tydligt i tabeller med rader och kolumner.
- ✅ **Relationer:** Tabeller kan kopplas samman med primärnycklar (primary keys) och främmande nycklar(foreign keys.
- ✅ **Datasäkerhet:** SQL-databaser kan använda behörigheter för att skydda information.
- ✅ **Dataintegritet:** Regler och begränsningar hjälper till att säkerställa att informationen är korrekt.
- ✅ **Transaktioner:** Stöd för ACID gör att exempelvis banköverföringar kan genomföras på ett tillförlitligt sätt.

#### Nackdelar

- ❌ **Mindre flexibel struktur:** Databaser har ofta ett förutbestämt schema, vilket kan göra förändringar mer komplicerade.
- ❌ **Komplexa relationer:** Många tabeller och JOIN-operationer kan göra frågor svårare att skriva och optimera.
- ❌ **Skalbarhet:** Att fördela en relationsdatabas över många servrar kan vara komplicerat.
- ❌ **Ostrukturerad data:** SQL-databaser är vanligtvis mindre lämpliga för exempelvis stora mängder bilder, videor och dokument.

#### Sammanfattning

SQL passar särskilt bra när informationen är strukturerad och det är viktigt att den är korrekt och konsekvent.

Exempelvis inom bankväsendet, där det är avgörande att transaktioner genomförs korrekt.

---

### 3. Beskriv skillnaden och användningsområden mellan en transaktionsdatabas och en Star Schema-databas

Båda används för att lagra information, men de har olika syften.

#### Transaktionsdatabas (OLTP)

En transaktionsdatabas används för att hantera dagliga händelser och förändringar i realtid.

Den är optimerad för att snabbt kunna lägga till, ändra och ta bort information.

**Exempel: En webbutik**

När en kund köper en produkt behöver databasen:

1. Registrera kunden.
2. Skapa en beställning.
3. Registrera vilka produkter som köpts.
4. Uppdatera lagersaldot.

Allt detta hanteras av en transaktionsdatabas.

**Egenskaper**

- Hanterar många små transaktioner.
- Informationen uppdateras ofta.
- Har vanligtvis normaliserade tabeller för att minska redundans.
- Prioriterar snabbhet, korrekthet och dataintegritet.

**Användningsområden:** Banker, webbutiker, bokningssystem och kassasystem.

#### Star Schema (stjärnschema)

Star Schema är en databasmodell som framför allt används inom dataanalys och rapportering (OLAP).

Till skillnad från en transaktionsdatabas är den främst optimerad för att läsa och analysera stora mängder information.

Den består av två typer av tabeller:

**1. Faktatabell**

- Innehåller mätbara värden, exempelvis försäljningsbelopp, antal sålda produkter och priser.
- Ligger i mitten av modellen.

**2. Dimensionstabeller**

- Innehåller beskrivande information, exempelvis kunder, produkter, datum och butiker.
- Kopplas till faktatabellen.

**Exempel: En webbutik**

Företaget vill analysera:

- Vilken produkt säljer bäst?
- Vilken månad har högst försäljning?
- Vilken butik säljer mest?
- Hur har försäljningen förändrats över tid?

Då passar ett Star Schema bra.

**Egenskaper**

- Optimerat för analys och rapportering.
- Består av fakta- och dimensionstabeller.
- Gör det enklare att sammanställa stora datamängder.
- Används ofta i datalager och tillsammans med exempelvis Power BI.

#### Viktigaste skillnaderna

| Egenskap | Transaktionsdatabas (OLTP) | Star Schema (OLAP) |
|---|---|---|
| Syfte | Hantera dagliga transaktioner | Analysera information |
| Data | Aktuell och ofta uppdaterad | Ofta historisk |
| Struktur | Vanligtvis normaliserad | Faktatabell och dimensionstabeller |
| Optimerad för | INSERT, UPDATE, DELETE | SELECT, JOIN, GROUP BY |
| Användning | Registrera köp | Analysera försäljning |
| Exempel | Kassasystem | Power BI-rapporter |

#### Kan de användas tillsammans?

Ja! Det är väldigt vanligt.

Vi tar en webbutik som exempel:

1. Kunden köper en produkt.
2. Köpet registreras i transaktionsdatabasen.
3. Informationen kopieras och bearbetas till ett datalager med Star Schema.
4. Företaget använder Power BI för att analysera försäljningen.

På så sätt kan företaget både hantera sina dagliga affärer och analysera resultaten utan att tunga analysfrågor belastar det dagliga systemet.

#### Sammanfattning

- **Transaktionsdatabas (OLTP):** Används för att registrera och hantera information som förändras löpande, exempelvis köp och banköverföringar.
- **Star Schema (OLAP):** Används för att organisera information så att det blir enkelt och effektivt att analysera exempelvis försäljning och statistik.

**Enkelt uttryckt:**

- **OLTP** = Vad händer just nu?
- **Star Schema/OLAP** = Vad har hänt och vad kan vi lära oss av det?

En viktig skillnad är att OLTP och OLAP beskriver olika typer av arbetsbelastningar, medan Star Schema är en databasmodell som ofta används för OLAP.

---

## Kort: Presentationsöversikt – SQL och databaser

### Slide 1: När och varför skapades SQL?

- SQL började utvecklas på 1970-talet av IBM.
- Skapades för att enkelt kunna lagra, söka och hantera data.
- Blev en officiell standard 1986.
- Används främst i relationsdatabaser.

### Slide 2: SQL – användningsområden

SQL används för att hantera strukturerad information.

**Exempel:**

- **Banker:** Konton och transaktioner.
- **Webbutiker:** Kunder, produkter och beställningar.
- **Företag:** Personal och ekonomi.

**Fördelar:**

- Bra struktur med tabeller och relationer.
- Säker och tillförlitlig data.
- Enkelt att söka och sammanställa information.

**Nackdelar:**

- Mindre flexibel när datastrukturen förändras.
- Kan bli komplicerad med många tabeller.
- Kan vara svårare att skala upp över flera servrar.

### Slide 3: Transaktionsdatabas (OLTP)

Används för att hantera dagliga händelser och transaktioner.

**Exempel:**

- Registrera ett köp i en webbutik.
- Genomföra en banköverföring.
- Uppdatera ett lagersaldo.

**Egenskaper:**

- Snabb på att lägga till och ändra data.
- Informationen uppdateras ofta.
- Viktigt att informationen är korrekt.

### Slide 4: Star Schema (OLAP)

Används främst för statistik, analys och rapportering.

**Exempel:**

- Vilken produkt säljer bäst?
- Vilken månad säljer vi mest?
- Hur har försäljningen förändrats?

**Egenskaper:**

- Består av en faktatabell och dimensionstabeller.
- Bra för att analysera stora mängder data.
- Används ofta tillsammans med Power BI.

### Slide 5: Skillnader och sammanfattning

| Transaktionsdatabas | Star Schema |
|---|---|
| Hanterar dagliga händelser | Analyserar information |
| Data uppdateras ofta | Ofta historisk data |
| Registrerar köp | Analyserar försäljning |
| Fokus på snabbhet och korrekthet | Fokus på statistik och rapporter |

**Enkelt att komma ihåg**

- **SQL:** Språket vi använder för att hantera data.
- **OLTP:** Vad händer just nu?
- **Star Schema:** Vad har hänt och vad kan vi lära oss?

> **Obs!** Star Schema är en databasmodell som ofta används för OLAP, inte en egen databastyp.

**Upplägg:** Fem korta slides med enkla förklaringar och konkreta exempel. Det gör presentationen lätt att följa och ger dig utrymme att förklara med egna ord.
