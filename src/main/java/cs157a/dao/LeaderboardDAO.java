package cs157a.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import cs157a.model.DriverStanding;
import cs157a.util.Db;

/**
 * The driver leaderboard: how the drivers of one team compare at one track.
 *
 * The answer comes from six tables:
 *
 *   laps      the times themselves, and whether each one counted
 *   sessions  which driver was in the car, and in what weather
 *   events    which team and which track the session belonged to
 *   cars      the car class, for the optional class filter
 *   users     the driver's name
 *   drivers   the driver's race number (ISA subtype of users)
 *
 * Laps are grouped per driver. Best lap, average and standard deviation use
 * valid laps only (CASE WHEN is_valid = 1 ... the rest become NULL, which the
 * aggregates skip), while COUNT(*) still counts every lap so the page can show
 * how many were thrown away.
 *
 * Two window functions run over the grouped rows:
 *   RANK() OVER (ORDER BY best)  the position, with ties sharing a place
 *   MIN(best) OVER ()            the leader's time, to compute each gap
 */
public class LeaderboardDAO {

    /** The best valid lap of the group, written once and reused below. */
    private static final String BEST = "MIN(CASE WHEN l.is_valid = 1 THEN l.lap_time_sec END)";

    /**
     * Ranked drivers for one track.
     *
     * carClass and weather are optional filters: pass null to ignore either.
     * teamId is never optional, because a team must not see another team's
     * drivers or lap times.
     */
    public List<DriverStanding> findStandings(int teamId, int trackId,
                                              String carClass, String weather) throws SQLException {

        StringBuilder sql = new StringBuilder(
              "SELECT u.user_id, u.display_name, d.driver_number, "
            + "       " + BEST + " AS best_lap_sec, "
            + "       AVG(CASE WHEN l.is_valid = 1 THEN l.lap_time_sec END) AS avg_lap_sec, "
            + "       STDDEV_SAMP(CASE WHEN l.is_valid = 1 THEN l.lap_time_sec END) AS stddev_sec, "
            + "       SUM(l.is_valid)              AS valid_laps, "
            + "       COUNT(*)                     AS total_laps, "
            + "       COUNT(DISTINCT s.session_id) AS session_count, "
            + "       RANK() OVER (ORDER BY " + BEST + ")              AS position, "
            + "       " + BEST + " - MIN(" + BEST + ") OVER ()        AS gap_sec "
            + "FROM laps l "
            + "JOIN sessions s ON l.session_id = s.session_id "
            + "JOIN events e   ON s.event_id = e.event_id "
            + "JOIN cars c     ON s.car_id = c.car_id "
            + "JOIN users u    ON s.driver_user_id = u.user_id "
            + "JOIN drivers d  ON d.user_id = u.user_id "
            + "WHERE e.team_id = ? "            // one team only
            + "  AND e.track_id = ? ");

        // Optional filters add their ? only when used; the values are still bound.
        if (carClass != null) {
            sql.append("  AND c.car_class = ? ");
        }
        if (weather != null) {
            sql.append("  AND s.weather = ? ");
        }

        // A driver whose every lap was invalid has no time to rank, so leave them out.
        sql.append("GROUP BY u.user_id, u.display_name, d.driver_number "
                 + "HAVING valid_laps > 0 "
                 + "ORDER BY position, u.display_name");

        List<DriverStanding> out = new ArrayList<>();

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {

            int i = 1;
            ps.setInt(i++, teamId);
            ps.setInt(i++, trackId);
            if (carClass != null) {
                ps.setString(i++, carClass);
            }
            if (weather != null) {
                ps.setString(i++, weather);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DriverStanding d = new DriverStanding();
                    d.setPosition(rs.getInt("position"));
                    d.setUserId(rs.getInt("user_id"));
                    d.setDisplayName(rs.getString("display_name"));
                    d.setDriverNumber(rs.getInt("driver_number"));
                    d.setBestLapSec(rs.getBigDecimal("best_lap_sec"));
                    d.setAvgLapSec(rs.getBigDecimal("avg_lap_sec"));
                    d.setStddevSec(rs.getBigDecimal("stddev_sec"));
                    d.setGapSec(rs.getBigDecimal("gap_sec"));
                    d.setValidLaps(rs.getInt("valid_laps"));
                    d.setTotalLaps(rs.getInt("total_laps"));
                    d.setSessionCount(rs.getInt("session_count"));
                    out.add(d);
                }
            }
        }
        return out;
    }
}
