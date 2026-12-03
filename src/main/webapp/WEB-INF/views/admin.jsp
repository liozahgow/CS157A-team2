<%--
    FR10 - team approval. Rendered only by AdminServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List, cs157a.model.Team, cs157a.util.Html" %>

<%
    @SuppressWarnings("unchecked")
    List<Team> teams = (List<Team>) request.getAttribute("teams");

    String error = (String) request.getAttribute("error");
    String done  = request.getParameter("done");
    String ctx   = request.getContextPath();

    int pending = 0, approved = 0, suspended = 0;
    for (Team t : teams) {
        if ("Pending".equals(t.getStatus()))   { pending++; }
        if ("Approved".equals(t.getStatus()))  { approved++; }
        if ("Suspended".equals(t.getStatus())) { suspended++; }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Team approval</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="admin"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Administration</span>
      <h1>Team approval</h1>
      <p class="subtitle">
        A team is created as Pending when a manager signs up. Approving it lets
        the team be used; suspending it stops the team again. The administrator
        belongs to no team and never looks at a team's engineering data.
      </p>
    </div>
  </div>

  <div class="stats">
    <div class="stat"><span class="label">Teams</span><span class="value"><%= teams.size() %></span></div>
    <div class="stat accent"><span class="label">Waiting for approval</span><span class="value"><%= pending %></span></div>
    <div class="stat"><span class="label">Approved</span><span class="value"><%= approved %></span></div>
    <div class="stat"><span class="label">Suspended</span><span class="value"><%= suspended %></span></div>
  </div>

  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } else if (done != null) { %>
    <div class="alert alert-success">Status changed to <%= Html.escape(done) %>.</div>
  <% } %>

  <section class="card flush">
    <div class="card-head">
      <h2>All teams <span class="count"><%= teams.size() %></span></h2>
    </div>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Team</th>
            <th>Series</th>
            <th>Invite code</th>
            <th class="num">Members</th>
            <th>Status</th>
            <th>Created</th>
            <th class="right">Actions</th>
          </tr>
        </thead>
        <tbody>
        <% for (Team t : teams) {
             String st = t.getStatus();
             String pill = "Approved".equals(st) ? "pill-green" : "Pending".equals(st) ? "pill-amber" : "pill-red"; %>
          <tr>
            <td class="strong"><%= Html.escape(t.getTeamName()) %></td>
            <td><%= Html.escape(t.getSeries()) %></td>
            <td><span class="tag"><%= Html.escape(t.getInviteCode()) %></span></td>
            <td class="num"><%= t.getMemberCount() %></td>
            <td><span class="pill <%= pill %>"><%= Html.escape(st) %></span></td>
            <td class="muted"><%= t.getCreatedAt() %></td>
            <td>
              <div class="actions">
                <% if (!"Approved".equals(st)) { %>
                  <form method="post" action="<%= ctx %>/app/admin" class="inline-form">
                    <input type="hidden" name="teamId" value="<%= t.getTeamId() %>">
                    <input type="hidden" name="action" value="approve">
                    <button type="submit" class="btn btn-success btn-sm">Approve</button>
                  </form>
                <% } %>
                <% if (!"Suspended".equals(st)) { %>
                  <form method="post" action="<%= ctx %>/app/admin" class="inline-form">
                    <input type="hidden" name="teamId" value="<%= t.getTeamId() %>">
                    <input type="hidden" name="action" value="suspend">
                    <button type="submit" class="btn btn-danger btn-sm">Suspend</button>
                  </form>
                <% } %>
              </div>
            </td>
          </tr>
        <% } %>
        </tbody>
      </table>
    </div>
  </section>

</main>

</body>
</html>
