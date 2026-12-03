<%--
    FR4 - the cars a team owns. Rendered only by CarServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List, cs157a.model.Car, cs157a.util.Html" %>

<%
    @SuppressWarnings("unchecked")
    List<Car> cars = (List<Car>) request.getAttribute("cars");

    boolean includeRetired = (Boolean) request.getAttribute("includeRetired");
    String  error          = (String)  request.getAttribute("error");
    String  added          = request.getParameter("added");
    String  ctx            = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Cars</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="cars"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Manage your team</span>
      <h1>Cars</h1>
      <p class="subtitle">The chassis your team runs. Retire a car instead of deleting it, so old sessions stay readable.</p>
    </div>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } else if (added != null) { %>
    <div class="alert alert-success">Car added.</div>
  <% } %>

  <div class="split">

    <section class="card flush">
      <div class="card-head">
        <h2>Fleet <span class="count"><%= cars.size() %></span></h2>
        <% if (includeRetired) { %>
          <a class="switch on" href="<%= ctx %>/app/cars"><span class="track"></span>Show retired cars</a>
        <% } else { %>
          <a class="switch" href="<%= ctx %>/app/cars?retired=1"><span class="track"></span>Show retired cars</a>
        <% } %>
      </div>

      <% if (cars.isEmpty()) { %>
        <div class="empty">
          <b class="empty-title">No cars yet</b>
          <p>Add the first one with the form.</p>
        </div>
      <% } else { %>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Chassis no</th>
                <th>Model</th>
                <th>Class</th>
                <th>Status</th>
                <th class="right"></th>
              </tr>
            </thead>
            <tbody>
            <% for (Car c : cars) { %>
              <tr class="<%= c.isActive() ? "" : "is-dim" %>">
                <td><span class="tag"><%= Html.escape(c.getChassisNo()) %></span></td>
                <td class="strong"><%= Html.escape(c.getModel()) %></td>
                <td><%= Html.escape(c.getCarClass()) %></td>
                <td>
                  <% if (c.isActive()) { %>
                    <span class="pill pill-green">In service</span>
                  <% } else { %>
                    <span class="pill pill-gray">Retired</span>
                  <% } %>
                </td>
                <td class="right">
                  <form method="post" action="<%= ctx %>/app/cars" class="inline-form">
                    <input type="hidden" name="carId" value="<%= c.getCarId() %>">
                    <input type="hidden" name="action" value="<%= c.isActive() ? "retire" : "reactivate" %>">
                    <% if (c.isActive()) { %>
                      <button type="submit" class="btn btn-danger btn-sm">Retire</button>
                    <% } else { %>
                      <button type="submit" class="btn btn-success btn-sm">Put back in service</button>
                    <% } %>
                  </form>
                </td>
              </tr>
            <% } %>
            </tbody>
          </table>
        </div>
      <% } %>
    </section>

    <aside class="card">
      <div class="card-head">
        <h2>Add a car</h2>
      </div>

      <form method="post" action="<%= ctx %>/app/cars">
        <div class="field">
          <label for="chassisNo">Chassis number</label>
          <input type="text" id="chassisNo" name="chassisNo" maxlength="50" required>
        </div>
        <div class="field">
          <label for="model">Model</label>
          <input type="text" id="model" name="model" maxlength="100" required
                 placeholder="Mazda MX-5 NC">
        </div>
        <div class="field">
          <label for="carClass">Class</label>
          <input type="text" id="carClass" name="carClass" maxlength="50" required
                 placeholder="Spec Miata">
        </div>
        <button type="submit" class="btn btn-primary btn-block">Add car</button>
      </form>

      <p class="card-foot">
        A car is never deleted. Retiring it keeps the old sessions and lap times
        readable.
      </p>
    </aside>

  </div>

</main>

</body>
</html>
