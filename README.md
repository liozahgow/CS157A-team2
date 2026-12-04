# Pitwall — CS157A Team 2

A web platform that helps grassroots racing teams record, organize and learn
from everything that happens at the track. See `references/` for the project
proposal and the full list of functional requirements.

**Stack:** Java 25 · Jakarta Servlet 6 / JSP · Apache Tomcat 11 · MySQL · Maven

---

## 1. Get it running (from a fresh clone)

Follow these in order. Steps 3 and 4 are the ones people usually miss.

### Prerequisites

| Tool | Version we use |
|---|---|
| JDK | 25 |
| Eclipse IDE | 2026-09, **Enterprise Java and Web Developers** edition |
| Apache Tomcat | 11.0 |
| MySQL Community Server | 26.7 (plus MySQL Workbench) |
| Git | any recent version |

The plain "Eclipse IDE for Java Developers" edition will not work — it has no
server tooling. Download the Enterprise Java and Web Developers package.

### Step 1 — Clone

```
git clone https://github.com/liozahgow/CS157A-team2.git
```

### Step 2 — Import into Eclipse

`File` → `Import...` → `Maven` → **Existing Maven Projects** → pick the cloned
folder → `Finish`.

Do **not** use `Import` → `General` → `Existing Projects into Workspace`. The
Eclipse metadata (`.classpath`, `.project`, `.settings/`) is deliberately kept
out of Git because it stores absolute paths from one person's machine.
Importing as a Maven project makes Eclipse generate your own copy.

### Step 3 — Point the project at Tomcat 11

Eclipse needs to know which server the project targets, otherwise the JSP
editor cannot find the Servlet API.

1. `Window` → `Preferences` → `Server` → `Runtime Environments` → `Add...`
2. Choose **Apache Tomcat v11.0**, browse to your Tomcat install folder, `Finish`
3. Right-click the project → `Properties` → `Targeted Runtimes` → tick
   **Apache Tomcat v11.0** → `Apply and Close`
4. Right-click the project → `Maven` → `Update Project...` → tick
   **Force Update of Snapshots/Releases** → `OK`

Check `Properties` → `Project Facets`: **Dynamic Web Module** must read **6.0**.
If it says 2.4, see the troubleshooting table below.

### Step 4 — Create your local config file

The app reads the database credentials from a file that is **not** in Git.

1. Copy `src/main/java/myConfig.example.json`
2. Rename the copy to `src/main/java/myConfig.json` (same folder)
3. Fill in your own MySQL user and password

`myConfig.json` is listed in `.gitignore`. Never remove that line and never
commit the file — it holds your real password.

### Step 5 — Build the database

Open MySQL Workbench and run, in this order:

1. `db/01_schema.sql` — creates the `pitwall` database and its tables
2. `db/02_seed.sql` — loads the shared test data

Everyone runs the same seed so we all test against identical rows. See
[db/README.md](db/README.md) for details and the naming conventions.

### Step 6 — Run it

Right-click `src/main/webapp/index.jsp` → `Run As` → `Run on Server` → pick your
Tomcat 11 → `Finish`.

The browser opens at
`http://localhost:8080/my_cs_157a_group_project/index.jsp`.

### Step 7 — Log in

| Email | Password | Role |
|---|---|---|
| manager@apex.example | manager123 | Manager |
| engineer@apex.example | engineer123 | Engineer |
| driver@apex.example | driver123 | Driver |
| admin@pitwall.example | admin123 | Admin (belongs to no team) |

Press **List all racing teams** — three rows from the `teams` table appear.
If you got that far, your environment is correct.

---

## 2. Troubleshooting

Every one of these has actually happened to us.

| Symptom | Cause and fix |
|---|---|
| `The default superclass "javax.servlet.http.HttpServlet" ... was not found` | The Dynamic Web Module facet is 2.4, which expects the old `javax` API, but Tomcat 11 uses `jakarta`. Redo Step 3; the facet must be 6.0. |
| `No suitable driver found for jdbc:mysql://...` | The JDBC driver is not registered. Tomcat initialises DriverManager before any webapp loads, so a driver in `WEB-INF/lib` is never auto-discovered. `Db.java` fixes this with `Class.forName`. If you still see it, the driver never reached `WEB-INF/lib` — run `Maven` → `Update Project`, then clean the server. |
| `Cannot find /myConfig.json on the classpath` | Step 4 not done, or the file is in the wrong folder. It belongs in `src/main/java/`, next to `myConfig.example.json`. |
| `Table 'pitwall.teams' doesn't exist` | Step 5 not done. Run `db/01_schema.sql`, then `db/02_seed.sql`. |
| `Access denied for user ... ` | Wrong MySQL user or password in `myConfig.json`. |
| The page looks unstyled, or a CSS change has no effect | Almost always the browser reusing an old stylesheet, not the server. Every page links the stylesheet through `fragments/styles.jsp`, which appends `?v=` plus the file's timestamp, so a changed file is fetched again on its own. If it still looks wrong, Tomcat is serving a stale copy: Servers view → right-click the server → `Clean...`, then `Clean Tomcat Work Directory...`, then `Start`, and hard-refresh with Ctrl+Shift+R. |
| A source change has no effect | Three different refreshes exist and they do different things. **F5** makes Eclipse re-read the disk, `Project` → `Clean...` recompiles the classes, and the server's `Clean...` re-deploys to Tomcat. After editing files outside Eclipse you need all three. |
| `cannot find symbol: MyConfig`, but only inside a JSP | A JSP cannot import a class from the default package. Every class we write lives in a `cs157a.*` package for this reason. |
| `import` inside a `<% %>` block does not compile | Scriptlet code ends up inside a method, and Java has no method-level imports. Use `<%@ page import="..." %>` at the top of the file. |

