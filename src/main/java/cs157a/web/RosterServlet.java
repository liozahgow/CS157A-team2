package cs157a.web;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import cs157a.dao.RosterDAO;
import cs157a.model.RosterMember;
import cs157a.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * FR3 - shows the team roster, and lets the manager take members off it.
 *
 *   GET  /app/roster             active members only
 *   GET  /app/roster?inactive=1  also members who left the team
 *   POST /app/roster             action=deactivate or reactivate, userId=...
 *
 * Deactivating is a soft delete (active = 0): the member can no longer log
 * in, and AuthFilter signs them out if they are logged in right now, but
 * their sessions and laps stay. ManagerFilter already keeps everyone but a
 * manager out of this URL, GET and POST alike.
 */
@WebServlet("/app/roster")
public class RosterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;   // Eclipse wants this line in every servlet

    private final RosterDAO rosterDao = new RosterDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // The logged-in manager. Their team_id decides whose roster we show.
        User manager = (User) request.getSession().getAttribute("user");

        boolean showInactive = "1".equals(request.getParameter("inactive"));

        try {
            List<RosterMember> members = rosterDao.findByTeam(manager.getTeamId(), showInactive);

            request.setAttribute("members", members);
            request.setAttribute("showInactive", showInactive);
            request.setAttribute("notice", noticeFor(request.getParameter("changed")));
            request.setAttribute("error",  errorFor(request.getParameter("error")));
            request.getRequestDispatcher("/WEB-INF/views/roster.jsp").forward(request, response);

        } catch (SQLException e) {
            throw new ServletException("Could not load the team roster", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User   manager = (User) request.getSession().getAttribute("user");
        String action  = request.getParameter("action");

        // Keep the "show members who left" switch where it was.
        String back = request.getContextPath() + "/app/roster"
                    + ("1".equals(request.getParameter("inactive")) ? "?inactive=1&" : "?");

        boolean activate;
        if ("deactivate".equals(action)) {
            activate = false;
        } else if ("reactivate".equals(action)) {
            activate = true;
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown roster action.");
            return;
        }

        int userId;
        try {
            userId = Integer.parseInt(request.getParameter("userId").trim());
        } catch (NumberFormatException | NullPointerException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "That user id is not a number.");
            return;
        }

        // A manager who deactivated themselves would be locked out at once,
        // and the team could be left with nobody able to undo it.
        if (!activate && userId == manager.getUserId()) {
            response.sendRedirect(back + "error=self");
            return;
        }

        try {
            int changed = rosterDao.setActive(manager.getTeamId(), userId, activate);
            if (changed == 0) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "No such member on your team.");
                return;
            }
        } catch (SQLException e) {
            throw new ServletException("Could not update the team member", e);
        }

        // Post/Redirect/Get, so a refresh does not repeat the action.
        response.sendRedirect(back + "changed=" + (activate ? "back" : "left"));
    }

    private static String noticeFor(String changed) {
        if ("left".equals(changed)) return "Member deactivated. They can no longer log in.";
        if ("back".equals(changed)) return "Member reactivated. They can log in again.";
        return null;
    }

    private static String errorFor(String error) {
        if ("self".equals(error)) return "You cannot deactivate your own account.";
        return null;
    }
}
