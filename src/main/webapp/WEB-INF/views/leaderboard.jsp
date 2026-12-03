<%--
    Driver leaderboard. Rendered only by LeaderboardServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List, cs157a.model.DriverStanding, cs157a.model.Track,
                 cs157a.model.User, cs157a.util.Html" %>

<%
    @SuppressWarnings("unchecked")
    List<Track> tracks = (List<Track>) request.getAttribute("tracks");

    @SuppressWarnings("unchecked")
    List<String> carClasses = (List<String>) request.getAttribute("carClasses");

    @SuppressWarnings("unchecked")
    List<String> weatherOptions = (List<String>) request.getAttribute("weatherOptions");

    @SuppressWarnings("unchecked")
    List<DriverStanding> standings = (List<DriverStanding>) request.getAttribute("standings");

    String selTrack   = (String) request.getAttribute("selectedTrackId");
    String selClass   = (String) request.getAttribute("selectedCarClass");
    String selWeather = (String) request.getAttribute("selectedWeather");
    String error      = (String) request.getAttribute("error");

    User   me  = (User) session.getAttribute("user");
    String ctx = request.getContextPath();

    if (selTrack == null)   { selTrack = ""; }
    if (selClass == null)   { selClass = ""; }
    if (selWeather == null) { selWeather = ""; }

    // Name of the selected track, for the results heading.
    String trackName = "";
    for (Track t : tracks) {
        if (String.valueOf(t.getTrackId()).equals(selTrack)) {
            trackName = t.getTrackName();
        }
    }

    // Summary figures for the stat strip.
    DriverStanding leader = null, steadiest = null;
    int validTotal = 0;
    if (standings != null && !standings.isEmpty()) {
        leader = standings.get(0);
        for (DriverStanding d : standings) {
            validTotal += d.getValidLaps();
            if (d.getStddevSec() != null
                    && (steadiest == null || d.getStddevSec().compareTo(steadiest.getStddevSec()) < 0)) {
                steadiest = d;
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Driver leaderboard</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="leaderboard"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Performance</span>
      <h1>Driver leaderboard</h1>
      <p class="subtitle">
        How your team's drivers compare at one track: best lap, average pace and
        how consistent each driver is. Only valid laps count towards the times.
      </p>
    </div>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } %>

  <section class="card">
    <% if (tracks.isEmpty()) { %>
      <div class="empty">
        <b class="empty-title">Nothing to rank yet</b>
        <p>Your team has no events on record yet.</p>
      </div>
    <% } else { %>
      <form method="get" action="<%= ctx %>/app/leaderboard" class="filter-bar">
        <div class="field">
          <label for="trackId">Track</label>
          <select id="trackId" name="trackId" required>
            <% for (Track t : tracks) {
                 boolean on = String.valueOf(t.getTrackId()).equals(selTrack); %>
              <option value="<%= t.getTrackId() %>" <%= on ? "selected" : "" %>>
                <%= Html.escape(t.getTrackName()) %>
              </option>
            <% } %>
          </select>
        </div>
        <div class="field">
          <label for="carClass">Car class</label>
          <select id="carClass" name="carClass">
            <option value="">Any class</option>
            <% for (String cc : carClasses) { %>
              <option value="<%= Html.escape(cc) %>" <%= cc.equals(selClass) ? "selected" : "" %>>
                <%= Html.escape(cc) %>
              </option>
            <% } %>
          </select>
        </div>
        <div class="field">
          <label for="weather">Weather</label>
          <select id="weather" name="weather">
            <option value="">Any weather</option>
            <% for (String w : weatherOptions) { %>
              <option value="<%= Html.escape(w) %>" <%= w.equals(selWeather) ? "selected" : "" %>>
                <%= Html.escape(w) %>
              </option>
            <% } %>
          </select>
        </div>
        <button type="submit" class="btn btn-primary">
          Show
        </button>
      </form>
    <% } %>
  </section>

  <% if (standings != null) { %>

  <% if (leader != null) { %>
  <div class="stats">
    <div class="stat fastest">
      <span class="label">Fastest driver</span>
      <span class="value"><%= Html.escape(leader.getDisplayName()) %></span>
    </div>
    <div class="stat">
      <span class="label">Best lap</span>
      <span class="value mono"><%= leader.getBestLapFormatted() %></span>
    </div>
    <div class="stat">
      <span class="label">Most consistent</span>
      <span class="value"><%= steadiest == null ? "-" : Html.escape(steadiest.getDisplayName()) %></span>
    </div>
    <div class="stat">
      <span class="label">Valid laps</span>
      <span class="value"><%= validTotal %><small> / <%= standings.size() %> drivers</small></span>
    </div>
  </div>
  <% } %>

  <section class="card flush">
    <div class="card-head">
      <div>
        <h2><%= Html.escape(trackName) %> <span class="count"><%= standings.size() %></span></h2>
        <% if (!standings.isEmpty()) { %>
          <p class="sub">Ranked by best valid lap. Drivers on the same time share a position.</p>
        <% } %>
      </div>
    </div>

    <% if (standings.isEmpty()) { %>
      <div class="empty">
        <b class="empty-title">No valid laps for that combination</b>
        <p>Try removing the car class or the weather filter.</p>
      </div>
    <% } else { %>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Pos</th>
              <th>Driver</th>
              <th class="num">Best lap</th>
              <th class="num">Gap</th>
              <th class="num">Average</th>
              <th class="num">Std dev</th>
              <th class="num">Valid laps</th>
              <th class="num">Sessions</th>
            </tr>
          </thead>
          <tbody>
          <% for (DriverStanding d : standings) {
               boolean top  = d.getPosition() == 1;
               boolean mine = me != null && me.getUserId() == d.getUserId(); %>
            <tr class="<%= top ? "is-best" : (mine ? "is-selected" : "") %>">
              <td class="mono strong <%= top ? "" : "muted" %>">P<%= d.getPosition() %></td>
              <td>
                <span class="tag">#<%= d.getDriverNumber() %></span>
                <span class="strong"><%= Html.escape(d.getDisplayName()) %></span>
                <% if (mine) { %>&nbsp;<span class="pill pill-accent no-dot">You</span><% } %>
              </td>
              <td class="num laptime"><%= d.getBestLapFormatted() %></td>
              <td class="num mono"><%= d.getGapFormatted() %></td>
              <td class="num mono"><%= d.getAvgLapFormatted() %></td>
              <td class="num mono"><%= d.getStddevFormatted() %></td>
              <td class="num"><%= d.getValidLaps() %><span class="muted"> / <%= d.getTotalLaps() %></span></td>
              <td class="num"><%= d.getSessionCount() %></td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>

      <%-- Gap to the leader, as bars. Bars from zero would all look the same. --%>
      <% double widest = 0.25;
         for (DriverStanding d : standings) {
             if (d.getGapSec() != null && d.getGapSec().doubleValue() > widest) {
                 widest = d.getGapSec().doubleValue();
             }
         } %>
      <div class="chart">
        <h3>Gap to the fastest driver</h3>
        <span class="chart-note">Each bar is how far that driver's best lap is behind the leader's.</span>
        <% for (DriverStanding d : standings) {
             double  gap  = d.getGapSec() == null ? 0 : d.getGapSec().doubleValue();
             boolean best = gap == 0;
             long    pct  = Math.round(gap / widest * 100);
             String  cls  = best ? "is-best" : ""; %>
          <div class="chart-row <%= cls %>">
            <span class="chart-label"><%= Html.escape(d.getDisplayName()) %></span>
            <span class="chart-track">
              <span class="chart-bar <%= cls %>" style="width: <%= pct %>%"></span>
            </span>
            <span class="chart-value"><%= best ? d.getBestLapFormatted() : d.getGapFormatted() %></span>
          </div>
        <% } %>
      </div>

      <%-- Consistency: a shorter bar is a steadier driver. --%>
      <% double widestSd = 0;
         for (DriverStanding d : standings) {
             if (d.getStddevSec() != null && d.getStddevSec().doubleValue() > widestSd) {
                 widestSd = d.getStddevSec().doubleValue();
             }
         }
         if (widestSd > 0) { %>
      <div class="chart">
        <h3>Lap-to-lap spread</h3>
        <span class="chart-note">
          Standard deviation of each driver's valid laps, in seconds. Shorter is more consistent.
        </span>
        <% for (DriverStanding d : standings) {
             if (d.getStddevSec() == null) continue;
             double  sd   = d.getStddevSec().doubleValue();
             boolean best = d == steadiest;
             long    pct  = Math.max(1, Math.round(sd / widestSd * 100));
             String  cls  = best ? "is-best" : ""; %>
          <div class="chart-row <%= cls %>">
            <span class="chart-label"><%= Html.escape(d.getDisplayName()) %></span>
            <span class="chart-track">
              <span class="chart-bar <%= cls %>" style="width: <%= pct %>%"></span>
            </span>
            <span class="chart-value"><%= d.getStddevFormatted() %></span>
          </div>
        <% } %>
      </div>
      <% } %>

      <p class="card-foot">
        <% if (selWeather.isEmpty()) { %>
          Laps from every weather are mixed here, so a wet session pushes a driver's
          average and spread up. Pick one weather for a like-for-like comparison.
        <% } else { %>
          Only <%= Html.escape(selWeather) %> sessions are counted.
        <% } %>
      </p>
    <% } %>
  </section>
  <% } %>

</main>

</body>
</html>
