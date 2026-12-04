<%--
    FR6 - the session list and the form that records a new one.
    Rendered only by SessionServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/fragments/weather.jsp" %>

<%!
    /* The weather a session can be recorded under. Free text let two people
       write the same weather two different ways, which then split the setup
       search results, so the form offers a fixed list instead. */
    static final String[] WEATHER_CHOICES = {
        "Clear", "Sunny", "Cloudy", "Overcast", "Light Rain", "Heavy Rain", "Hot", "Humid"
    };
%>
<%@ page import="java.util.List, cs157a.model.SessionRow, cs157a.model.Event,
                 cs157a.model.Car, cs157a.model.CarSetup, cs157a.model.DriverOption,
                 cs157a.util.Html" %>

<%
    @SuppressWarnings("unchecked")
    List<SessionRow> sessions = (List<SessionRow>) request.getAttribute("sessions");

    @SuppressWarnings("unchecked")
    List<Event> events = (List<Event>) request.getAttribute("events");

    @SuppressWarnings("unchecked")
    List<Car> cars = (List<Car>) request.getAttribute("cars");

    @SuppressWarnings("unchecked")
    List<DriverOption> drivers = (List<DriverOption>) request.getAttribute("drivers");

    @SuppressWarnings("unchecked")
    List<CarSetup> setups = (List<CarSetup>) request.getAttribute("setups");

    String error = (String) request.getAttribute("error");
    String added = request.getParameter("added");
    String ctx   = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Sessions</title>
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
      <span class="eyebrow">Engineering</span>
      <h1>Sessions</h1>
      <p class="subtitle">
        A session is one time the car goes out on track. Open a session to enter
        its lap times and record which tire set it ran.
      </p>
    </div>
    <a class="btn btn-primary" href="#record">
      Record a session
    </a>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } else if (added != null) { %>
    <div class="alert alert-success">
      Session added.
      <a href="<%= ctx %>/app/session?sessionId=<%= Html.escape(added) %>">Open it to enter lap times &rarr;</a>
    </div>
  <% } %>

  <section class="card flush">
    <div class="card-head">
      <h2>All sessions <span class="count"><%= sessions.size() %></span></h2>
    </div>

    <% if (sessions.isEmpty()) { %>
      <div class="empty">
        <b class="empty-title">No sessions recorded yet</b>
        <p>Add the first one with the form below.</p>
      </div>
    <% } else { %>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Date</th>
              <th>Event</th>
              <th>Driver / car</th>
              <th>Setup</th>
              <th>Weather</th>
              <th class="num">Laps</th>
              <th class="num">Best lap</th>
              <th class="right"></th>
            </tr>
          </thead>
          <tbody>
          <% for (SessionRow s : sessions) { %>
            <tr>
              <td class="nowrap">
                <span class="mono"><%= s.getSessionDate() %></span>
                <span class="sub"><%= Html.escape(s.getSessionType()) %></span>
              </td>
              <td class="nowrap">
                <span class="strong"><%= Html.escape(s.getEventName()) %></span>
                <span class="sub"><%= Html.escape(s.getTrackName()) %></span>
              </td>
              <td class="nowrap">
                <%= Html.escape(s.getDriverName()) %>
                <span class="sub mono"><%= Html.escape(s.getChassisNo()) %></span>
              </td>
              <td><%= s.getSetupName() == null ? "<span class=\"muted\">-</span>" : Html.escape(s.getSetupName()) %></td>
              <td><%= weatherTag(s.getWeather()) %></td>
              <td class="num"><%= s.getLapCount() %></td>
              <td class="num laptime"><%= s.getBestLapFormatted() %></td>
              <td class="right">
                <a class="btn btn-ghost btn-sm" href="<%= ctx %>/app/session?sessionId=<%= s.getSessionId() %>">Open &rarr;</a>
              </td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>

      <%-- Best lap per session as bars. Sessions with no laps yet are skipped. --%>
      <% double fastestRun = -1;
         for (SessionRow s2 : sessions) {
             if (s2.getBestLapSec() == null) continue;
             double v = s2.getBestLapSec().doubleValue();
             if (fastestRun < 0 || v < fastestRun) fastestRun = v;
         }
         if (fastestRun >= 0) {
             double widest = 0.25;
             for (SessionRow s2 : sessions) {
                 if (s2.getBestLapSec() == null) continue;
                 double g = s2.getBestLapSec().doubleValue() - fastestRun;
                 if (g > widest) widest = g;
             } %>
        <div class="chart">
          <h3>Best lap of each session</h3>
          <span class="chart-note">
            Each bar is the gap to the quickest lap your team has set. Sessions with no laps are left out.
          </span>
          <% for (SessionRow s2 : sessions) {
               if (s2.getBestLapSec() == null) continue;
               double  delta = s2.getBestLapSec().doubleValue() - fastestRun;
               boolean best  = delta == 0;
               long    pct   = Math.round(delta / widest * 100);
               String  cls   = best ? "is-best" : ""; %>
            <div class="chart-row <%= cls %>">
              <span class="chart-label"><%= s2.getSessionDate() %> <%= Html.escape(s2.getSessionType()) %></span>
              <span class="chart-track">
                <span class="chart-bar <%= cls %>" style="width: <%= pct %>%"></span>
              </span>
              <span class="chart-value"><%= best ? s2.getBestLapFormatted()
                                                 : String.format("+%.3f", delta) %></span>
            </div>
          <% } %>
        </div>
      <% } %>
    <% } %>
  </section>

  <section class="card invert" id="record">
    <div class="card-head">
      <div>
        <h2>Record a session</h2>
        <p class="sub">You can enter lap times and tire usage after it is saved.</p>
      </div>
    </div>

    <% if (events.isEmpty()) { %>
      <div class="alert alert-info">
        Your team has no events yet. A manager has to plan one first on the
        Events page.
      </div>
    <% } else if (drivers.isEmpty() || cars.isEmpty()) { %>
      <div class="alert alert-info">
        Your team needs at least one car and one driver before a session can be
        recorded.
      </div>
    <% } else { %>
      <form method="post" action="<%= ctx %>/app/sessions">
        <div class="form-grid three">
          <div class="field">
            <label for="eventId">Event</label>
            <select id="eventId" name="eventId" required>
              <option value="">Choose an event</option>
              <% for (Event e : events) { %>
                <option value="<%= e.getEventId() %>">
                  <%= Html.escape(e.getEventName()) %> (<%= Html.escape(e.getTrackName()) %>)
                </option>
              <% } %>
            </select>
          </div>
          <div class="field">
            <label for="carId">Car</label>
            <select id="carId" name="carId" required>
              <% for (Car c : cars) { %>
                <option value="<%= c.getCarId() %>">
                  <%= Html.escape(c.getChassisNo()) %> - <%= Html.escape(c.getModel()) %>
                </option>
              <% } %>
            </select>
          </div>
          <div class="field">
            <label for="driverUserId">Driver</label>
            <select id="driverUserId" name="driverUserId" required>
              <% for (DriverOption d : drivers) { %>
                <option value="<%= d.getUserId() %>">
                  #<%= d.getDriverNumber() %> <%= Html.escape(d.getDisplayName()) %>
                </option>
              <% } %>
            </select>
          </div>

          <div class="field">
            <label for="setupId">Setup <span class="optional">(optional)</span></label>
            <select id="setupId" name="setupId">
              <option value="">Not written down yet</option>
              <% for (CarSetup cs : setups) { %>
                <option value="<%= cs.getSetupId() %>">
                  <%= Html.escape(cs.getSetupName()) %> (<%= Html.escape(cs.getChassisNo()) %>)
                </option>
              <% } %>
            </select>
            <span class="hint">Not in the list? <a href="<%= ctx %>/app/car-setups">Write a new setup down</a> first.</span>
          </div>
          <div class="field">
            <label for="sessionType">Session type</label>
            <select id="sessionType" name="sessionType" required>
              <option value="Practice">Practice</option>
              <option value="Qualifying">Qualifying</option>
              <option value="Race">Race</option>
              <option value="Test">Test</option>
            </select>
          </div>
          <div class="field">
            <label for="sessionDate">Date</label>
            <%-- Starts on today, which is the date wanted almost every time. --%>
            <input type="date" id="sessionDate" name="sessionDate" required
                   value="<%= java.time.LocalDate.now() %>">
          </div>

          <div class="field">
            <label for="weather">Weather</label>
            <select id="weather" name="weather">
              <option value="">Not recorded</option>
              <% for (String w : WEATHER_CHOICES) { %>
                <option value="<%= w %>"><%= w %></option>
              <% } %>
            </select>
          </div>
          <div class="field">
            <label for="airTempC">Air temperature (&deg;C)</label>
            <input type="text" id="airTempC" name="airTempC" placeholder="21.5">
          </div>
          <div class="field span-all">
            <label for="driverFeedback">Driver feedback <span class="optional">(optional)</span></label>
            <textarea id="driverFeedback" name="driverFeedback" rows="3"
                      placeholder="Can be filled in after the session"></textarea>
          </div>
        </div>

        <div class="form-actions">
          <button type="submit" class="btn btn-primary">Record session</button>
          <span class="hint">
            The setup may be left empty. A session is often recorded before
            anybody has written the setup sheet down.
          </span>
        </div>
      </form>
    <% } %>
  </section>

</main>

</body>
</html>
