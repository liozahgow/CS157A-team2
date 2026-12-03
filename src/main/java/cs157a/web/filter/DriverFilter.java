package cs157a.web.filter;

import java.io.IOException;

import cs157a.model.User;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * The driver dashboard is about the signed-in driver's own laps, so only a
 * Driver may open it. A manager or engineer is not in the drivers table and
 * has no laps of their own; they read every session through /app/sessions.
 */
@WebFilter({"/app/driver"})
public class DriverFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        User user = (User) req.getSession().getAttribute("user");

        if (user == null || !"Driver".equals(user.getRole()) || user.getTeamId() == null) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Only a driver can open this page.");
            return;
        }

        chain.doFilter(request, response);
    }
}
