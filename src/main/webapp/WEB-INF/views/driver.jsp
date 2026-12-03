<%--
    Driver dashboard. Rendered only by DriverDashboardServlet, behind DriverFilter.

    Setup names are deliberately never printed here: the design keeps setups
    for engineers and managers (see EngineerFilter).
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/fragments/weather.jsp" %>
<%@ page import="java.util.List, cs157a.model.DriverInfo, cs157a.model.Event, cs157a.model.Lap,
                 cs157a.model.SessionRow, cs157a.model.TrackBest, cs157a.model.User,
                 cs157a.dao.LapDAO, cs157a.util.Html" %>

<%
    User       me         = (User) session.getAttribute("user");
    DriverInfo driverInfo = (DriverInfo) request.getAttribute("driverInfo");

    @SuppressWarnings("unchecked")
    List<SessionRow> sessions = (List<SessionRow>) request.getAttribute("sessions");

    @SuppressWarnings("unchecked")
    List<TrackBest> trackBests = (List<TrackBest>) request.getAttribute("trackBests");

    @SuppressWarnings("unchecked")
    List<Event> upcoming = (List<Event>) request.getAttribute("upcoming");

    SessionRow open = (SessionRow) request.getAttribute("openSession");

    @SuppressWarnings("unchecked")
    List<Lap> laps = (List<Lap>) request.getAttribute("laps");

    LapDAO.LapStats stats  = (LapDAO.LapStats) request.getAttribute("stats");
    String          notice = (String) request.getAttribute("notice");
    String          ctx    = request.getContextPath();

    // Stat strip figures.
    int totalLaps = 0, validLaps = 0, teamBests = 0;
    for (SessionRow s : sessions)  { totalLaps += s.getLapCount(); }
    for (TrackBest b : trackBests) { validLaps += b.getValidLaps(); if (b.isTeamBest()) teamBests++; }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - My racing</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="driver"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Driver</span>
      <h1>
        <% if (driverInfo != null) { %><span class="mono muted">#<%= driverInfo.getDriverNumber() %></span><% } %>
        <%= Html.escape(me.getDisplayName()) %>
      </h1>
      <p class="subtitle">
        <% if (driverInfo != null) { %>
          <%= Html.escape(driverInfo.getLicenseClass()) %> &middot;
          <%= driverInfo.getYearsRacing() %> <%= driverInfo.getYearsRacing() == 1 ? "year" : "years" %> racing &middot;
        <% } %>
        Your sessions, lap times and personal bests. Open a session to see every
        lap and to write down how the car felt.
      </p>
    </div>
  </div>

  <% if (notice != null) { %>
    <div class="alert alert-success"><%= Html.escape(notice) %></div>
  <% } %>

  <div class="stats">
    <div class="stat">
      <span class="label">Sessions</span>
      <span class="value"><%= sessions.size() %></span>
    </div>
    <div class="stat">
      <span class="label">Valid laps</span>
      <span class="value"><%= validLaps %><small> / <%= totalLaps %></small></span>
    </div>
    <div class="stat">
      <span class="label">Tracks driven</span>
      <span class="value"><%= trackBests.size() %></span>
    </div>
    <div class="stat fastest">
      <span class="label">Team best holder</span>
      <span class="value"><%= teamBests %><small> <%= teamBests == 1 ? "track" : "tracks" %></small></span>
    </div>
  </div>

  <div class="split-even">

    <%-- --------------------------- personal bests --------------------------- --%>
    <section class="card flush">
      <div class="card-head">
        <div>
          <h2>Personal bests <span class="count"><%= trackBests.size() %></span></h2>
          <p class="sub">Your fastest valid lap at each track, against the rest of your team.</p>
        </div>
      </div>
      <% if (trackBests.isEmpty()) { %>
        <div class="empty">
          <p>No valid laps on record yet.</p>
        </div>
      <% } else { %>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Track</th>
                <th class="num">Your best</th>
                <th class="num">Team best</th>
                <th class="num">Gap</th>
                <th class="num">In team</th>
              </tr>
            </thead>
            <tbody>
            <% for (TrackBest b : trackBests) { %>
              <tr class="<%= b.isTeamBest() ? "is-best" : "" %>">
                <td>
                  <span class="strong"><%= Html.escape(b.getTrackName()) %></span>
                  <span class="sub"><%= b.getValidLaps() %> valid <%= b.getValidLaps() == 1 ? "lap" : "laps" %></span>
                </td>
                <td class="num laptime"><%= b.getBestLapFormatted() %></td>
                <td class="num mono"><%= b.getTeamBestFormatted() %></td>
                <td class="num mono"><%= b.getGapFormatted() %></td>
                <td class="num">
                  <a class="mono" href="<%= ctx %>/app/leaderboard?trackId=<%= b.getTrackId() %>"
                     title="Open the leaderboard for this track">P<%= b.getTeamPosition() %><span class="muted"> / <%= b.getTeamDrivers() %></span></a>
                </td>
              </tr>
            <% } %>
            </tbody>
          </table>
        </div>
      <% } %>
    </section>

    <%-- --------------------------- upcoming events -------------------------- --%>
    <section class="card flush">
      <div class="card-head">
        <div>
          <h2>Upcoming events</h2>
          <p class="sub">Your team's next race weekends and test days.</p>
        </div>
      </div>
      <% if (upcoming.isEmpty()) { %>
        <div class="empty">
          <p>Nothing on the calendar yet.</p>
        </div>
      <% } else { %>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Dates</th>
                <th>Event</th>
                <th>Type</th>
              </tr>
            </thead>
            <tbody>
            <% for (Event e : upcoming) { %>
              <tr>
                <td class="nowrap mono">
                  <%= e.getStartDate() %>
                  <% if (!e.getEndDate().equals(e.getStartDate())) { %>
                    <span class="sub">to <%= e.getEndDate() %></span>
                  <% } %>
                </td>
                <td>
                  <span class="strong"><%= Html.escape(e.getEventName()) %></span>
                  <span class="sub"><%= Html.escape(e.getTrackName()) %></span>
                </td>
                <td><%= Html.escape(e.getEventType()) %></td>
              </tr>
            <% } %>
            </tbody>
          </table>
        </div>
      <% } %>
    </section>

  </div>

  <%-- ------------------------------ my sessions ------------------------------ --%>
  <section class="card flush">
    <div class="card-head">
      <div>
        <h2>My sessions <span class="count"><%= sessions.size() %></span></h2>
        <p class="sub">Newest first. Open one to see its laps and leave feedback.</p>
      </div>
    </div>
    <% if (sessions.isEmpty()) { %>
      <div class="empty">
        <b class="empty-title">No sessions yet</b>
        <p>Sessions appear here once an engineer records one with you as the driver.</p>
      </div>
    <% } else { %>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Date</th>
              <th>Event</th>
              <th>Car</th>
              <th>Weather</th>
              <th class="num">Laps</th>
              <th class="num">Best lap</th>
              <th>Feedback</th>
              <th class="right"></th>
            </tr>
          </thead>
          <tbody>
          <% for (SessionRow s : sessions) {
               boolean isOpen = open != null && open.getSessionId() == s.getSessionId();
               boolean hasFeedback = s.getDriverFeedback() != null && !s.getDriverFeedback().trim().isEmpty(); %>
            <tr class="<%= isOpen ? "is-selected" : "" %>">
              <td class="nowrap">
                <span class="mono"><%= s.getSessionDate() %></span>
                <span class="sub"><%= Html.escape(s.getSessionType()) %></span>
              </td>
              <td class="nowrap">
                <span class="strong"><%= Html.escape(s.getEventName()) %></span>
                <span class="sub"><%= Html.escape(s.getTrackName()) %></span>
              </td>
              <td><span class="tag"><%= Html.escape(s.getChassisNo()) %></span></td>
              <td><%= weatherTag(s.getWeather()) %></td>
              <td class="num"><%= s.getLapCount() %></td>
              <td class="num laptime"><%= s.getBestLapFormatted() %></td>
              <td>
                <% if (hasFeedback) { %>
                  <span class="pill pill-green">Written</span>
                <% } else { %>
                  <span class="pill pill-amber">Missing</span>
                <% } %>
              </td>
              <td class="right">
                <% if (isOpen) { %>
                  <span class="muted">Open</span>
                <% } else { %>
                  <a class="btn btn-ghost btn-sm"
                     href="<%= ctx %>/app/driver?sessionId=<%= s.getSessionId() %>#open">Open &rarr;</a>
                <% } %>
              </td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    <% } %>
  </section>

  <%-- ----------------------------- open session ------------------------------ --%>
  <% if (open != null) { %>
  <div class="split-even" id="open">

    <section class="card flush">
      <div class="card-head">
        <div>
          <h2>Laps <span class="count"><%= laps.size() %></span></h2>
          <p class="sub">
            <%= Html.escape(open.getEventName()) %> &middot; <%= Html.escape(open.getSessionType()) %>
            &middot; <%= open.getSessionDate() %>
          </p>
        </div>
      </div>

      <% if (laps.isEmpty()) { %>
        <div class="empty">
          <p>No laps entered for this session yet.</p>
        </div>
      <% } else { %>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th class="num">Lap</th>
                <th>Time</th>
                <th class="num">Gap to best</th>
                <th>Counts</th>
              </tr>
            </thead>
            <tbody>
            <% for (Lap l : laps) {
                 boolean best = stats != null && l.isValid() && l.getLapTimeSec() == stats.best;
                 String rowClass = best ? "is-best" : (l.isValid() ? "" : "is-dim"); %>
              <tr class="<%= rowClass %>">
                <td class="num muted"><%= l.getLapNumber() %></td>
                <td><span class="laptime"><%= l.getFormatted() %></span></td>
                <td class="num">
                  <% if (best) { %>
                    <span class="pill pill-purple no-dot">Fastest</span>
                  <% } else if (stats != null && l.isValid()) { %>
                    <span class="delta">+<%= String.format("%.3f", l.getLapTimeSec() - stats.best) %></span>
                  <% } else { %>
                    <span class="muted">-</span>
                  <% } %>
                </td>
                <td>
                  <% if (l.isValid()) { %>
                    <span class="pill pill-green">Yes</span>
                  <% } else { %>
                    <span class="pill pill-red">No, ran wide</span>
                  <% } %>
                </td>
              </tr>
            <% } %>
            </tbody>
          </table>
        </div>

        <%-- Gap to the fastest lap of the session, as bars. --%>
        <% if (stats != null) {
             double widest = 0.25;
             for (Lap l : laps) {
                 double g = l.getLapTimeSec() - stats.best;
                 if (g > widest) widest = g;
             } %>
          <div class="chart">
            <h3>Gap to your fastest lap</h3>
            <span class="chart-note">
              Average <%= stats.getAverageFormatted() %> over <%= stats.count %> valid
              <%= stats.count == 1 ? "lap" : "laps" %>. Hatched bars are laps that do not count.
            </span>
            <% for (Lap l : laps) {
                 double  delta = l.getLapTimeSec() - stats.best;
                 boolean best  = l.isValid() && l.getLapTimeSec() == stats.best;
                 long    pct   = Math.round(Math.max(delta, 0) / widest * 100);
                 String  cls   = best ? "is-best" : (l.isValid() ? "" : "is-out"); %>
              <div class="chart-row <%= cls %>">
                <span class="chart-label">Lap <%= l.getLapNumber() %></span>
                <span class="chart-track">
                  <span class="chart-bar <%= cls %>" style="width: <%= pct %>%"></span>
                </span>
                <span class="chart-value"><%= best ? l.getFormatted()
                                                   : String.format("%+.3f", delta) %></span>
              </div>
            <% } %>
          </div>
        <% } %>
      <% } %>
    </section>

    <section class="card">
      <div class="card-head">
        <div>
          <h2>Your feedback</h2>
          <p class="sub">Your engineer reads this when choosing the next setup.</p>
        </div>
      </div>
      <form method="post" action="<%= ctx %>/app/driver">
        <input type="hidden" name="sessionId" value="<%= open.getSessionId() %>">
        <div class="field">
          <textarea name="feedback" rows="6" maxlength="2000" aria-label="Your feedback"
                    placeholder="How did the car feel? Balance, grip, brakes..."><%= open.getDriverFeedback() == null ? "" : Html.escape(open.getDriverFeedback()) %></textarea>
        </div>
        <button type="submit" class="btn btn-primary">Save feedback</button>
      </form>
    </section>

  </div>
  <% } %>

</main>

</body>
</html>
