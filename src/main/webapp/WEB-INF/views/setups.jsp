<%--
    FR9 - best setup search. Rendered only by SetupSearchServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/fragments/weather.jsp" %>
<%@ page import="java.util.List, cs157a.model.SetupResult, cs157a.model.Track,
                 cs157a.util.Html" %>

<%
    @SuppressWarnings("unchecked")
    List<Track> tracks = (List<Track>) request.getAttribute("tracks");

    @SuppressWarnings("unchecked")
    List<String> carClasses = (List<String>) request.getAttribute("carClasses");

    @SuppressWarnings("unchecked")
    List<String> weatherOptions = (List<String>) request.getAttribute("weatherOptions");

    @SuppressWarnings("unchecked")
    List<SetupResult> results = (List<SetupResult>) request.getAttribute("results");

    String selTrack   = (String) request.getAttribute("selectedTrackId");
    String selClass   = (String) request.getAttribute("selectedCarClass");
    String selWeather = (String) request.getAttribute("selectedWeather");
    String error      = (String) request.getAttribute("error");

    String ctx  = request.getContextPath();

    if (selTrack == null)   { selTrack = ""; }
    if (selClass == null)   { selClass = ""; }
    if (selWeather == null) { selWeather = ""; }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Best setup search</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="setups"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Engineering</span>
      <h1>Best setup search</h1>
      <p class="subtitle">
        Which setup produced the fastest lap at a track? Pick a track, narrow it
        by car class or weather if you want, and the setups come back ranked by
        their best valid lap.
      </p>
    </div>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } %>

  <section class="card">
    <% if (tracks.isEmpty()) { %>
      <div class="empty">
        <b class="empty-title">Nothing to search yet</b>
        <p>Your team has no events on record yet.</p>
      </div>
    <% } else { %>
      <form method="get" action="<%= ctx %>/app/setups" class="filter-bar">
        <div class="field">
          <label for="trackId">Track</label>
          <select id="trackId" name="trackId" required>
            <option value="">Choose a track</option>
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
            <%-- weather is free text in sessions, so the choices are whatever
                 this team has actually recorded. --%>
            <% for (String w : weatherOptions) { %>
              <option value="<%= Html.escape(w) %>" <%= w.equals(selWeather) ? "selected" : "" %>>
                <%= Html.escape(w) %>
              </option>
            <% } %>
          </select>
        </div>
        <button type="submit" class="btn btn-primary">
          Search
        </button>
      </form>
    <% } %>
  </section>

  <% if (results != null) { %>
  <section class="card flush">
    <div class="card-head">
      <div>
        <h2>Results <span class="count"><%= results.size() %></span></h2>
        <% if (!results.isEmpty()) { %>
          <p class="sub">Fastest first. The top row is the one to start from.</p>
        <% } %>
      </div>
    </div>

    <% if (results.isEmpty()) { %>
      <div class="empty">
        <b class="empty-title">No laps on record for that combination</b>
        <p>Try removing the car class or the weather filter.</p>
      </div>
    <% } else { %>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Pos</th>
              <th>Setup</th>
              <th>Car</th>
              <th>Weather</th>
              <th class="num">Best lap</th>
              <th class="num">Sessions</th>
              <th class="num">Laps</th>
              <th class="num">F wing</th>
              <th class="num">R wing</th>
              <th class="num">Ride ht</th>
              <th class="num">Pressure</th>
              <th class="num">Spring</th>
              <th class="right"></th>
            </tr>
          </thead>
          <tbody>
          <% int rank = 1;
             int leaderId = results.get(0).getSetupId();
             for (SetupResult r : results) {
               boolean top = rank == 1; %>
            <tr class="<%= top ? "is-best" : "" %>">
              <td class="mono strong <%= top ? "" : "muted" %>">P<%= rank++ %></td>
              <td>
                <span class="strong"><%= Html.escape(r.getSetupName()) %></span>
                <% if (top) { %>&nbsp;<span class="pill pill-purple no-dot">Start here</span><% } %>
              </td>
              <td>
                <span class="tag"><%= Html.escape(r.getChassisNo()) %></span>
                <span class="sub"><%= Html.escape(r.getCarClass()) %></span>
              </td>
              <td><%= weatherTag(r.getWeather()) %></td>
              <td class="num laptime"><%= r.getBestLapFormatted() %></td>
              <td class="num"><%= r.getSessionCount() %></td>
              <td class="num"><%= r.getLapCount() %></td>
              <td class="num mono"><%= r.getFrontWingAngle()  == null ? "" : r.getFrontWingAngle().toString() %></td>
              <td class="num mono"><%= r.getRearWingAngle()   == null ? "" : r.getRearWingAngle().toString() %></td>
              <td class="num mono"><%= r.getRideHeightMm()    == null ? "" : r.getRideHeightMm().toString() %></td>
              <td class="num mono"><%= r.getTirePressurePsi() == null ? "" : r.getTirePressurePsi().toString() %></td>
              <td class="num mono"><%= r.getSpringRate()      == null ? "" : r.getSpringRate().toString() %></td>
              <td class="right">
                <% if (r.getSetupId() != leaderId) { %>
                  <a class="btn btn-ghost btn-sm" href="<%= ctx %>/app/setup-compare?a=<%= leaderId %>&b=<%= r.getSetupId() %>">Compare with P1</a>
                <% } %>
              </td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>

      <%-- The ranking as bars: how much slower each setup is than the best one. --%>
      <% double fastest = -1;
         for (SetupResult r : results) {
             if (r.getBestLapSec() == null) continue;
             double v = r.getBestLapSec().doubleValue();
             if (fastest < 0 || v < fastest) fastest = v;
         }
         if (fastest >= 0) {
             double widest = 0.25;
             for (SetupResult r : results) {
                 if (r.getBestLapSec() == null) continue;
                 double g = r.getBestLapSec().doubleValue() - fastest;
                 if (g > widest) widest = g;
             } %>
        <div class="chart">
          <h3>How far behind each setup is</h3>
          <span class="chart-note">
            Each bar is the gap between that setup's best lap and the quickest one in the list.
          </span>
          <% for (SetupResult r : results) {
               if (r.getBestLapSec() == null) continue;
               double  delta = r.getBestLapSec().doubleValue() - fastest;
               boolean best  = delta == 0;
               long    pct   = Math.round(delta / widest * 100);
               String  cls   = best ? "is-best" : ""; %>
            <div class="chart-row <%= cls %>">
              <span class="chart-label"><%= Html.escape(r.getSetupName()) %></span>
              <span class="chart-track">
                <span class="chart-bar <%= cls %>" style="width: <%= pct %>%"></span>
              </span>
              <span class="chart-value"><%= best ? r.getBestLapFormatted()
                                                 : String.format("+%.3f", delta) %></span>
            </div>
          <% } %>
        </div>
      <% } %>

      <p class="card-foot">
        Ride height in mm, tire pressure in psi.
      </p>
    <% } %>
  </section>
  <% } %>

</main>

</body>
</html>
