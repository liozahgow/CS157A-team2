package cs157a.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import cs157a.model.SetupCompareRow;
import cs157a.util.Db;

/**
 * Setup comparison: the lap times two setups produced, side by side.
 *
 * Comparing a wet lap with a dry one, or Laguna Seca with Sonoma, says
 * nothing about the setup, so the laps are grouped by track AND weather.
 *
 * The query pivots in SQL with conditional aggregation: every valid lap of
 * either setup is read once, and CASE WHEN s.setup_id = A picks out setup A's
 * laps for A's columns (the other rows become NULL, which MIN and AVG skip),
 * and the same for B. One result row is then one (track, weather) with both
 * setups' numbers in it, so no pivoting is needed in Java.
 */
public class SetupCompareDAO {

    public List<SetupCompareRow> compare(int teamId, int setupA, int setupB) throws SQLException {

        String sql = "SELECT t.track_name, s.weather, "
                   + "       MIN(CASE WHEN s.setup_id = ? THEN l.lap_time_sec END) AS a_best, "
                   + "       AVG(CASE WHEN s.setup_id = ? THEN l.lap_time_sec END) AS a_avg, "
                   + "       SUM(CASE WHEN s.setup_id = ? THEN 1 ELSE 0 END)       AS a_laps, "
                   + "       MIN(CASE WHEN s.setup_id = ? THEN l.lap_time_sec END) AS b_best, "
                   + "       AVG(CASE WHEN s.setup_id = ? THEN l.lap_time_sec END) AS b_avg, "
                   + "       SUM(CASE WHEN s.setup_id = ? THEN 1 ELSE 0 END)       AS b_laps "
                   + "FROM laps l "
                   + "JOIN sessions s ON l.session_id = s.session_id "
                   + "JOIN events e   ON s.event_id = e.event_id "
                   + "JOIN tracks t   ON e.track_id = t.track_id "
                   + "WHERE e.team_id = ? "                 // one team only
                   + "  AND l.is_valid = 1 "
                   + "  AND s.setup_id IN (?, ?) "
                   + "GROUP BY t.track_id, t.track_name, s.weather "
                   + "ORDER BY t.track_name, s.weather";

        List<SetupCompareRow> rows = new ArrayList<>();

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            int i = 1;
            ps.setInt(i++, setupA);
            ps.setInt(i++, setupA);
            ps.setInt(i++, setupA);
            ps.setInt(i++, setupB);
            ps.setInt(i++, setupB);
            ps.setInt(i++, setupB);
            ps.setInt(i++, teamId);
            ps.setInt(i++, setupA);
            ps.setInt(i++, setupB);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    SetupCompareRow r = new SetupCompareRow();
                    r.setTrackName(rs.getString("track_name"));
                    r.setWeather(rs.getString("weather"));
                    r.setABestSec(rs.getBigDecimal("a_best"));
                    r.setAAvgSec(rs.getBigDecimal("a_avg"));
                    r.setALaps(rs.getInt("a_laps"));
                    r.setBBestSec(rs.getBigDecimal("b_best"));
                    r.setBAvgSec(rs.getBigDecimal("b_avg"));
                    r.setBLaps(rs.getInt("b_laps"));
                    rows.add(r);
                }
            }
        }
        return rows;
    }
}
