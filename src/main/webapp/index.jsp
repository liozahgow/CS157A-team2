<%--
    Step 1 of the login flow: the login form.

    This is the only JSP outside WEB-INF, because a visitor who has not logged
    in yet still has to be able to reach it.

    The form posts to /login, which is handled by LoginServlet.
--%>
<%@ page contentType="text/html; charset=UTF-8" %>

<%
    // LoginServlet redirects back here with ?error=..., RegisterServlet with ?registered=...
    String error      = request.getParameter("error");
    String registered = request.getParameter("registered");
    String ctx        = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Pitwall - Sign in</title>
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
        <span><b>DATA</b>Laps / setups / tires / sessions</span>
        <span><b>AUTH</b>Team members only</span>
      </div>
      <h1 class="auth-headline">Every lap. Every setup.<br><em>One pit wall.</em></h1>
    </div>
  </aside>

  <main class="auth-panel">
    <div class="auth-form">
      <span class="eyebrow">Authentication</span>
      <h1>Sign in</h1>
      <p class="subtitle">Log in to your team's pit wall.</p>

      <% if ("bad".equals(error)) { %>
        <div class="alert alert-error">Wrong email or password.</div>
      <% } else if ("timeout".equals(error)) { %>
        <div class="alert alert-info">Please log in first.</div>
      <% } %>

      <% if ("ok".equals(registered)) { %>
        <div class="alert alert-success">Account created. You can log in now.</div>
      <% } else if ("pending".equals(registered)) { %>
        <div class="alert alert-success">Account created. Your new team is waiting for administrator approval.</div>
      <% } %>

      <form method="post" action="<%= ctx %>/login">
        <div class="field">
          <label for="email">Email</label>
          <input type="text" id="email" name="email" autocomplete="username"
                 placeholder="you@team.com" required autofocus>
        </div>
        <div class="field">
          <label for="password">Password</label>
          <input type="password" id="password" name="password" autocomplete="current-password"
                 placeholder="Your password" required>
        </div>
        <button type="submit" class="btn btn-primary btn-block">Log in</button>
      </form>

      <p class="switch-auth">
        New to Pitwall? <a href="<%= ctx %>/register">Create an account</a>
      </p>

      <div class="demo">
        <b>Test account:</b> <code>manager@apex.example</code> / <code>manager123</code><br>
        See db/README.md for the rest.
      </div>
    </div>
  </main>

</div>

</body>
</html>
