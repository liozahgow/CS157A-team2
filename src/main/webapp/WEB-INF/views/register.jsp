<%--
    FR1 - the sign-up form.

    Rendered by RegisterServlet, both for a first visit (GET) and when a
    submitted form had a problem (POST). In the second case the servlet sets
    an "error" attribute, and every field is refilled from the request so the
    user does not have to type it all again.

    Everything the user typed goes through Html.escape before it is printed.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="cs157a.util.Html" %>

<%
    String error = (String) request.getAttribute("error");
    String ctx   = request.getContextPath();

    // Empty on a first visit; whatever was submitted after a failed POST.
    String role = request.getParameter("role");
    if (role == null) {
        role = "Driver";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Create an account</title>
  <link rel="icon" href="<%= ctx %>/images/favicon.svg" type="image/svg+xml">
  <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

<div class="auth">

  <aside class="auth-visual">
    <span class="hud"></span>
    <div class="auth-top">
      <a class="brand" href="<%= ctx %>/index.jsp">Pitwall</a>
      <span>Race ops console &nbsp;/&nbsp; CS157A Team 2</span>
    </div>

    <div>
      <div class="readout">
        <span><b>SYS</b>Pitwall race operations</span>
        <span><b>JOIN</b>Drivers + engineers: invite code</span>
        <span><b>NEW</b>Managers: register a team</span>
      </div>
      <h1 class="auth-headline">New crew member?<br><em>Get on the system.</em></h1>
    </div>
  </aside>

  <main class="auth-panel">
    <div class="auth-form">
      <span class="eyebrow">New account</span>
      <h1>Create an account</h1>
      <p class="subtitle">It takes less than a minute.</p>

      <% if (error != null) { %>
        <div class="alert alert-error"><%= Html.escape(error) %></div>
      <% } %>

      <form method="post" action="<%= ctx %>/register">

        <div class="field">
          <span class="label">I am a</span>
          <div class="segmented" id="role">
            <input type="radio" id="roleDriver" name="role" value="Driver" <%= "Driver".equals(role) ? "checked" : "" %>>
            <label for="roleDriver">
              Driver
            </label>
            <input type="radio" id="roleEngineer" name="role" value="Engineer" <%= "Engineer".equals(role) ? "checked" : "" %>>
            <label for="roleEngineer">
              Race Engineer
            </label>
            <input type="radio" id="roleManager" name="role" value="Manager" <%= "Manager".equals(role) ? "checked" : "" %>>
            <label for="roleManager">
              Team Manager
            </label>
          </div>
        </div>

        <div class="field">
          <label for="displayName">Display name</label>
          <input type="text" id="displayName" name="displayName" maxlength="100" required
                 placeholder="Alex Rivera"
                 value="<%= Html.escape(request.getParameter("displayName")) %>">
        </div>
        <div class="field">
          <label for="email">Email</label>
          <input type="email" id="email" name="email" maxlength="255" required autocomplete="email"
                 placeholder="you@team.com"
                 value="<%= Html.escape(request.getParameter("email")) %>">
        </div>
        <div class="field">
          <label for="password">Password</label>
          <%-- Never refilled: the password is not sent back to the browser. --%>
          <input type="password" id="password" name="password" minlength="8" required
                 autocomplete="new-password" placeholder="At least 8 characters">
        </div>
        <div class="field">
          <label for="phone">Phone <span class="optional">(optional)</span></label>
          <input type="text" id="phone" name="phone" maxlength="20"
                 value="<%= Html.escape(request.getParameter("phone")) %>">
        </div>

        <%-- Drivers and engineers join an existing team. --%>
        <div class="field" id="joinTeam">
          <label for="inviteCode">Team invite code</label>
          <input type="text" id="inviteCode" name="inviteCode" maxlength="8"
                 placeholder="Ask your team manager"
                 value="<%= Html.escape(request.getParameter("inviteCode")) %>">
        </div>

        <div class="field" id="carNumber">
          <label for="driverNumber">Car number</label>
          <input type="number" id="driverNumber" name="driverNumber" min="0" max="999"
                 placeholder="0 - 999"
                 value="<%= Html.escape(request.getParameter("driverNumber")) %>">
        </div>

        <%-- Managers create a new team, which an administrator must approve. --%>
        <div class="field" id="newTeam">
          <label for="teamName">New team name</label>
          <input type="text" id="teamName" name="teamName" maxlength="100"
                 placeholder="Apex Racing"
                 value="<%= Html.escape(request.getParameter("teamName")) %>">
          <span class="help">An administrator approves new teams before they can be used.</span>
        </div>

        <button type="submit" class="btn btn-primary btn-block">Create account</button>
      </form>

      <p class="switch-auth">
        Already have an account? <a href="<%= ctx %>/index.jsp">Log in</a>
      </p>
    </div>
  </main>

</div>

<%--
    Shows only the fields that match the chosen role. This is a convenience;
    RegisterServlet checks the fields again on the server either way.
--%>
<script>
  function showRoleFields() {
    var checked = document.querySelector('input[name="role"]:checked');
    var role = checked ? checked.value : "Driver";
    document.getElementById("joinTeam").style.display  = role === "Manager" ? "none" : "";
    document.getElementById("carNumber").style.display = role === "Driver"  ? "" : "none";
    document.getElementById("newTeam").style.display   = role === "Manager" ? "" : "none";
  }
  var radios = document.querySelectorAll('input[name="role"]');
  for (var i = 0; i < radios.length; i++) {
    radios[i].addEventListener("change", showRoleFields);
  }
  showRoleFields();
</script>

</body>
</html>
