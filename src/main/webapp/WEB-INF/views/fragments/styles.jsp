<%--
    The stylesheet link, shared by every page.

    The ?v= value is the stylesheet's own last-modified time. It changes the
    moment the file changes, so a browser always fetches the new copy instead
    of reusing the one it already has. Without it a browser is free to keep an
    old stylesheet, and the page then renders with styles that no longer match
    the markup.

    Pull it in with a static include, which works from any folder because the
    path starts at the web application root:

      <%@ include file="/WEB-INF/views/fragments/styles.jsp" %>
--%>
<%
    // getRealPath returns null if the application is ever run straight from a
    // packed .war, so fall back to 0 rather than letting that throw.
    String pitwallCssPath  = application.getRealPath("/css/style.css");
    long   pitwallCssStamp = pitwallCssPath == null
                           ? 0L
                           : new java.io.File(pitwallCssPath).lastModified();
%>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css?v=<%= pitwallCssStamp %>">
