package cs157a.web;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import cs157a.dao.LeaderboardDAO;
import cs157a.dao.SetupSearchDAO;
import cs157a.model.DriverStanding;
import cs157a.model.Track;
import cs157a.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Driver leaderboard: the drivers of one team ranked at one track.
 *
 *   GET /app/leaderboard                                   the first track this team has used
 *   GET /app/leaderboard?trackId=1&carClass=...&weather=Dry  a filtered ranking
 *
 * Every member of a team may open it, drivers included: it shows lap times,
 * not setups. The admin belongs to no team, so there is nothing to show them.
 */
@WebServlet("/app/leaderboard")
public class LeaderboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final LeaderboardDAO leaderboardDao = new LeaderboardDAO();

    /** Reused for the drop-downs: the same "what has this team used" lists FR9 offers. */
    private final SetupSearchDAO optionsDao = new SetupSearchDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");

        if (user.getTeamId() == null) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                               "The leaderboard belongs to a team, and this account has none.");
            return;
        }
        int teamId = user.getTeamId();

        String trackIdText = trim(request.getParameter("trackId"));
        String carClass    = blankToNull(request.getParameter("carClass"));
        String weather     = blankToNull(request.getParameter("weather"));

        try {
            List<Track>  tracks   = optionsDao.findTracksUsedByTeam(teamId);
            List<String> classes  = optionsDao.findCarClassesUsedByTeam(teamId);
            List<String> weathers = optionsDao.findWeatherUsedByTeam(teamId);

            // Open on a ranking straight away instead of an empty form.
            if (trackIdText.isEmpty() && !tracks.isEmpty()) {
                trackIdText = String.valueOf(tracks.get(0).getTrackId());
            }

            request.setAttribute("tracks", tracks);
            request.setAttribute("carClasses", classes);
            request.setAttribute("weatherOptions", weathers);
            request.setAttribute("selectedTrackId", trackIdText);
            request.setAttribute("selectedCarClass", carClass);
            request.setAttribute("selectedWeather", weather);

            if (!trackIdText.isEmpty()) {
                int trackId = Integer.parseInt(trackIdText);
                List<DriverStanding> standings =
                        leaderboardDao.findStandings(teamId, trackId, carClass, weather);
                request.setAttribute("standings", standings);
            }

            request.getRequestDispatcher("/WEB-INF/views/leaderboard.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("error", "That track id is not a number.");
            request.getRequestDispatcher("/WEB-INF/views/leaderboard.jsp").forward(request, response);

        } catch (SQLException e) {
            throw new ServletException("Could not build the driver leaderboard", e);
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    /** An empty drop-down means "do not filter on this", which the DAO reads as null. */
    private static String blankToNull(String s) {
        return (s == null || s.trim().isEmpty()) ? null : s.trim();
    }
}