---

## 3. Project structure

```
your-project-root-dir/
├── db/                  ★ SQL scripts (DDL and DML) that WE must write ourselves.
│   ├── 01_schema.sql         ★ DDL. Feed straight into Workbench to create the database and tables.
│   ├── 02_seed.sql           ★ INSERT statements: fake rows for testing. Everyone uses the same data.
│   └── README.md             ★ How to use the files in db/ and the naming conventions.
│
├── references/          ★ Project proposal, functional requirements and the design report,
│                        plus the ER diagram (Pitwall_ERD.drawio and .png).
│
├── src/main/java/cs157a/
│   ├── util/            ★ Shared helpers. Nothing here runs a business query, though opening a
│   │                      connection is fine. MyConfig reads the JSON config, Db hands out
│   │                      connections, PasswordHasher hashes and verifies passwords.
│   ├── model/           ★ Plain Java classes that mirror one table row. "CREATE TABLE teams"
│   │                      maps to "public class Team". No SQL here, ever.
│   ├── dao/             ★ Data Access Object. THE ONLY PLACE SQL IS ALLOWED. Runs the query,
│   │                      turns each ResultSet row into a model object, returns a List.
│   ├── service/         ★ For an action that needs several statements in one transaction: owns the
│   │                      Connection and the commit/rollback, calls the DAOs for the SQL.
│   │                      A single statement goes straight in the DAO.
│   └── web/
│       ├── filter/      ★ AuthFilter blocks any /app/ URL when nobody is logged in.
│       │                  ManagerFilter, EngineerFilter and AdminFilter then block the pages
│       │                  that do not belong to the signed-in role, answering 403.
│       └── *Servlet     ★ Flow control: read the request, pick the query, call the DAO, put the
│                          result in the request, forward to a JSP. No SQL, no HTML.
│
└── src/main/webapp/     ★ Everything the browser deals with.
    ├── WEB-INF/views/   ★ Our JSPs. The browser CANNOT open these directly, so every page has
    │                      to come through a servlet, and therefore through AuthFilter.
    │   └── fragments/   ★ Pieces shared by several pages: nav.jsp is the left rail and the
    │                      status bar, styles.jsp is the stylesheet link, weather.jsp turns a
    │                      weather value into text with a small icon.
    ├── css/ images/     ★ Static resources, public on purpose.
    └── index.jsp        ★ The only JSP outside WEB-INF: the login form. The sign-up page is
                           public too, but it is reached at /register through RegisterServlet.
```

### How one request flows

```
  browser  GET /                 -> index.jsp                    login form
  browser  POST /login           -> LoginServlet
                                    -> UserDAO.findByEmailAndPassword()
                                       -> SELECT ... WHERE email = ?
                                       -> PasswordHasher.verify()
                                    -> session.setAttribute("user", user)
                                    -> redirect /app/home
  browser  GET /app/home         -> AuthFilter  (not logged in -> back to index.jsp)
                                    -> HomeServlet -> forward -> home.jsp
  user presses the button
           GET /app/teams        -> AuthFilter -> TeamServlet
                                    -> TeamDAO.findAll() -> SQL -> List<Team>
                                    -> setAttribute("teams", ...) -> home.jsp
  home.jsp loops over the list and prints the table
```

`home.jsp` is rendered by two different servlets. `HomeServlet` sets no
`teams` attribute, so the page shows a hint; `TeamServlet` sets it, so the page
shows the table. Same view, different data — that is what the layering buys us.

---

## 4. Team conventions

Agreed rules. Please follow them so our code stays reviewable.

1. **English only inside files.** Code, comments, SQL, commit messages. We can
   chat in any language, but all three of us read the repo.
2. **SQL lives only in `cs157a.dao`.** A `SELECT` in a servlet or a JSP is a
   bug. This also keeps our own query work easy to point at.
3. **Always use `?` placeholders**, never string concatenation, for anything
   that came from a user.
4. **Every query that reads team data takes a `teamId` and puts it in the
   `WHERE` clause.** One team must never see another team's rows.
