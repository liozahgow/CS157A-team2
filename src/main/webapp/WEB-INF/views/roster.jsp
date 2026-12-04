<%--
    FR3 - the team roster. Rendered only by RosterServlet.
    Keep scriptlets in plain old Java: Tomcat compiles JSPs at an older Java level.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List, cs157a.model.RosterMember, cs157a.util.Html" %>

<%
    boolean showInactive = (Boolean) request.getAttribute("showInactive");

    @SuppressWarnings("unchecked")
    List<RosterMember> members = (List<RosterMember>) request.getAttribute("members");

    String ctx    = request.getContextPath();
    String notice = (String) request.getAttribute("notice");
    String error  = (String) request.getAttribute("error");
    int    myId   = ((cs157a.model.User) session.getAttribute("user")).getUserId();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Team roster</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="roster"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <span class="eyebrow">Manage your team</span>
      <h1>Team roster</h1>
      <p class="subtitle">
        Everyone on your team. Drivers and engineers join with your team's invite code.
        Deactivating a member stops them logging in but keeps all their sessions and laps.
      </p>
    </div>
  </div>

  <% if (notice != null) { %>
    <div class="alert alert-success"><%= Html.escape(notice) %></div>
  <% } %>
  <% if (error != null) { %>
    <div class="alert alert-error"><%= Html.escape(error) %></div>
  <% } %>

  <section class="card flush">
    <div class="card-head">
      <h2>Members <span class="count"><%= members.size() %></span></h2>
      <% if (showInactive) { %>
        <a class="switch on" href="<%= ctx %>/app/roster"><span class="track"></span>Show members who left</a>
      <% } else { %>
        <a class="switch" href="<%= ctx %>/app/roster?inactive=1"><span class="track"></span>Show members who left</a>
      <% } %>
    </div>

    <% if (members.isEmpty()) { %>
      <div class="empty"><p>No members to show.</p></div>
    <% } else { %>
    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Member</th>
            <th>Role</th>
            <th>Car #</th>
            <th>Specialty</th>
            <th>Office phone</th>
            <th>Status</th>
            <th class="right"></th>
          </tr>
        </thead>
        <tbody>
        <% for (RosterMember m : members) {
             String r = m.getRole();
             String rolePill = "Manager".equals(r) ? "pill-accent" : "Engineer".equals(r) ? "pill-blue" : "pill-gray"; %>
          <tr class="<%= m.isActive() ? "" : "is-dim" %>">
            <td>
              <div class="member">
                <div>
                  <span class="strong"><%= Html.escape(m.getDisplayName()) %></span>
                  <span class="sub"><%= Html.escape(m.getEmail()) %></span>
                </div>
              </div>
            </td>
            <td><span class="pill no-dot <%= rolePill %>"><%= Html.escape(r) %></span></td>
            <td class="mono"><%= m.getDriverNumber() == null ? "<span class=\"muted\">-</span>" : "#" + m.getDriverNumber() %></td>
            <td><%= m.getSpecialty() == null ? "<span class=\"muted\">-</span>" : Html.escape(m.getSpecialty()) %></td>
            <td><%= m.getOfficePhone() == null ? "<span class=\"muted\">-</span>" : Html.escape(m.getOfficePhone()) %></td>
            <td>
              <% if (m.isActive()) { %>
                <span class="pill pill-green">Active</span>
              <% } else { %>
                <span class="pill pill-gray">Left team</span>
              <% } %>
            </td>
            <td class="right">
              <% if (m.getUserId() == myId) { %>
                <span class="muted">You</span>
              <% } else { %>
                <form method="post" action="<%= ctx %>/app/roster" class="inline-form"
                      <% if (m.isActive()) { %>onsubmit="return confirm('Deactivate <%= Html.escape(m.getDisplayName()).replace("&#39;", "\\&#39;") %>? They will be signed out and unable to log in.');"<% } %>>
                  <input type="hidden" name="userId" value="<%= m.getUserId() %>">
                  <input type="hidden" name="action" value="<%= m.isActive() ? "deactivate" : "reactivate" %>">
                  <% if (showInactive) { %><input type="hidden" name="inactive" value="1"><% } %>
                  <button type="submit" class="btn btn-sm <%= m.isActive() ? "btn-danger" : "btn-ghost" %>">
                    <%= m.isActive() ? "Deactivate" : "Reactivate" %>
                  </button>
                </form>
              <% } %>
            </td>
          </tr>
        <% } %>
        </tbody>
      </table>
    </div>
    <% } %>
  </section>

</main>

</body>
</html>
