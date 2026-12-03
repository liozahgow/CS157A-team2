package cs157a.web;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import cs157a.dao.DriverDashboardDAO;
import cs157a.dao.EventDAO;
import cs157a.dao.LapDAO;
import cs157a.dao.SessionDAO;
import cs157a.model.SessionRow;
import cs157a.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * The driver dashboard: a driver's own sessions, laps, personal bests and
 * the team's upcoming events. DriverFilter lets only drivers in.
 *
 *   GET  /app/driver                  the newest session is opened
 *   GET  /app/driver?sessionId=12     that session is opened, if it is theirs
 *   POST /app/driver                  save feedback on one of their sessions
 *
 * A driver cannot open /app/session (it shows setups and tire stock), so the
 * laps of the open session are shown right here instead.
 */
@WebServlet("/app/driver")
public class DriverDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** driver_feedback is TEXT, but a note longer than this is a mistake, not feedback. */
    private static final int MAX_FEEDBACK = 2000;

    private final DriverDashboardDAO dashboardDao = new DriverDashboardDAO();
    private final SessionDAO         sessionDao   = new SessionDAO();
    private final LapDAO             lapDao       = new LapDAO();
    private final EventDAO           eventDao     = new EventDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user   = (User) request.getSession().getAttribute("user");
        int  me     = user.getUserId();
        int  teamId = user.getTeamId();

        try {
            List<SessionRow> sessions = sessionDao.findByDriver(me, teamId);

            request.setAttribute("driverInfo", dashboardDao.findDriverInfo(me));
            request.setAttribute("sessions",   sessions);
            request.setAttribute("trackBests", dashboardDao.findTrackBests(me, teamId));
            request.setAttribute("upcoming",   eventDao.findUpcoming(teamId, 3));

            // Which session to open: the one asked for, but only if it is in
            // this driver's own list, otherwise the newest one.
            SessionRow open = sessions.isEmpty() ? null : sessions.get(0);
            String asked = trim(request.getParameter("sessionId"));
            if (!asked.isEmpty()) {
                open = null;
                for (SessionRow s : sessions) {
                    if (String.valueOf(s.getSessionId()).equals(asked)) {
                        open = s;
                    }
                }
                if (open == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND,
                                       "You did not drive a session with that id.");
                    return;
                }
            }

            if (open != null) {
                request.setAttribute("openSession", open);
                request.setAttribute("laps",  lapDao.findBySession(open.getSessionId()));
                request.setAttribute("stats", lapDao.statsForSession(open.getSessionId()));
            }

            if ("1".equals(request.getParameter("saved"))) {
                request.setAttribute("notice", "Feedback saved.");
            }

            request.getRequestDispatcher("/WEB-INF/views/driver.jsp").forward(request, response);

        } catch (SQLException e) {
            throw new ServletException("Could not load the driver dashboard", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");

        int sessionId;
        try {
            sessionId = Integer.parseInt(trim(request.getParameter("sessionId")));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "That session id is not a number.");
            return;
        }

        String feedback = trim(request.getParameter("feedback"));
        if (feedback.length() > MAX_FEEDBACK) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                               "Feedback can be at most " + MAX_FEEDBACK + " characters.");
            return;
        }

        try {
            // An empty box clears the feedback, stored as NULL like a fresh session.
            int changed = sessionDao.updateOwnFeedback(sessionId, user.getUserId(), user.getTeamId(),
                                                       feedback.isEmpty() ? null : feedback);
            if (changed == 0) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND,
                                   "You did not drive a session with that id.");
                return;
            }
        } catch (SQLException e) {
            throw new ServletException("Could not save the feedback", e);
        }

        // Post/Redirect/Get: a browser refresh reloads the page, it does not post again.
        response.sendRedirect(request.getContextPath()
                + "/app/driver?sessionId=" + sessionId + "&saved=1");
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