5. **Never commit `myConfig.json`.** If a password ever reaches GitHub, change
   the MySQL password first, then clean the history.
6. **Soft delete, never hard delete.** Set `active = 0` so history stays linked.
7. Table names are plural and lower snake_case; see `db/README.md` for the full
   naming table.

### Adding a new account

Generate a hash, then paste it into the `password_hash` column:

```
java cs157a.util.PasswordHasher myNewPassword
```

### Reading the config from your own code

```java
import cs157a.util.MyConfig;

String databaseName = MyConfig.get("database_name");
```

`MyConfig` reads `myConfig.json` once and caches it. For a database connection
use `cs157a.util.Db.get()` instead of building the URL yourself.

---

## 5. Status

All ten functional requirements are built and working end to end.

> **About the numbering.** The proposal
> (`references/02 - ... Functional Requirements Document.pdf`) listed thirteen
> requirements. The DB Model and Design Report
> (`references/04 - ... DB Model and DB Design Report`) narrowed the project to
> the ten below and renumbered them, so one feature can carry two numbers across
> the two documents — best-setup search is FR-10 in the proposal and **FR9**
> here. This README follows the design report, which is what we built against.

| FR | What it does | Where to see it | Who can use it |
|---|---|---|---|
| 1 | Account registration and login | `/register`, `/index.jsp` | Everyone |
| 2 | Profile and password management | `/app/profile` | Everyone |
| 3 | View team roster | `/app/roster` | Manager |
| 4 | Manage cars and tire sets | `/app/cars`, `/app/tires` | Manager |
| 5 | Plan events | `/app/events` | Manager |
| 6 | Create a session and choose a setup | `/app/sessions` | Engineer, Manager |
| 7 | Record tire usage and heat cycles | `/app/session?sessionId=` | Engineer, Manager |
| 8 | Enter lap times | `/app/session?sessionId=` | Engineer, Manager |
| 9 | Best-setup search | `/app/setups` | Engineer, Manager |
| 10 | Team approval | `/app/admin` | Admin |

**Also built**

- All thirteen tables, including the ISA specialization on `users`
  (`drivers`, `race_engineers`, `team_managers`), the weak entities `tire_sets`
  and `laps`, and the `session_tire_usages` junction table.
- Role-based access control. `AuthFilter` guards every `/app/` URL, and
  `ManagerFilter`, `EngineerFilter` and `AdminFilter` guard the pages belonging
  to each role. A Driver who types an Engineer URL gets a 403, not a redirect.
- Every query that reads team data carries a `teamId` in its `WHERE` clause, so
  one team can never read another team's rows.
- Bar charts under the lap, session and setup tables. They plot the gap to the
  fastest lap rather than the lap time, because bars drawn from zero would all
  look the same.
- **Driver leaderboard** at `/app/leaderboard`, open to every team member
  (drivers included, the admin excluded). It ranks a team's drivers at one
  track by best valid lap and shows the gap, average and standard deviation,
  filtered by car class and weather. The ranking and the gap come from the
  `RANK()` and `MIN() OVER ()` window functions in `LeaderboardDAO`. Apex has
  three drivers in the seed so there is something to compare.
- **Driver dashboard** at `/app/driver`, for drivers only (`DriverFilter`).
  A driver sees their own sessions, the laps of any session they drove, their
  personal best at each track with their position inside the team (a CTE with
  `RANK() OVER (PARTITION BY track_id ...)` in `DriverDashboardDAO`), the
  team's upcoming events, and can write feedback on their own sessions only.
  Setup names are never shown to drivers.
- **Car setups** at `/app/car-setups`, for engineers and managers. Lists every
  setup with how many sessions ran it and its best valid lap (LEFT JOINs, so
  unused setups still show), and saves new ones, optionally copied from an
  existing setup. Setups are never edited or deleted, because sessions point
  at them; a changed setup is saved as a copy under a new name.
- **Setup comparison** at `/app/setup-compare?a=&b=`, for engineers and
  managers. Shows which settings changed between two setups (B minus A) and
  the lap times each produced per track and weather, pivoted in one query
  with conditional aggregation in `SetupCompareDAO`. Setup search results
  link to it with "Compare with P1".
- **Roster actions**: a manager can deactivate or reactivate a team member
  from `/app/roster` (soft delete, `active = 0`). A manager cannot deactivate
  themselves or anyone on another team. `AuthFilter` re-checks `active` on
  every request, so a deactivated member is signed out at once.
- The ER diagram lives in `references/Pitwall_ERD.drawio` (editable) and
  `references/Pitwall_ERD.png`.

### Legacy files, ignore them

`src/main/java/HW1_*.java`, `MysqlCon.java` and
`src/main/webapp/my_3_tier_demo.jsp` are left over from homework 1 and the
original JDBC demo. They are kept as a reference only and are not part of the
application.
