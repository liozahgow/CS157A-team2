<%--
    Shared chrome for every logged-in page: the module rail on the left and
    the status bar along the top.

    Include it right after <body> with the name of the current page, so that
    module is highlighted:

      <jsp:include page="/WEB-INF/views/fragments/nav.jsp">
        <jsp:param name="active" value="cars"/>
      </jsp:include>

    A dynamic include runs as its own page, so the variable names here never
    clash with the ones in the page that includes it. Modules are shown by
    role, matching the filters (ManagerFilter, EngineerFilter, AdminFilter).
--%>
<%@ page pageEncoding="UTF-8" %>
<%@ page import="cs157a.model.User, cs157a.util.Html" %>

<%!
    static String on(String active, String name) {
        return name.equals(active) ? "active" : "";
    }

    /** Status-bar path for each page: { group, module }. */
    static String[] path(String active) {
        if ("roster".equals(active))   return new String[] { "Team",        "Roster" };
        if ("cars".equals(active))     return new String[] { "Team",        "Cars" };
        if ("tires".equals(active))    return new String[] { "Team",        "Tire sets" };
        if ("events".equals(active))   return new String[] { "Team",        "Events" };
        if ("sessions".equals(active)) return new String[] { "Engineering", "Sessions" };
        if ("carsetups".equals(active)) return new String[] { "Engineering", "Car setups" };
        if ("setups".equals(active))   return new String[] { "Engineering", "Setup search" };
        if ("compare".equals(active))  return new String[] { "Engineering", "Compare setups" };
        if ("leaderboard".equals(active)) return new String[] { "Performance", "Leaderboard" };
        if ("driver".equals(active))   return new String[] { "Performance", "My racing" };
        if ("admin".equals(active))    return new String[] { "Admin",       "Team approval" };
        if ("profile".equals(active))  return new String[] { "Account",     "Profile" };
        return new String[] { "Console", "Overview" };
    }
%>

<%
    User   navUser = (User) session.getAttribute("user");
    String active  = request.getParameter("active");
    String ctx     = request.getContextPath();

    String  role       = navUser == null ? "" : navUser.getRole();
    boolean isManager  = "Manager".equals(role);
    boolean isEngineer = "Engineer".equals(role) || isManager;
    boolean isAdmin    = "Admin".equals(role);
    boolean hasTeam    = navUser != null && navUser.getTeamId() != null;
    String[] where     = path(active);
%>

<aside class="rail">
  <div class="rail-brand">
    <a class="brand" href="<%= ctx %>/app/home">Pitwall</a>
    <small>Race ops console</small>
  </div>

  <nav class="rail-nav">
    <span class="rail-label">Console</span>
    <a class="rail-link <%= on(active, "home") %>" href="<%= ctx %>/app/home"><span class="ico ico-overview"></span>Overview</a>

    <% if (isManager) { %>
      <span class="rail-label">Team</span>
      <a class="rail-link <%= on(active, "roster") %>" href="<%= ctx %>/app/roster"><span class="ico ico-roster"></span>Roster</a>
      <a class="rail-link <%= on(active, "cars") %>"   href="<%= ctx %>/app/cars"><span class="ico ico-cars"></span>Cars</a>
      <a class="rail-link <%= on(active, "tires") %>"  href="<%= ctx %>/app/tires"><span class="ico ico-tires"></span>Tire sets</a>
      <a class="rail-link <%= on(active, "events") %>" href="<%= ctx %>/app/events"><span class="ico ico-events"></span>Events</a>
    <% } %>

    <% if (isEngineer) { %>
      <span class="rail-label">Engineering</span>
      <a class="rail-link <%= on(active, "sessions") %>" href="<%= ctx %>/app/sessions"><span class="ico ico-sessions"></span>Sessions</a>
      <a class="rail-link <%= on(active, "carsetups") %>" href="<%= ctx %>/app/car-setups"><span class="ico ico-sliders"></span>Car setups</a>
      <a class="rail-link <%= on(active, "setups") %>"   href="<%= ctx %>/app/setups"><span class="ico ico-setups"></span>Setup search</a>
      <a class="rail-link <%= on(active, "compare") %>"  href="<%= ctx %>/app/setup-compare"><span class="ico ico-compare"></span>Compare setups</a>
    <% } %>

    <% if (hasTeam) { %>
      <span class="rail-label">Performance</span>
      <% if ("Driver".equals(role)) { %>
        <a class="rail-link <%= on(active, "driver") %>" href="<%= ctx %>/app/driver"><span class="ico ico-helmet"></span>My racing</a>
      <% } %>
      <a class="rail-link <%= on(active, "leaderboard") %>" href="<%= ctx %>/app/leaderboard"><span class="ico ico-leaderboard"></span>Leaderboard</a>
    <% } %>

    <% if (isAdmin) { %>
      <span class="rail-label">Admin</span>
      <a class="rail-link <%= on(active, "admin") %>" href="<%= ctx %>/app/admin"><span class="ico ico-admin"></span>Team approval</a>
    <% } %>
  </nav>

  <% if (navUser != null) { %>
  <div class="rail-foot">
    <div class="rail-id">
      <span><b>User Name:</b> <%= Html.escape(navUser.getDisplayName()) %></span>
      <span><b>Role:</b> <span class="role"><%= Html.escape(role.toUpperCase()) %></span></span>
    </div>
    <a class="rail-logout" href="<%= ctx %>/logout">Log out &rarr;</a>
  </div>
  <% } %>
</aside>

<div class="statusbar">
  <span class="path">Pitwall / <%= where[0] %> / <b><%= where[1] %></b></span>
  <span class="right">
    <span><span class="led live"></span>Connected</span>
    <span>DB pitwall</span>
    <span id="pw-date"></span>
    <span class="clock" id="pw-clock">--:--:--</span>
    <% if (navUser != null) { %>
      <a class="statusbar-user <%= on(active, "profile") %>"
         href="<%= ctx %>/app/profile" title="My profile">
        <span class="ico ico-person"></span>Profile
      </a>
    <% } %>
  </span>
</div>

<script>
  /* Status-bar clock. Uses the viewer's local time. */
  (function () {
    var clock = document.getElementById("pw-clock");
    var date  = document.getElementById("pw-date");
    function pad(n) { return n < 10 ? "0" + n : "" + n; }
    function tick() {
      var d = new Date();
      clock.textContent = pad(d.getHours()) + ":" + pad(d.getMinutes()) + ":" + pad(d.getSeconds());
      date.textContent  = d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate());
    }
    tick();
    setInterval(tick, 1000);
  })();
</script>
