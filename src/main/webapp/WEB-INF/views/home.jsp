<%--
    The page shown after a successful login.

    It lives under WEB-INF, so a browser cannot open it directly - the only way
    in is through HomeServlet or TeamServlet, both of which sit behind
    AuthFilter.

    Two servlets render this same file:
      HomeServlet  sets no "teams" attribute  -> the hint text is shown
      TeamServlet  sets the "teams" list      -> the table is shown
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List, java.util.ArrayList, java.util.Calendar,
                 cs157a.model.Team, cs157a.model.User, cs157a.util.Html" %>

<%
    // The user object was put into the session by LoginServlet.
    User user = (User) session.getAttribute("user");

    // Put there by TeamServlet. Null when HomeServlet rendered this page.
    @SuppressWarnings("unchecked")
    List<Team> teams = (List<Team>) request.getAttribute("teams");

    String  ctx        = request.getContextPath();
    String  role       = user.getRole();
    boolean isManager  = "Manager".equals(role);
    boolean isEngineer = "Engineer".equals(role) || isManager;
    boolean isAdmin    = "Admin".equals(role);

    String firstName = user.getDisplayName() == null ? "" : user.getDisplayName().trim().split("\\s+")[0];
    int    hour      = Calendar.getInstance().get(Calendar.HOUR_OF_DAY);
    String greeting  = hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening";

    // Module launcher. Each entry: { url, name, description }.
    // Filtered by role the same way the filters are.
    List<String[]> modules = new ArrayList<String[]>();
    if (isManager) {
        modules.add(new String[] { "/app/roster",   "Team roster",   "Drivers, engineers and managers on your team." });
        modules.add(new String[] { "/app/cars",     "Cars",          "Chassis in service or retired." });
        modules.add(new String[] { "/app/tires",    "Tire sets",     "Inventory and heat cycles left per set." });
        modules.add(new String[] { "/app/events",   "Events",        "Race weekends and test days." });
    }
    if (isEngineer) {
        modules.add(new String[] { "/app/sessions", "Sessions",      "Record sessions, lap times and tire usage." });
        modules.add(new String[] { "/app/car-setups", "Car setups", "Write down a new setup, or copy one and change it." });
        modules.add(new String[] { "/app/setups",   "Setup search",  "Fastest setup per track, class and weather." });
        modules.add(new String[] { "/app/setup-compare", "Compare setups", "Two setups side by side: what changed, and the lap times." });
    }
    if ("Driver".equals(role)) {
        modules.add(new String[] { "/app/driver",   "My racing",     "Your sessions, laps, personal bests and feedback." });
    }
    if (user.getTeamId() != null) {
        modules.add(new String[] { "/app/leaderboard", "Leaderboard", "How your team's drivers compare at each track." });
    }
    if (isAdmin) {
        modules.add(new String[] { "/app/admin",    "Team approval", "Approve new teams or suspend existing ones." });
    }
    modules.add(new String[] { "/app/profile",  "Profile",       "Your name, phone and password." });
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Overview</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="home"/>
</jsp:include>

<main class="page">

  <section class="hero">
    <span class="hud"></span>
    <span class="eyebrow">Console / <%= Html.escape(role) %></span>
    <h1><%= greeting %>, <%= Html.escape(firstName) %>.</h1>
    <div class="meta">
      <span><b>User</b><%= Html.escape(user.getDisplayName()) %></span>
      <span><b>Login</b><%= Html.escape(user.getEmail()) %></span>
      <span><b>Access</b><%= modules.size() %> modules</span>
    </div>
  </section>

  <nav class="modules">
    <% for (int i = 0; i < modules.size(); i++) {
         String[] m = modules.get(i); %>
      <a class="module" href="<%= ctx %><%= m[0] %>">
        <span class="code"><%= (i + 1) < 10 ? "0" + (i + 1) : String.valueOf(i + 1) %></span>
        <b><%= m[1] %></b>
        <span class="desc"><%= m[2] %></span>
        <span class="open">Open &rarr;</span>
      </a>
    <% } %>
  </nav>


  <%-- ---------------------------- racing teams ---------------------------- --%>
  <section class="card flush">
    <div class="card-head">
      <div>
        <h2>Racing teams
          <% if (teams != null) { %><span class="count"><%= teams.size() %></span><% } %>
        </h2>
        <p class="sub">Every row in the <code>teams</code> table.</p>
      </div>
      <%-- The button is a plain GET form, so the result has its own URL. --%>
      <form method="get" action="<%= ctx %>/app/teams" class="inline-form">
        <button type="submit" class="btn <%= teams == null ? "btn-primary" : "btn-secondary btn-sm" %>">
          <%= teams == null ? "List all racing teams" : "Refresh" %>
        </button>
      </form>
    </div>

  <% if (teams == null) { %>

    <div class="empty">
      <p>Press <b>List all racing teams</b> to load the teams table.</p>
    </div>

  <% } else if (teams.isEmpty()) { %>

    <div class="empty">
      <b class="empty-title">The teams table is empty</b>
      <p>Did you run db/02_seed.sql?</p>
    </div>

  <% } else { %>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th class="num">ID</th>
            <th>Team</th>
            <th>Series</th>
            <th>Invite code</th>
            <th>Status</th>
            <th>Created</th>
          </tr>
        </thead>
        <tbody>
        <%-- One <tr> per Team object handed over by TeamServlet. --%>
        <% for (Team t : teams) {
             String st = t.getStatus();
             String pill = "Approved".equals(st) ? "pill-green" : "Pending".equals(st) ? "pill-amber" : "pill-red"; %>
          <tr>
            <td class="num muted mono"><%= t.getTeamId() %></td>
            <td class="strong"><%= Html.escape(t.getTeamName()) %></td>
            <td><%= Html.escape(t.getSeries()) %></td>
            <td><span class="tag"><%= Html.escape(t.getInviteCode()) %></span></td>
            <td><span class="pill <%= pill %>"><%= Html.escape(st) %></span></td>
            <td class="muted mono"><%= t.getCreatedAt() %></td>
          </tr>
        <% } %>
        </tbody>
      </table>
    </div>

  <% } %>
  </section>

</main>

</body>
</html>
