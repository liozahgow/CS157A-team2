<%--
    One session: FR8 lap entry and FR7 tire usage.
    Rendered only by SessionDetailServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/fragments/weather.jsp" %>
<%@ page import="java.util.List, cs157a.model.SessionRow, cs157a.model.Lap,
                 cs157a.model.TireSet, cs157a.model.TireUsage,
                 cs157a.dao.LapDAO, cs157a.util.Html" %>

<%
    SessionRow s = (SessionRow) request.getAttribute("session");

    @SuppressWarnings("unchecked")
    List<Lap> laps = (List<Lap>) request.getAttribute("laps");

    @SuppressWarnings("unchecked")
    List<TireSet> tireSets = (List<TireSet>) request.getAttribute("tireSets");

    @SuppressWarnings("unchecked")
    List<TireUsage> usages = (List<TireUsage>) request.getAttribute("usages");

    LapDAO.LapStats stats = (LapDAO.LapStats) request.getAttribute("stats");

    String notice = (String) request.getAttribute("notice");
    String error  = (String) request.getAttribute("error");
    String ctx    = request.getContextPath();

    int usedHere = 0;
    for (TireUsage u : usages) { if (u.getSessionId() == s.getSessionId()) { usedHere++; } }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Session <%= s.getSessionId() %></title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="sessions"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <div class="crumbs"><a href="<%= ctx %>/app/sessions">Sessions</a> / Session <%= s.getSessionId() %></div>
      <h1 class="long"><%= Html.escape(s.getSessionType()) %> at <%= Html.escape(s.getTrackName()) %></h1>
      <div class="meta">
        <span><b>Event</b> <%= Html.escape(s.getEventName()) %></span>
        <span><b>Date</b> <%= s.getSessionDate() %></span>
        <span><b>Car</b> <%= Html.escape(s.getChassisNo()) %></span>
        <span><b>Driver</b> <%= Html.escape(s.getDriverName()) %></span>
        <span><b>Setup</b> <%= s.getSetupName() == null ? "not recorded" : Html.escape(s.getSetupName()) %></span>
        <% if (s.getWeather() != null) { %>
          <span><b>Weather</b> <%= weatherTag(s.getWeather()) %></span>
        <% } %>
        <% if (s.getAirTempC() != null) { %>
          <span><b>Air</b> <%= s.getAirTempC() %> &deg;C</span>
        <% } %>
      </div>
    </div>
  </div>

  <% if (notice != null) { %>
    <div class="alert alert-success"><%= Html.escape(notice) %></div>
  <% } %>
  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } %>

  <div class="stats">
    <div class="stat fastest">
      <span class="label">Best lap</span>
      <span class="value mono"><%= stats != null ? stats.getBestFormatted() : "-" %></span>
    </div>
    <div class="stat">
      <span class="label">Average lap</span>
      <span class="value mono"><%= stats != null ? stats.getAverageFormatted() : "-" %></span>
    </div>
    <div class="stat">
      <span class="label">Valid laps</span>
      <span class="value"><%= stats != null ? stats.count : 0 %><small> / <%= laps.size() %></small></span>
    </div>
    <div class="stat">
      <span class="label">Tire sets used</span>
      <span class="value"><%= usedHere %></span>
    </div>
  </div>

  <div class="split-even">

    <%-- ------------------------------- FR8: laps ------------------------------ --%>
    <section class="card flush">
      <div class="card-head">
        <h2>Lap times <span class="count"><%= laps.size() %></span></h2>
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
                <td>
                  <span class="laptime"><%= l.getFormatted() %></span>
                  <span class="sub"><%= l.getLapTimeSec() %> s</span>
                </td>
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

        <%-- The same laps as bars, so the spread is visible at a glance.
             Bar length is the gap to the fastest lap, not the lap time itself:
             drawn from zero seconds every bar would look the same. --%>
        <% if (stats != null && stats.count > 0) {
             double widest = 0.25;                 // floor, so a tight session still reads
             for (Lap l : laps) {
                 double g = l.getLapTimeSec() - stats.best;
                 if (g > widest) widest = g;
             } %>
          <div class="chart">
            <h3>Gap to the fastest lap</h3>
            <span class="chart-note">
              Each bar is how far that lap fell behind <%= stats.getBestFormatted() %>.
              Hatched bars are laps that do not count.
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

        <p class="card-foot">
          <% if (stats != null) { %>
            Invalid laps are left out of the best and the average, so a lap where
            the car ran wide cannot look like the fastest lap of the session.
          <% } else { %>
            None of these laps counts, so there is no best lap yet.
          <% } %>
        </p>
      <% } %>
    </section>

    <div class="stack">

      <section class="card invert">
        <div class="card-head">
          <h2>Add lap times</h2>
        </div>
        <form method="post" action="<%= ctx %>/app/session">
          <input type="hidden" name="sessionId" value="<%= s.getSessionId() %>">
          <input type="hidden" name="action" value="laps">
          <div class="field">
            <label for="lapTimes">One lap per line</label>
            <textarea id="lapTimes" name="lapTimes" rows="6" class="mono"
                      placeholder="1:41.482&#10;101.330&#10;1:40.998 x"></textarea>
            <span class="help">
              Either form works: <code>101.482</code> or <code>1:41.482</code>.
              Put an <code>x</code> after a time to mark the lap invalid.
              Lap numbers carry on from the laps already saved, and the whole
              batch is written in one transaction.
            </span>
          </div>
          <button type="submit" class="btn btn-primary">Save laps</button>
        </form>
      </section>

      <%-- ---------------------------- FR7: tire usage --------------------------- --%>
      <section class="card">
        <div class="card-head">
          <div>
            <h2>Tire usage</h2>
            <p class="sub">
              Recording a set here counts as one heat cycle. A set that reaches
              its maximum is retired automatically.
            </p>
          </div>
        </div>

        <% if (usedHere == 0) { %>
          <p class="hint">No tire set recorded against this session yet.</p>
        <% } else { %>
          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Set</th>
                  <th class="num">Laps run</th>
                  <th>Heat cycles</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
              <% for (TireUsage u : usages) {
                   if (u.getSessionId() != s.getSessionId()) { continue; }
                   int max  = u.getMaxHeatCycles();
                   int used = u.getHeatCycles();
                   int pct  = max <= 0 ? 0 : Math.min(100, used * 100 / max);
                   String fill = u.getRemainingCycles() <= 0 ? "full" : u.getRemainingCycles() == 1 ? "warn" : "";
                   String compound = u.getCompound() == null ? "" : u.getCompound().toLowerCase(); %>
                <tr>
                  <td>
                    <span class="strong mono">#<%= u.getSetNo() %></span>
                    <span class="sub"><span class="compound <%= Html.escape(compound) %>"><%= Html.escape(u.getCompound()) %></span></span>
                  </td>
                  <td class="num"><%= u.getLapsRun() %></td>
                  <td>
                    <div class="meter">
                      <div class="bar"><div class="fill <%= fill %>" style="width: <%= pct %>%"></div></div>
                      <span class="val"><%= used %> / <%= max %></span>
                    </div>
                  </td>
                  <td><span class="pill <%= "Retired".equals(u.getStatus()) ? "pill-gray" : "pill-green" %>"><%= Html.escape(u.getStatus()) %></span></td>
                </tr>
              <% } %>
              </tbody>
            </table>
          </div>
        <% } %>

        <hr class="divider">
        <p class="section-label">Record a tire set</p>

        <% if (tireSets.isEmpty()) { %>
          <p class="hint">
            Your team has no tire sets in service. A manager adds them on the Tire
            sets page.
          </p>
        <% } else { %>
          <form method="post" action="<%= ctx %>/app/session">
            <input type="hidden" name="sessionId" value="<%= s.getSessionId() %>">
            <input type="hidden" name="action" value="tires">
            <div class="form-grid">
              <div class="field">
                <label for="setNo">Tire set</label>
                <select id="setNo" name="setNo" required>
                  <% for (TireSet t : tireSets) { %>
                    <option value="<%= t.getSetNo() %>">
                      Set <%= t.getSetNo() %> - <%= Html.escape(t.getCompound()) %>
                      (<%= t.getHeatCycles() %>/<%= t.getMaxHeatCycles() %> cycles used)
                    </option>
                  <% } %>
                </select>
              </div>
              <div class="field">
                <label for="lapsRun">Laps run on this set</label>
                <input type="number" id="lapsRun" name="lapsRun" min="0" max="999" value="0" required>
              </div>
            </div>
            <button type="submit" class="btn btn-secondary">Record usage</button>
          </form>
        <% } %>
      </section>

      <%-- --------------------------- driver feedback ---------------------------- --%>
      <section class="card">
        <div class="card-head">
          <h2>Driver feedback</h2>
        </div>
        <form method="post" action="<%= ctx %>/app/session">
          <input type="hidden" name="sessionId" value="<%= s.getSessionId() %>">
          <input type="hidden" name="action" value="feedback">
          <div class="field">
            <textarea name="driverFeedback" rows="4" aria-label="Driver feedback"
                      placeholder="How did the car feel? Balance, grip, brakes..."><%= s.getDriverFeedback() == null ? "" : Html.escape(s.getDriverFeedback()) %></textarea>
          </div>
          <button type="submit" class="btn btn-secondary">Save feedback</button>
        </form>
      </section>

    </div>
  </div>

</main>

</body>
</html>
