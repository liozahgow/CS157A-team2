package cs157a.web;

import java.io.IOException;
import java.sql.SQLException;

import cs157a.dao.CarSetupDAO;
import cs157a.dao.SetupCompareDAO;
import cs157a.model.CarSetup;
import cs157a.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Setup comparison: two of the team's setups side by side, what changed
 * between them, and the lap times each produced at the same track and weather.
 *
 *   GET /app/setup-compare           pick two setups
 *   GET /app/setup-compare?a=3&b=5   compare setup 3 (A) with setup 5 (B)
 *
 * A GET, like the setup search, so a comparison can be bookmarked or sent to
 * a team mate. EngineerFilter keeps drivers out: setups are not theirs to read.
 */
@WebServlet("/app/setup-compare")
public class SetupCompareServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final CarSetupDAO     setupDao   = new CarSetupDAO();
    private final SetupCompareDAO compareDao = new SetupCompareDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user   = (User) request.getSession().getAttribute("user");
        int  teamId = user.getTeamId();

        String aText = trim(request.getParameter("a"));
        String bText = trim(request.getParameter("b"));

        try {
            request.setAttribute("setups", setupDao.findByTeam(teamId));
            request.setAttribute("selectedA", aText);
            request.setAttribute("selectedB", bText);

            if (!aText.isEmpty() && !bText.isEmpty()) {
                int a = Integer.parseInt(aText);
                int b = Integer.parseInt(bText);

                if (a == b) {
                    request.setAttribute("error", "Pick two different setups to compare.");
                } else {
                    // Both lookups carry the team id, so another team's setup is never found.
                    CarSetup setupA = setupDao.findByIdForTeam(a, teamId);
                    CarSetup setupB = setupDao.findByIdForTeam(b, teamId);
                    if (setupA == null || setupB == null) {
                        response.sendError(HttpServletResponse.SC_NOT_FOUND, "No such setup for your team.");
                        return;
                    }
                    request.setAttribute("setupA", setupA);
                    request.setAttribute("setupB", setupB);
                    request.setAttribute("rows", compareDao.compare(teamId, a, b));
                }
            }

            request.getRequestDispatcher("/WEB-INF/views/setup-compare.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("error", "That setup id is not a number.");
            request.getRequestDispatcher("/WEB-INF/views/setup-compare.jsp").forward(request, response);

        } catch (SQLException e) {
            throw new ServletException("Could not compare the setups", e);
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
