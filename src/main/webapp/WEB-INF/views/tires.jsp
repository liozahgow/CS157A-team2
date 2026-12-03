<%--
    FR4 - the tire inventory. Rendered only by TireSetServlet.

    tire_sets is a weak entity: the set number is only unique inside the team,
    so the table shows "Set 1", "Set 2" and so on per team, not a global id.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List, cs157a.model.TireSet, cs157a.util.Html" %>

<%
    @SuppressWarnings("unchecked")
    List<TireSet> sets = (List<TireSet>) request.getAttribute("sets");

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
  <title>Pitwall - Tire sets</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="tires"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Manage your team</span>
      <h1>Tire sets</h1>
      <p class="subtitle">Each session a set runs counts as one heat cycle. A set is retired automatically when it hits its limit.</p>
    </div>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } else if (added != null) { %>
    <div class="alert alert-success">Added as set number <%= Html.escape(added) %>.</div>
  <% } %>

  <div class="stack">

    <section class="card flush">
      <div class="card-head">
        <h2>Inventory <span class="count"><%= sets.size() %></span></h2>
        <% if (includeRetired) { %>
          <a class="switch on" href="<%= ctx %>/app/tires"><span class="track"></span>Show retired sets</a>
        <% } else { %>
          <a class="switch" href="<%= ctx %>/app/tires?retired=1"><span class="track"></span>Show retired sets</a>
        <% } %>
      </div>

      <% if (sets.isEmpty()) { %>
        <div class="empty">
          <b class="empty-title">No tire sets yet</b>
          <p>Add the first one with the form.</p>
        </div>
      <% } else { %>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Set</th>
                <th>Compound</th>
                <th>Size</th>
                <th>Received</th>
                <th>Heat cycles</th>
                <th class="num">Left</th>
                <th>Status</th>
                <th class="right"></th>
              </tr>
            </thead>
            <tbody>
            <% for (TireSet t : sets) {
                 boolean retired = "Retired".equals(t.getStatus());
                 int max  = t.getMaxHeatCycles();
                 int used = t.getHeatCycles();
                 int pct  = max <= 0 ? 0 : Math.min(100, used * 100 / max);
                 String fill = t.getRemainingCycles() <= 0 ? "full" : t.isNearLimit() ? "warn" : "";
                 String compound = t.getCompound() == null ? "" : t.getCompound().toLowerCase(); %>
              <tr class="<%= retired ? "is-dim" : "" %>">
                <td class="strong mono">#<%= t.getSetNo() %></td>
                <td><span class="compound <%= Html.escape(compound) %>"><%= Html.escape(t.getCompound()) %></span></td>
                <td class="mono"><%= Html.escape(t.getTireSize()) %></td>
                <td class="muted mono"><%= t.getReceivedDate() == null ? "-" : t.getReceivedDate().toString() %></td>
                <td>
                  <div class="meter">
                    <div class="bar"><div class="fill <%= fill %>" style="width: <%= pct %>%"></div></div>
                    <span class="val"><%= used %> / <%= max %></span>
                  </div>
                </td>
                <td class="num">
                  <% if (t.isNearLimit()) { %>
                    <span class="pill pill-amber no-dot"><%= t.getRemainingCycles() %> left</span>
                  <% } else { %>
                    <%= t.getRemainingCycles() %>
                  <% } %>
                </td>
                <td>
                  <% String st = t.getStatus();
                     String pill = retired ? "pill-gray" : "New".equals(st) ? "pill-blue" : "pill-green"; %>
                  <span class="pill <%= pill %>"><%= Html.escape(st) %></span>
                </td>
                <td class="right">
                  <form method="post" action="<%= ctx %>/app/tires" class="inline-form">
                    <input type="hidden" name="setNo" value="<%= t.getSetNo() %>">
                    <input type="hidden" name="action" value="<%= retired ? "reactivate" : "retire" %>">
                    <% if (retired) { %>
                      <button type="submit" class="btn btn-success btn-sm">Put back in use</button>
                    <% } else { %>
                      <button type="submit" class="btn btn-danger btn-sm">Retire</button>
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

    <section class="card invert">
      <div class="card-head">
        <div>
          <h2>Add a tire set</h2>
          <p class="sub">
            The set number is assigned automatically: a team numbers its own sets
            from 1 upwards. A new set starts at zero heat cycles.
          </p>
        </div>
      </div>

      <form method="post" action="<%= ctx %>/app/tires" class="filter-bar five">
        <div class="field">
          <label for="compound">Compound</label>
          <select id="compound" name="compound" required>
            <option value="">Choose a compound</option>
            <option value="Soft">Soft</option>
            <option value="Medium">Medium</option>
            <option value="Hard">Hard</option>
            <option value="Wet">Wet</option>
          </select>
        </div>
        <div class="field">
          <label for="tireSize">Size <span class="optional">(optional)</span></label>
          <input type="text" id="tireSize" name="tireSize" maxlength="50"
                 placeholder="205/50R15">
        </div>
        <div class="field">
          <label for="receivedDate">Received</label>
          <input type="date" id="receivedDate" name="receivedDate">
        </div>
        <div class="field">
          <label for="maxHeatCycles">Max heat cycles</label>
          <input type="number" id="maxHeatCycles" name="maxHeatCycles"
                 min="1" max="99" value="8" required>
        </div>
        <button type="submit" class="btn btn-primary">Add tire set</button>
      </form>
    </section>

  </div>

</main>

</body>
</html>
