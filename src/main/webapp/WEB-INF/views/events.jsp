<%--
    FR5 - the team calendar. Rendered only by EventServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/fragments/weather.jsp" %>
<%@ page import="java.util.List, cs157a.model.Event, cs157a.model.SessionSummary,
                 cs157a.model.Track, cs157a.util.Html" %>

<%
    @SuppressWarnings("unchecked")
    List<Event> events = (List<Event>) request.getAttribute("events");

    @SuppressWarnings("unchecked")
    List<Track> tracks = (List<Track>) request.getAttribute("tracks");

    @SuppressWarnings("unchecked")
    List<SessionSummary> sessions = (List<SessionSummary>) request.getAttribute("sessions");

    Event  selected = (Event)  request.getAttribute("selectedEvent");
    String error    = (String) request.getAttribute("error");
    String added    = request.getParameter("added");
    String ctx      = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Events</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="events"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Manage your team</span>
      <h1>Team calendar</h1>
      <p class="subtitle">Race weekends and test days. Open an event to see the sessions recorded there.</p>
    </div>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } else if (added != null) { %>
    <div class="alert alert-success">Event added.</div>
  <% } %>

  <div class="split">

    <div class="stack">
      <section class="card flush">
        <div class="card-head">
          <h2>Events <span class="count"><%= events.size() %></span></h2>
        </div>

        <% if (events.isEmpty()) { %>
          <div class="empty">
            <b class="empty-title">No events planned yet</b>
            <p>Add the first one with the form.</p>
          </div>
        <% } else { %>
          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Event</th>
                  <th>Start</th>
                  <th>End</th>
                  <th>Type</th>
                  <th class="right"></th>
                </tr>
              </thead>
              <tbody>
              <% for (Event e : events) {
                   boolean isSel = selected != null && selected.getEventId() == e.getEventId();
                   boolean race  = "Race Weekend".equals(e.getEventType()); %>
                <tr class="<%= isSel ? "is-selected" : "" %>">
                  <td>
                    <span class="strong"><%= Html.escape(e.getEventName()) %></span>
                    <span class="sub"><%= Html.escape(e.getTrackName()) %></span>
                  </td>
                  <td class="mono"><%= e.getStartDate() %></td>
                  <td class="mono"><%= e.getEndDate() %></td>
                  <td><span class="pill no-dot <%= race ? "pill-accent" : "pill-blue" %>"><%= Html.escape(e.getEventType()) %></span></td>
                  <td class="right">
                    <a class="btn <%= isSel ? "btn-secondary" : "btn-ghost" %> btn-sm"
                       href="<%= ctx %>/app/events?eventId=<%= e.getEventId() %>">Sessions &rarr;</a>
                  </td>
                </tr>
              <% } %>
              </tbody>
            </table>
          </div>
        <% } %>
      </section>

      <% if (selected != null) { %>
      <section class="card flush" id="sessions">
        <div class="card-head">
          <div>
            <h2>Sessions at <%= Html.escape(selected.getEventName()) %>
              <span class="count"><%= sessions.size() %></span></h2>
            <p class="sub">
              <%= Html.escape(selected.getTrackName()) %> &middot;
              <%= selected.getStartDate() %> to <%= selected.getEndDate() %>
            </p>
          </div>
          <a class="btn btn-ghost btn-sm" href="<%= ctx %>/app/events">Close</a>
        </div>

        <% if (sessions.isEmpty()) { %>
          <div class="empty"><p>No sessions have been recorded at this event yet.</p></div>
        <% } else { %>
          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Date</th>
                  <th>Type</th>
                  <th>Driver</th>
                  <th>Car</th>
                  <th>Weather</th>
                </tr>
              </thead>
              <tbody>
              <% for (SessionSummary s : sessions) { %>
                <tr>
                  <td class="mono"><%= s.getSessionDate() %></td>
                  <td><span class="pill no-dot pill-gray"><%= Html.escape(s.getSessionType()) %></span></td>
                  <td class="strong"><%= Html.escape(s.getDriverName()) %></td>
                  <td><span class="tag"><%= Html.escape(s.getChassisNo()) %></span></td>
                  <td><%= weatherTag(s.getWeather()) %></td>
                </tr>
              <% } %>
              </tbody>
            </table>
          </div>
        <% } %>
      </section>
      <% } %>
    </div>

    <aside class="card">
      <div class="card-head">
        <h2>Plan an event</h2>
      </div>

      <form method="post" action="<%= ctx %>/app/events">
        <div class="field">
          <label for="eventName">Event name</label>
          <input type="text" id="eventName" name="eventName" maxlength="100" required
                 placeholder="Laguna Seca Spring Test">
        </div>
        <div class="field">
          <label for="trackId">Track</label>
          <select id="trackId" name="trackId" required>
            <option value="">Choose a track</option>
            <% for (Track t : tracks) { %>
              <option value="<%= t.getTrackId() %>">
                <%= Html.escape(t.getTrackName()) %> (<%= Html.escape(t.getLocation()) %>)
              </option>
            <% } %>
          </select>
        </div>
        <div class="form-grid">
          <div class="field">
            <label for="startDate">Start date</label>
            <input type="date" id="startDate" name="startDate" required>
          </div>
          <div class="field">
            <label for="endDate">End date</label>
            <input type="date" id="endDate" name="endDate" required>
          </div>
        </div>
        <div class="field">
          <label for="eventType">Type</label>
          <select id="eventType" name="eventType">
            <option value="Race Weekend">Race Weekend</option>
            <option value="Test Day">Test Day</option>
          </select>
        </div>
        <button type="submit" class="btn btn-primary btn-block">Add event</button>
      </form>
    </aside>

  </div>

</main>

</body>
</html>
