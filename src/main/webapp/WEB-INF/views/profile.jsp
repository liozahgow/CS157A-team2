<%--
    FR2 - the profile page. Rendered only by ProfileServlet.

    "profile" is the user freshly loaded from the database. After a failed
    POST the servlet also sets "error", and the editable fields show what was
    submitted instead, so the user does not lose their typing.

    Everything that came from a user goes through Html.escape before it is printed.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="cs157a.model.User, cs157a.util.Html" %>

<%!
    /** "Alex Rivera" -> "AR". Printed large on the profile card. */
    static String initials(String name) {
        if (name == null || name.trim().isEmpty()) {
            return "?";
        }
        String[] parts = name.trim().split("\\s+");
        String out = parts[0].substring(0, 1);
        if (parts.length > 1) {
            out += parts[parts.length - 1].substring(0, 1);
        }
        return out.toUpperCase();
    }
%>

<%
    User    profile  = (User) request.getAttribute("profile");
    String  error    = (String) request.getAttribute("error");
    boolean saved    = "1".equals(request.getParameter("saved"));
    boolean isDriver = "Driver".equals(profile.getRole());
    String  ctx      = request.getContextPath();

    // A failed POST shows the submitted values; otherwise the stored ones.
    boolean refill = error != null;
    String displayName  = refill ? request.getParameter("displayName") : profile.getDisplayName();
    String phone        = refill ? request.getParameter("phone")       : profile.getPhone();
    String driverNumber = refill ? request.getParameter("driverNumber")
                        : (profile.getDriverNumber() == null ? "" : profile.getDriverNumber().toString());
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - My profile</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
</head>
<body>

<jsp:include page="/WEB-INF/views/fragments/nav.jsp">
  <jsp:param name="active" value="profile"/>
</jsp:include>

<main class="page">

  <div class="page-head">
    <div>
      <h1>My profile</h1>
      <p class="subtitle">Update how your name appears to the team, or change your password.</p>
    </div>
  </div>

  <div class="split profile">

    <%-- Shown, not editable: FR2 does not let users change these. --%>
    <aside class="card profile-card">
      <span class="initials"><%= Html.escape(initials(profile.getDisplayName())) %></span>
      <h2><%= Html.escape(profile.getDisplayName()) %></h2>
      <p class="email"><%= Html.escape(profile.getEmail()) %></p>
      <span class="pill pill-accent"><%= Html.escape(profile.getRole()) %></span>
      <div class="kv">
        <div><span>Email</span><span><%= Html.escape(profile.getEmail()) %></span></div>
        <div><span>Role</span><span><%= Html.escape(profile.getRole()) %></span></div>
        <% if (isDriver && profile.getDriverNumber() != null) { %>
          <div><span>Car number</span><span class="mono">#<%= profile.getDriverNumber() %></span></div>
        <% } %>
      </div>
      <p class="card-foot">Email and role can't be changed here.</p>
    </aside>

    <section class="card">
      <% if (error != null) { %>
        <div class="alert alert-error"><%= Html.escape(error) %></div>
      <% } else if (saved) { %>
        <div class="alert alert-success">Your profile has been updated.</div>
      <% } %>

      <form method="post" action="<%= ctx %>/app/profile">
        <p class="section-label">Details</p>
        <div class="form-grid">
          <div class="field">
            <label for="displayName">Display name</label>
            <input type="text" id="displayName" name="displayName" maxlength="100" required
                   value="<%= Html.escape(displayName) %>">
          </div>
          <div class="field">
            <label for="phone">Phone <span class="optional">(optional)</span></label>
            <input type="text" id="phone" name="phone" maxlength="20"
                   value="<%= Html.escape(phone) %>">
          </div>

          <% if (isDriver) { %>
          <div class="field">
            <label for="driverNumber">Car number (0-999)</label>
            <input type="number" id="driverNumber" name="driverNumber" min="0" max="999" required
                   value="<%= Html.escape(driverNumber) %>">
          </div>
          <% } %>
        </div>

        <hr class="divider">
        <p class="section-label">Change password</p>
        <p class="hint">Leave both boxes empty to keep your current password.</p>
        <div class="form-grid">
          <div class="field">
            <label for="newPassword">New password</label>
            <input type="password" id="newPassword" name="newPassword" minlength="8"
                   autocomplete="new-password" placeholder="At least 8 characters">
          </div>
          <div class="field">
            <label for="confirmPassword">Repeat new password</label>
            <input type="password" id="confirmPassword" name="confirmPassword"
                   autocomplete="new-password">
          </div>
        </div>

        <hr class="divider">
        <%-- Needed for every change, not just a new password (FR2). --%>
        <div class="form-grid">
          <div class="field">
            <label for="currentPassword">Current password</label>
            <input type="password" id="currentPassword" name="currentPassword" required
                   autocomplete="current-password">
            <span class="help">Required to save any change.</span>
          </div>
        </div>

        <div class="form-actions">
          <button type="submit" class="btn btn-primary">Save changes</button>
          <a class="btn btn-ghost" href="<%= ctx %>/app/home">Cancel</a>
        </div>
      </form>
    </section>

  </div>

</main>

</body>
</html>
