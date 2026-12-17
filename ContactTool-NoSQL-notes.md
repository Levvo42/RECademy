# ContactTool: MongoDB demo and NoSQL notes

Working notes for Part 2 (NoSQL) of the SQL/NoSQL handbook. They record the MongoDB alternative that was considered and dropped, the demo database, every demo query with what it shows, and the trade-offs of NoSQL and a SQL + NoSQL mix. Use them as source material for the presentation. The slide text still has to be written in your own words (see the assignment's AI rules).

Last updated: 17 December 2026.

---

## 1. Context

- ContactTool is a single-user app for tracking job and internship contacts, companies, applications and interactions.
- **Decision:** relational database (SQL Server for v1, SQLite for the planned phone app). See the architecture whiteboard, sections 1–6.
- **MongoDB was the main alternative and was dropped.** The demo database exists to show *why*: what MongoDB does well and what it does not guarantee.
- The document model is drawn on the whiteboard, section 7.
- **Presentation format (approved by the teacher):** the NoSQL demo is shown as screenshots in PowerPoint, side by side with the SQL equivalent. The SQL schema and queries are still run live.

---

## 2. Environment

| Item | Value |
|---|---|
| MongoDB | Docker container `mongodb`, image `mongo:8`, port 27017 |
| GUI | MongoDB Compass, connection `localhost:27017` |
| Shell | Compass: `...` menu on the connection → **Open MongoDB shell** |
| Database | `ContactTool_RECademy` (check spelling; names are case-sensitive) |

Useful Docker commands:

```powershell
docker start mongodb                              # start the container
docker update --restart unless-stopped mongodb    # start it automatically with Docker
docker logs --tail 50 mongodb                     # check for errors
```

Variables such as `norrskenId` only exist while the shell tab is open. After reconnecting, look them up again:

```js
const norrskenId = db.companies.findOne({ orgNumber: "556123-4567" })._id
const annaId = db.contacts.findOne({ lastName: "Berg" })._id
```

---

## 3. Document model (summary)

14 SQL tables become 5 collections:

| Collection | Contents | Relational tables it replaces |
|---|---|---|
| `users` | One document: profile, login, embedded addresses and skills | Users, UserAddresses, UserSkills |
| `contacts` | Person data, embedded `categories`, `skills` and `employment` (with a **copied** `companyName`) | Contacts, ContactCategories, Categories, ContactSkills, Skills, CompanyContacts |
| `companies` | Company data, `industry` as text, embedded `addresses` | Companies, CompanyAddresses, Addresses, Industries |
| `applications` | Job/internship application, `companyId` reference + copied `companyName` | Applications |
| `interactions` | Own collection because it grows without limit. Optional references, `details` object whose shape depends on `type` | Interactions |

Design rules applied:
- **Embed** what is read together and stays small (categories, skills, addresses, employment).
- **Reference** what grows without limit or is shared (interactions, companies).
- `companyName` is copied into contacts and applications to avoid a lookup when showing a contact. A copy needs an update strategy; this is the weakness the demo exposes.

What the database **no longer guarantees** compared with SQL:
- that a `companyId` points to a company that exists (no foreign keys);
- that a copied `companyName` matches the company's real name;
- the cross-entity rule "an application needs a company".

---

## 4. Building the demo database

Run in the Compass MongoDB shell, in order.

### 4.1 Select the database

```js
use ContactTool_RECademy
```

### 4.2 Collections with validation

`$jsonSchema` is MongoDB's version of column types and NOT NULL.

```js
db.createCollection("contacts", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["firstName", "isActive"],
    properties: {
      firstName:  { bsonType: "string" },
      lastName:   { bsonType: "string" },
      isActive:   { bsonType: "bool" },
      categories: { bsonType: "array", items: { bsonType: "string" } },
      employment: { bsonType: "array", items: {
        bsonType: "object",
        required: ["companyName"],
        properties: {
          companyId:   { bsonType: "objectId" },
          companyName: { bsonType: "string" }
        }
      }}
    }
  }}
})

db.createCollection("interactions", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["date", "type", "direction", "subject"],
    properties: {
      date:      { bsonType: "date" },
      type:      { enum: ["Application", "Email", "Call", "Meeting", "Interview", "Form"] },
      direction: { enum: ["Incoming", "Outgoing"] },
      details:   { bsonType: "object" }
    }
  }}
})
```

Presentation point: the validator can check that `companyId` **is an ObjectId**, but not that a company with that `_id` exists. That is what a foreign key does in SQL.

Simplification: `companies`, `applications` and `users` have no validator in the demo. A production model would validate every collection.

### 4.3 Indexes

```js
db.contacts.createIndex({ "employment.companyId": 1 })
db.interactions.createIndex({ contactId: 1, date: -1 })
db.interactions.createIndex({ isFollowUpDone: 1, followUpDate: 1 })
```

### 4.4 Companies, contacts, interactions

```js
const norrskenId = db.companies.insertOne({
  name: "Norrsken IT AB", orgNumber: "556123-4567", industry: "IT", isActive: true,
  addresses: [{ street: "Storgatan 1", city: "Östersund", postalCode: "83130",
                countryCode: "SE", isVisiting: true, isOfficial: true }]
}).insertedId

const annaId = db.contacts.insertOne({
  firstName: "Anna", lastName: "Berg", isActive: true, categories: ["Recruiter"],
  employment: [{ companyId: norrskenId, companyName: "Norrsken IT AB",
                 jobTitle: "Talent Acquisition", isActive: true }]
}).insertedId

db.contacts.insertMany([
  { firstName: "Erik", lastName: "Lund", isActive: true, categories: ["Developer"],
    employment: [{ companyId: norrskenId, companyName: "Norrsken IT",
                   jobTitle: "Tech Lead", isActive: true }] },
  { firstName: "Sara", lastName: "Ek", isActive: true, categories: ["Recruiter"],
    employment: [{ companyName: "norrsken it ab", jobTitle: "HR", isActive: true }] },
  { firstName: "Johan", lastName: "Ström", isActive: true, categories: ["Alumni"],
    employment: [{ companyId: new ObjectId(), companyName: "Norrsken IT AB",
                   jobTitle: "Developer", isActive: true }] }
])

db.interactions.insertMany([
  { contactId: annaId, companyId: norrskenId, date: new Date("2026-12-10T10:00:00Z"),
    type: "Interview", direction: "Outgoing", subject: "Second interview",
    notes: "Went well. **Follow up Friday.**",
    followUpDate: new Date("2026-12-19"), isFollowUpDone: false,
    details: { round: 2, format: "Video", interviewers: ["Anna Berg", "Erik Lund"] } },
  { contactId: annaId, companyId: norrskenId, date: new Date("2026-12-03T09:00:00Z"),
    type: "Call", direction: "Incoming", subject: "First call",
    notes: "Asked about start date.", isFollowUpDone: true,
    details: { durationMinutes: 15 } }
])
```

### 4.5 Users and applications

Added so the database matches the document model on the whiteboard.

```js
db.users.insertOne({
  firstName: "Kim", lastName: "Student", email: "kim@example.com",
  phone: "+46701234567", passwordHash: "(hash)",
  addresses: [{ street: "Skolgatan 2", city: "Åre", postalCode: "83013",
                countryCode: "SE", isMain: true }],
  skills: [{ name: "C#", type: "Technical", expertise: "Junior" }]
})

db.applications.insertOne({
  companyId: norrskenId, companyName: "Norrsken IT AB",
  title: ".NET developer", type: "Job", status: "Applied",
  adUrl: "https://jobs.example.com/123",
  deadline: new Date("2027-01-15")
})
```

The application also stores a copy of the company name. The rename demo (D6) has to update it as well.

---

## 5. What data exists (inventory)

### companies (1 document)

| name | orgNumber | Notes |
|---|---|---|
| Norrsken IT AB | 556123-4567 | The only real company. Its `_id` is stored in `norrskenId`. |

### contacts (4 documents)

Each contact works at "the same" company, but each one is stored differently on purpose:

| Contact | employment.companyId | employment.companyName | What it represents |
|---|---|---|---|
| Anna Berg | Norrsken's `_id` | "Norrsken IT AB" | Correct data |
| Erik Lund | Norrsken's `_id` | "Norrsken IT" | Correct link, different spelling of the copied name |
| Sara Ek | *(missing)* | "norrsken it ab" | No link at all; only a typed name |
| Johan Ström | a random new ObjectId | "Norrsken IT AB" | Link to a company that does not exist |

All four inserts are accepted.

### interactions (2 documents, 3 after D8)

| Contact | type | details shape |
|---|---|---|
| Anna Berg | Interview | `{ round, format, interviewers[] }` |
| Anna Berg | Call | `{ durationMinutes }` |
| Anna Berg | Meeting *(added in D8)* | `{ location, attendees[] }` |

### users (1 document) and applications (1 document)

One demo user (Kim Student) and one application to Norrsken IT AB.

---

## 6. Demo queries (beginner level, for screenshots)

Every query uses only `find`, `distinct`, `updateOne`/`updateMany` and `insertOne`. Each one has a line-by-line explanation, the SQL equivalent for the side-by-side slide, and the point to make.

### Reading the syntax

```js
db.contacts.find( { filter }, { projection } )
```

- `db.contacts` = the collection (the "table").
- First `{ }` = **filter**: which documents to return. `{}` means all.
- Second `{ }` = **projection**: which fields to show. `1` = show, `0` = hide. `_id` is shown unless you set `_id: 0`.
- `"employment.companyName"` = **dot notation**: look inside the `employment` array at each element's `companyName`.

---

### Part A: the company-name problem (weaknesses)

#### D1. Show every contact and their company name

```js
db.contacts.find({}, { _id: 0, firstName: 1, "employment.companyName": 1 })
```

- `{}`: no filter, all contacts.
- `{ _id: 0, firstName: 1, "employment.companyName": 1 }`: show first name and company name only.
- **Result:** four contacts, three different spellings of one company.

**SQL side:**
```sql
SELECT c.FirstName, co.CompanyName
FROM Contacts c
JOIN CompanyContacts cc ON cc.ContactId = c.Id
JOIN Companies co ON co.Id = cc.CompanyId;
```
Every row shows the same name, because it is stored once in `Companies`.

#### D2. Search for one company by name

```js
db.contacts.find({ "employment.companyName": "Norrsken IT AB" }, { _id: 0, firstName: 1 })
```

- Filter: contacts whose company name is exactly `"Norrsken IT AB"`.
- **Result:** Anna and Johan only. Erik and Sara work at the same company but are not found, because their copy is spelled differently.

**SQL side:** the same `SELECT` as D1 with `WHERE co.CompanyName = 'Norrsken IT AB'` returns all four.

**Point:** in MongoDB a typo in a copied name silently hides data from searches.

#### D3. List every spelling that exists

```js
db.contacts.distinct("employment.companyName")
```

- `distinct` returns each different value of a field once.
- **Result:** `"Norrsken IT"`, `"Norrsken IT AB"`, `"norrsken it ab"`: one real company, three names.

**SQL side:** `SELECT CompanyName FROM Companies;` returns one row.

#### D4. A contact with no link to a company

```js
db.contacts.find({ "employment.companyId": { $exists: false } }, { _id: 0, firstName: 1 })
```

- `$exists: false`: the field is missing.
- **Result:** Sara. She has a typed company name but no link to any company.

**SQL side:** `CompanyContacts.CompanyId` is `NOT NULL`, so this row cannot be inserted. Screenshot the error from:
```sql
INSERT INTO CompanyContacts (ContactId, CompanyId, IsActive) VALUES (3, NULL, 1);
```

#### D5. A link to a company that does not exist

```js
db.companies.find({}, { name: 1 })
db.contacts.find({ firstName: "Johan" }, { _id: 0, firstName: 1, "employment.companyId": 1 })
```

- First query: shows the one company and its `_id`.
- Second query: shows Johan's `companyId`. Compare the two IDs on the slide: they differ, and no company has Johan's ID.
- **Point:** MongoDB accepted a reference to nothing.

**SQL side:** the foreign key rejects it. Screenshot the error (message starts "The INSERT statement conflicted with the FOREIGN KEY constraint"):
```sql
INSERT INTO CompanyContacts (ContactId, CompanyId, IsActive) VALUES (4, 999, 1);
```

#### D6. The company changes its name

```js
db.companies.updateOne(
  { name: "Norrsken IT AB" },
  { $set: { name: "Norrsken Group AB" } }
)

db.contacts.updateMany(
  { "employment.companyName": "Norrsken IT AB" },
  { $set: { "employment.$.companyName": "Norrsken Group AB" } }
)

db.applications.updateMany(
  { companyName: "Norrsken IT AB" },
  { $set: { companyName: "Norrsken Group AB" } }
)

db.contacts.distinct("employment.companyName")
```

- `updateOne`: change one document; `updateMany`: change every matching document.
- `$set`: give a field a new value.
- `employment.$.companyName`: the `$` means "the array element that matched the filter".
- Three statements for one rename, because the name is stored in three places.
- **Result of the last line:** `"Norrsken Group AB"`, `"Norrsken IT"`, `"norrsken it ab"`. Anna and Johan were updated; Erik and Sara were missed because their spelling did not match. Johan was updated even though his link is broken, because matching by name ignores the link.

**SQL side:** one statement, and every contact and application shows the new name:
```sql
UPDATE Companies SET CompanyName = 'Norrsken Group AB' WHERE Id = 1;
```

---

### Part B: what MongoDB does well (strengths)

#### D7. A whole contact in one read

```js
db.contacts.findOne({ lastName: "Berg" })
```

- `findOne`: return the first matching document.
- **Result:** Anna with her categories and job in one document.
- **SQL side:** the same data needs joins across Contacts, CompanyContacts, Companies, ContactCategories and Categories.

#### D8. Different fields per interaction, with no schema change

```js
db.interactions.find({ type: "Interview" })

db.interactions.insertOne({
  contactId: annaId, date: new Date(), type: "Meeting", direction: "Outgoing",
  subject: "Coffee", isFollowUpDone: false,
  details: { location: "Café Hörnan", attendees: ["Anna Berg", "Johan Ström"] }
})

db.interactions.find({}, { _id: 0, type: 1, details: 1 })
```

- The Interview has `round` and `interviewers`, the Call has `durationMinutes`, the new Meeting has `location` and `attendees`. Same collection, no `ALTER TABLE`.
- **SQL side:** new fields need new columns or tables and a migration. (ContactTool solves this with Markdown notes instead; see the design decisions on the whiteboard.)

---

## 7. The application-layer point (why SQL)

To keep company data correct in MongoDB, the **application** has to do three things that SQL does in the database:

| Rule | MongoDB | SQL |
|---|---|---|
| A contact must link to an existing company | Application checks before saving | Foreign key enforces it |
| A company's name exists in one place only | Application updates every copy on rename | Stored once in `Companies` |
| A link cannot be missing | Validator (if written) | `NOT NULL` on `CompanyId` |

Every rule kept in application code is a rule that can be forgotten, skipped by a script, or bypassed by someone writing directly to the database.

**Be precise on the slide:** SQL does not stop a user from misspelling a company name when the company is first created. What SQL guarantees is that the name exists **once**: every contact points to that one row, a fix in one place fixes it everywhere, and nothing can point to a company that does not exist. Picking the company from a list in the UI, instead of typing it, is good practice in both designs.

**Related ERD issue:** `Companies.OrganizationNumber` is `UNIQUE` and `NULL`. In SQL Server a UNIQUE constraint allows only **one** NULL, so a second company without an organisation number would be rejected. Use a filtered unique index instead:
```sql
CREATE UNIQUE INDEX UX_Companies_OrganizationNumber
    ON Companies (OrganizationNumber)
    WHERE OrganizationNumber IS NOT NULL;
```
(SQLite allows several NULLs in a UNIQUE column, so this differs between the two providers.)

---

## 8. Saving queries in Compass

- **My Queries** stores queries in **Compass on this computer**, not inside the database. They are not shared with the group automatically.
- To save a find query: open a collection → **Documents** tab → type the filter in the query bar → save it from the query bar's options.
- To save an aggregation: **Aggregations** tab → paste the pipeline → **Save**.
- Queries typed in the MongoDB shell tab are **not** saved to My Queries.
- To keep queries in one place for the group: put them in a `.js` file in the repository and run it in the shell with `load("path/to/file.js")`.

---

## 9. NoSQL: strengths and weaknesses for ContactTool

### Strengths

- Data that is read together is stored together: a contact is one read (D7).
- Flexible schema: documents in one collection can have different fields; no migrations for new fields (D8).
- Built to scale out: sharding spreads data and load over many servers.

### Weaknesses

- No foreign keys: references can be missing (D4) or point to nothing (D5).
- Duplicated data drifts: copies of a company name diverge (D1–D3), and renames must update every copy (D6).
- Rules across documents must live in application code (section 7).
- Validation is per document only; it cannot check other collections.
- Multi-document transactions exist but are slower and require a replica set.

### When NoSQL fits

- Self-contained data read and written as a whole (catalogs, content, user profiles, events).
- Data whose shape varies or changes often.
- Very large volumes or write rates that one server cannot handle.

### When it does not fit

- Related business data with rules across entities, such as ContactTool's contacts, companies, applications and interactions.
- Data that must always be consistent across several records.
- Small to medium data sets where one relational database is enough.

---

## 10. SQL + NoSQL mix (polyglot persistence)

### What it would look like at large scale

- SQL keeps the core business data: users and accounts, companies (master data), applications.
- MongoDB keeps the high-volume activity: interactions, sharded by `userId` so each user's timeline is read from one server.
- Each piece of data has exactly one system of record.

### Why it could be worth it

- Billions of interactions and many users exceed what one SQL server handles comfortably.
- Adding a column to a billion-row table is a heavy migration; documents accept new fields per document.

### Architectural flaws

1. **No foreign keys across the two stores.** An interaction can point to a contact deleted in SQL; cleanup jobs must find orphans.
2. **One user action becomes two writes.** Keeping them consistent needs an outbox or event pattern; the result is eventually consistent.
3. **Reporting across both** needs a separate data warehouse fed by a sync process.
4. **Double operations:** two backup routines (restored to the same point in time), monitoring, security and skill sets.
5. **GDPR:** deleting a person's data must reach both stores.

### When the extra work is justified

Only after one relational database runs out of room, and after its own scaling tools are used up: a bigger server, read replicas, partitioning and archiving.

### Real-world comparison (publicly documented by the companies)

- **Facebook:** the social graph runs on sharded MySQL behind a caching layer called TAO. Cassandra was first built at Facebook.
- **LinkedIn:** built its own distributed document store, Espresso, and created Kafka for activity data.
- Both keep relational databases at the core and have large engineering teams to run the additional systems. Verify details against the companies' engineering publications before putting them on a slide.

### Conclusion for ContactTool

One user and thousands of rows: none of the conditions above apply. A single relational database is the correct choice; the mix would add every flaw above with none of the benefits.

---

## 11. Presentation plan (Part 2)

| Requirement | Material |
|---|---|
| When and why NoSQL was created (own words) | Research and write yourselves |
| Uses, pros and cons | Section 9 |
| When NoSQL fits and when it does not | Section 9 |
| Demo of a document database | Screenshots of D1–D8, side by side with SQL |

Suggested slide order:

1. The document model (whiteboard section 7).
2. What the data looks like: Compass Documents tab for `contacts`.
3. Strengths: D7, D8.
4. The company-name problem: D1 → D2 → D3 (one company, three names).
5. Broken links: D4, D5, each next to the SQL error message.
6. Renaming: D6 (four statements) next to SQL (one statement).
7. The application-layer point (section 7 table).
8. When NoSQL or a mix makes sense (section 10), and why ContactTool uses SQL.

Screenshot tip: before each screenshot, run only that query so the shell shows one command and its result.

---

## 12. Related architecture decisions (summary)

Full table on the whiteboard, section 5.

| Decision | Chosen | Dropped |
|---|---|---|
| Data store | SQL Server, relational | MongoDB; SQL Server + MongoDB |
| Interaction details | Notes as Markdown text (`nvarchar(max)` / `TEXT`) | JSON column; subtype tables; .md files; binary blob |
| UI framework | Blazor Web App (v1), MAUI Blazor Hybrid (v2) | Razor Pages; separate Web API |
| Scope | Single user | Multi-user hosted service |
| Data ownership | Users table for profile and login; no UserId on Interactions | UserId on Interactions; UserId on all root tables |
| Platform | SQL Server (v1, assignment), SQLite on the phone (v2) | SQL Server everywhere |
| Files | Folder on server or device; DB stores the path | Files in the DB; cloud blob storage |
| Deployment (optional) | Docker + Tailscale for self-hosting | — |

Open ERD changes:
- Remove `UserId` from Interactions.
- Change `Notes` to `nvarchar(max)`.
- Replace the UNIQUE constraint on `Companies.OrganizationNumber` with a filtered unique index (section 7).
