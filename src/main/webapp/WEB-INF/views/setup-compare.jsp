<%--
    Setup comparison. Rendered only by SetupCompareServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/views/fragments/weather.jsp" %>
<%@ page import="java.util.List, java.math.BigDecimal, cs157a.model.CarSetup,
                 cs157a.model.SetupCompareRow, cs157a.util.Html" %>

<%!
    /** A setting for the table: the value, or a dash when it was never written down. */
    static String val(BigDecimal v) {
        return v == null ? "<span class=\"muted\">-</span>" : v.stripTrailingZeros().toPlainString();
    }

    /** B minus A for one setting, or null when either side is missing or they are equal. */
    static String diff(BigDecimal a, BigDecimal b) {
        if (a == null || b == null || a.compareTo(b) == 0) return null;
        BigDecimal d = b.subtract(a).stripTrailingZeros();
        return (d.signum() > 0 ? "+" : "") + d.toPlainString();
    }

    /** True when the two values differ, counting "one is missing" as a difference. */
    static boolean changed(Object a, Object b) {
        if (a == null) return b != null;
        if (a instanceof BigDecimal && b instanceof BigDecimal) {
            return ((BigDecimal) a).compareTo((BigDecimal) b) != 0;
        }
        return !a.equals(b);
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<CarSetup> setups = (List<CarSetup>) request.getAttribute("setups");

    @SuppressWarnings("unchecked")
    List<SetupCompareRow> rows = (List<SetupCompareRow>) request.getAttribute("rows");

    CarSetup a = (CarSetup) request.getAttribute("setupA");
    CarSetup b = (CarSetup) request.getAttribute("setupB");

    String selA  = (String) request.getAttribute("selectedA");
    String selB  = (String) request.getAttribute("selectedB");
    String error = (String) request.getAttribute("error");
    String ctx   = request.getContextPath();

    if (selA == null) { selA = ""; }
    if (selB == null) { selB = ""; }

    // The setting rows: { label, unit, A value, B value }.
    Object[][] settings = null;
    int changedCount = 0;
    if (a != null && b != null) {
        settings = new Object[][] {
            { "Front wing",    "deg", a.getFrontWingAngle(),  b.getFrontWingAngle()  },
            { "Rear wing",     "deg", a.getRearWingAngle(),   b.getRearWingAngle()   },
            { "Ride height",   "mm",  a.getRideHeightMm(),    b.getRideHeightMm()    },
            { "Tire pressure", "psi", a.getTirePressurePsi(), b.getTirePressurePsi() },
            { "Spring rate",   "",    a.getSpringRate(),      b.getSpringRate()      },
        };
        for (Object[] s : settings) {
            if (changed(s[2], s[3])) changedCount++;
        }
    }

    // Head-to-head tally over the track/weather rows where both setups ran.
    int aWins = 0, bWins = 0, both = 0;
    if (rows != null) {
        for (SetupCompareRow r : rows) {
            if (!r.isBoth()) continue;
            both++;
            if ("A".equals(r.getFaster())) aWins++;
            if ("B".equals(r.getFaster())) bWins++;
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Compare setups</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="compare"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Engineering</span>
      <h1>Compare setups</h1>
      <p class="subtitle">
        Two setups side by side: which settings changed, and the lap times each one
        produced at the same track in the same weather.
      </p>
    </div>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } %>

  <section class="card">
    <% if (setups.size() < 2) { %>
      <div class="empty">
        <b class="empty-title">Not enough setups</b>
        <p>Your team needs at least two saved setups to compare.</p>
      </div>
    <% } else { %>
      <form method="get" action="<%= ctx %>/app/setup-compare" class="filter-bar">
        <% String[][] sides = { { "a", "Setup A", selA }, { "b", "Setup B", selB } };
           for (String[] side : sides) { %>
          <div class="field">
            <label for="<%= side[0] %>"><%= side[1] %></label>
            <select id="<%= side[0] %>" name="<%= side[0] %>" required>
              <option value="">Choose a setup</option>
              <% String group = null;
                 for (CarSetup s : setups) {
                   if (!s.getChassisNo().equals(group)) {
                     if (group != null) { %></optgroup><% }
                     group = s.getChassisNo(); %>
                     <optgroup label="<%= Html.escape(group) %>">
                <% } %>
                <option value="<%= s.getSetupId() %>" <%= String.valueOf(s.getSetupId()).equals(side[2]) ? "selected" : "" %>>
                  <%= Html.escape(s.getSetupName()) %>
                </option>
              <% }
                 if (group != null) { %></optgroup><% } %>
            </select>
          </div>
        <% } %>
        <button type="submit" class="btn btn-primary">Compare</button>
        <% if (a != null && b != null) { %>
          <a class="btn btn-ghost" href="<%= ctx %>/app/setup-compare?a=<%= b.getSetupId() %>&b=<%= a.getSetupId() %>">Swap A and B</a>
        <% } %>
      </form>
    <% } %>
  </section>

  <% if (a != null && b != null) { %>

  <div class="stats">
    <div class="stat">
      <span class="label">Settings changed</span>
      <span class="value"><%= changedCount %><small> / <%= settings.length %></small></span>
    </div>
    <div class="stat">
      <span class="label">Head-to-head conditions</span>
      <span class="value"><%= both %></span>
    </div>
    <div class="stat <%= aWins > bWins ? "fastest" : "" %>">
      <span class="label">A quicker</span>
      <span class="value"><%= aWins %></span>
    </div>
    <div class="stat <%= bWins > aWins ? "fastest" : "" %>">
      <span class="label">B quicker</span>
      <span class="value"><%= bWins %></span>
    </div>
  </div>

  <%-- ------------------------------ settings ------------------------------ --%>
  <section class="card flush">
    <div class="card-head">
      <div>
        <h2>Settings</h2>
        <p class="sub">Changed rows are highlighted. The last column is B minus A.</p>
      </div>
    </div>
    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Setting</th>
            <th class="num">A &middot; <%= Html.escape(a.getSetupName()) %></th>
            <th class="num">B &middot; <%= Html.escape(b.getSetupName()) %></th>
            <th class="num">Change</th>
          </tr>
        </thead>
        <tbody>
          <tr class="<%= changed(a.getChassisNo(), b.getChassisNo()) ? "is-selected" : "" %>">
            <td class="strong">Car</td>
            <td class="num"><span class="tag"><%= Html.escape(a.getChassisNo()) %></span></td>
            <td class="num"><span class="tag"><%= Html.escape(b.getChassisNo()) %></span></td>
            <td class="num muted"><%= changed(a.getChassisNo(), b.getChassisNo()) ? "different car" : "" %></td>
          </tr>
          <% for (Object[] s : settings) {
               BigDecimal va = (BigDecimal) s[2], vb = (BigDecimal) s[3];
               boolean ch = changed(va, vb);
               String  d  = diff(va, vb); %>
            <tr class="<%= ch ? "is-selected" : "" %>">
              <td class="strong"><%= s[0] %> <span class="muted"><%= s[1] %></span></td>
              <td class="num mono"><%= val(va) %></td>
              <td class="num mono"><%= val(vb) %></td>
              <td class="num mono <%= ch ? "" : "muted" %>"><%= d != null ? d : (ch ? "?" : "same") %></td>
            </tr>
          <% } %>
          <tr>
            <td class="strong">Notes</td>
            <td class="sub-cell"><%= a.getNotes() == null ? "<span class=\"muted\">-</span>" : Html.escape(a.getNotes()) %></td>
            <td class="sub-cell"><%= b.getNotes() == null ? "<span class=\"muted\">-</span>" : Html.escape(b.getNotes()) %></td>
            <td></td>
          </tr>
        </tbody>
      </table>
    </div>
  </section>

  <%-- ----------------------------- lap times ------------------------------ --%>
  <section class="card flush">
    <div class="card-head">
      <div>
        <h2>Lap times <span class="count"><%= rows.size() %></span></h2>
        <p class="sub">
          Valid laps only, grouped by track and weather. A difference is shown only
          where both setups ran in the same conditions. Negative means B was quicker.
        </p>
      </div>
    </div>

    <% if (rows.isEmpty()) { %>
      <div class="empty">
        <b class="empty-title">Neither setup has any valid laps</b>
        <p>Lap times appear here once sessions run with these setups.</p>
      </div>
    <% } else { %>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Track</th>
              <th>Weather</th>
              <th class="num">A best</th>
              <th class="num">B best</th>
              <th class="num">B &minus; A</th>
              <th class="num">A average</th>
              <th class="num">B average</th>
              <th class="num">B &minus; A</th>
              <th class="num">Laps A / B</th>
            </tr>
          </thead>
          <tbody>
          <% for (SetupCompareRow r : rows) {
               String faster = r.getFaster(); %>
            <tr class="<%= r.isBoth() ? "" : "is-dim" %>">
              <td class="strong"><%= Html.escape(r.getTrackName()) %></td>
              <td><%= weatherTag(r.getWeather()) %></td>
              <td class="num laptime <%= "A".equals(faster) ? "is-faster" : "" %>"><%= r.getABestFormatted() %></td>
              <td class="num laptime <%= "B".equals(faster) ? "is-faster" : "" %>"><%= r.getBBestFormatted() %></td>
              <td class="num mono strong"><%= r.getBestDeltaFormatted() %></td>
              <td class="num mono"><%= r.getAAvgFormatted() %></td>
              <td class="num mono"><%= r.getBAvgFormatted() %></td>
              <td class="num mono"><%= r.getAvgDeltaFormatted() %></td>
              <td class="num"><%= r.getALaps() %> / <%= r.getBLaps() %></td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
      <p class="card-foot">
        <% if (both == 0) { %>
          These two setups never ran at the same track in the same weather, so there is
          no like-for-like lap time to compare. The dimmed rows show each one on its own.
        <% } else { %>
          Dimmed rows are conditions only one of the setups ran in.
        <% } %>
      </p>
    <% } %>
  </section>

  <% } %>

</main>

</body>
</html>
