<%--
    FR6 - the team's car setups and the form to save a new one.
    Rendered only by CarSetupServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List, java.util.Map, java.math.BigDecimal,
                 cs157a.model.Car, cs157a.model.CarSetup, cs157a.util.Html" %>

<%!
    static String num(BigDecimal v) {
        return v == null ? "<span class=\"muted\">-</span>" : v.stripTrailingZeros().toPlainString();
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<Car> cars = (List<Car>) request.getAttribute("cars");

    @SuppressWarnings("unchecked")
    List<CarSetup> setups = (List<CarSetup>) request.getAttribute("setups");

    @SuppressWarnings("unchecked")
    Map<String, String> form = (Map<String, String>) request.getAttribute("form");

    CarSetup copiedFrom = (CarSetup) request.getAttribute("copiedFrom");
    Integer  createdId  = (Integer) request.getAttribute("createdId");
    String   notice     = (String) request.getAttribute("notice");
    String   error      = (String) request.getAttribute("error");
    String   ctx        = request.getContextPath();

    String selCar = form.get("carId") == null ? "" : form.get("carId");
%>
<%!
    /** A form value, escaped for an attribute, "" when absent. */
    static String f(Map<String, String> form, String key) {
        String v = form.get(key);
        return v == null ? "" : Html.escape(v);
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Car setups</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="carsetups"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Engineering</span>
      <h1>Car setups</h1>
      <p class="subtitle">
        Every setup your team has written down, how often it has run and the best lap
        it produced. Save a new one here, or copy an existing one and change what you need.
      </p>
    </div>
  </div>

  <% if (notice != null) { %>
    <div class="alert alert-success"><%= Html.escape(notice) %></div>
  <% } %>
  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } %>

  <div class="split">

    <%-- ------------------------------ the list ------------------------------ --%>
    <section class="card flush">
      <div class="card-head">
        <h2>Setups <span class="count"><%= setups.size() %></span></h2>
      </div>

      <% if (setups.isEmpty()) { %>
        <div class="empty">
          <b class="empty-title">No setups yet</b>
          <p>Write the first one down with the form.</p>
        </div>
      <% } else { %>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Setup</th>
                <th class="num">F wing</th>
                <th class="num">R wing</th>
                <th class="num">Ride ht</th>
                <th class="num">Pressure</th>
                <th class="num">Spring</th>
                <th class="num">Sessions</th>
                <th class="num">Best lap</th>
                <th class="right"></th>
              </tr>
            </thead>
            <tbody>
            <% String car = null;
               for (CarSetup s : setups) {
                 boolean isNew = createdId != null && createdId == s.getSetupId();
                 if (!s.getChassisNo().equals(car)) {
                   car = s.getChassisNo(); %>
              <tr class="group-row">
                <td colspan="9"><span class="tag"><%= Html.escape(car) %></span></td>
              </tr>
            <%   } %>
              <tr class="<%= isNew ? "is-selected" : "" %>">
                <td>
                  <span class="strong"><%= Html.escape(s.getSetupName()) %></span>
                  <% if (isNew) { %>&nbsp;<span class="pill pill-accent no-dot">New</span><% } %>
                  <% if (s.getNotes() != null) { %>
                    <span class="sub"><%= Html.escape(s.getNotes()) %></span>
                  <% } %>
                </td>
                <td class="num mono"><%= num(s.getFrontWingAngle()) %></td>
                <td class="num mono"><%= num(s.getRearWingAngle()) %></td>
                <td class="num mono"><%= num(s.getRideHeightMm()) %></td>
                <td class="num mono"><%= num(s.getTirePressurePsi()) %></td>
                <td class="num mono"><%= num(s.getSpringRate()) %></td>
                <td class="num <%= s.getSessionCount() == 0 ? "muted" : "" %>"><%= s.getSessionCount() %></td>
                <td class="num laptime"><%= s.getBestLapFormatted() %></td>
                <td class="right nowrap">
                  <a class="btn btn-ghost btn-sm" href="<%= ctx %>/app/car-setups?copy=<%= s.getSetupId() %>">Copy</a>
                  <a class="btn btn-ghost btn-sm" href="<%= ctx %>/app/setup-compare?a=<%= s.getSetupId() %>">Compare</a>
                </td>
              </tr>
            <% } %>
            </tbody>
          </table>
        </div>
        <p class="card-foot">
          Wing angles in degrees, ride height in mm, tire pressure in psi. Best lap counts
          valid laps only. A setup is never edited or deleted, because old sessions point at
          it: copy it to make a changed version.
        </p>
      <% } %>
    </section>

    <%-- ------------------------------ the form ------------------------------ --%>
    <aside class="card">
      <div class="card-head">
        <div>
          <h2><%= copiedFrom != null ? "Copy a setup" : "New setup" %></h2>
          <% if (copiedFrom != null) { %>
            <p class="sub">Starting from <b><%= Html.escape(copiedFrom.getSetupName()) %></b>.
              <a href="<%= ctx %>/app/car-setups">Start blank</a></p>
          <% } %>
        </div>
      </div>

      <% if (cars.isEmpty()) { %>
        <div class="empty">
          <p>Your team has no cars in service. A manager can add one on the Cars page.</p>
        </div>
      <% } else { %>
      <form method="post" action="<%= ctx %>/app/car-setups">
        <div class="field">
          <label for="carId">Car</label>
          <select id="carId" name="carId" required>
            <option value="">Choose a car</option>
            <% for (Car c : cars) { %>
              <option value="<%= c.getCarId() %>" <%= String.valueOf(c.getCarId()).equals(selCar) ? "selected" : "" %>>
                <%= Html.escape(c.getChassisNo()) %> &middot; <%= Html.escape(c.getModel()) %>
              </option>
            <% } %>
          </select>
        </div>
        <div class="field">
          <label for="setupName">Name</label>
          <input type="text" id="setupName" name="setupName" maxlength="100" required
                 value="<%= f(form, "setupName") %>" placeholder="Laguna Race Trim">
        </div>
        <div class="field-pair">
          <div class="field">
            <label for="frontWing">Front wing <span class="optional">deg</span></label>
            <input type="number" id="frontWing" name="frontWing" step="0.01" min="-90" max="90"
                   value="<%= f(form, "frontWing") %>">
          </div>
          <div class="field">
            <label for="rearWing">Rear wing <span class="optional">deg</span></label>
            <input type="number" id="rearWing" name="rearWing" step="0.01" min="-90" max="90"
                   value="<%= f(form, "rearWing") %>">
          </div>
          <div class="field">
            <label for="rideHeight">Ride height <span class="optional">mm</span></label>
            <input type="number" id="rideHeight" name="rideHeight" step="0.01" min="0" max="500"
                   value="<%= f(form, "rideHeight") %>">
          </div>
          <div class="field">
            <label for="pressure">Tire pressure <span class="optional">psi</span></label>
            <input type="number" id="pressure" name="pressure" step="0.01" min="0" max="100"
                   value="<%= f(form, "pressure") %>">
          </div>
          <div class="field">
            <label for="springRate">Spring rate</label>
            <input type="number" id="springRate" name="springRate" step="0.01" min="0" max="999999.99"
                   value="<%= f(form, "springRate") %>">
          </div>
        </div>
        <div class="field">
          <label for="notes">Notes <span class="optional">(optional)</span></label>
          <textarea id="notes" name="notes" rows="3" maxlength="2000"
                    placeholder="What this setup is for, and how it behaves"><%= f(form, "notes") %></textarea>
        </div>
        <button type="submit" class="btn btn-primary btn-block">Save setup</button>
      </form>
      <p class="card-foot">
        Settings you leave empty are saved as "not written down".
      </p>
      <% } %>
    </aside>

  </div>

</main>

</body>
</html>
