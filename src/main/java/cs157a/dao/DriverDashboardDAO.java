package cs157a.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import cs157a.model.DriverInfo;
import cs157a.model.TrackBest;
import cs157a.util.Db;

/**
 * The SQL that only the driver dashboard needs. The session list, the lap
 * list and the event calendar come from SessionDAO, LapDAO and EventDAO.
 */
public class DriverDashboardDAO {

    /** The driver-only columns for one user, or null if the user is not a driver. */
    public DriverInfo findDriverInfo(int userId) throws SQLException {

        String sql = "SELECT user_id, driver_number, license_class, years_racing "
                   + "FROM drivers "
                   + "WHERE user_id = ?";

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                DriverInfo d = new DriverInfo();
                d.setUserId(rs.getInt("user_id"));
                d.setDriverNumber(rs.getInt("driver_number"));
                d.setLicenseClass(rs.getString("license_class"));
                d.setYearsRacing(rs.getInt("years_racing"));
                return d;
            }
        }
    }

    /**
     * A driver's best valid lap at every track they have driven, and where
     * that lap places them among their own team's drivers at the same track.
     *
     * The team position has to be worked out over EVERY driver on the team,
     * and only then narrowed to this one driver, so the query runs in steps:
     *
     *   per_driver  one row per (track, driver): best valid lap and lap count
     *   ranked      window functions PARTITIONed BY track, so each track is
     *               ranked on its own: RANK() for the position, COUNT(*) for
     *               how many drivers were compared, MIN() for the team best
     *   final       keep only this driver's rows, and add the track name
     *
     * Filtering on driver_user_id any earlier would leave one row per track,
     * and every driver would come out P1.
     */
    public List<TrackBest> findTrackBests(int driverUserId, int teamId) throws SQLException {

        String sql = "WITH per_driver AS ( "
                   + "    SELECT e.track_id, s.driver_user_id, "
                   + "           MIN(l.lap_time_sec) AS best_lap_sec, "
                   + "           COUNT(*)            AS valid_laps "
                   + "    FROM laps l "
                   + "    JOIN sessions s ON l.session_id = s.session_id "
                   + "    JOIN events e   ON s.event_id = e.event_id "
                   + "    WHERE e.team_id = ? AND l.is_valid = 1 "      // one team only
                   + "    GROUP BY e.track_id, s.driver_user_id "
                   + "), ranked AS ( "
                   + "    SELECT pd.*, "
                   + "           RANK()            OVER (PARTITION BY track_id ORDER BY best_lap_sec) AS team_position, "
                   + "           COUNT(*)          OVER (PARTITION BY track_id) AS team_drivers, "
                   + "           MIN(best_lap_sec) OVER (PARTITION BY track_id) AS team_best_sec "
                   + "    FROM per_driver pd "
                   + ") "
                   + "SELECT r.track_id, t.track_name, r.best_lap_sec, r.valid_laps, "
                   + "       r.team_position, r.team_drivers, r.team_best_sec "
                   + "FROM ranked r "
                   + "JOIN tracks t ON t.track_id = r.track_id "
                   + "WHERE r.driver_user_id = ? "
                   + "ORDER BY t.track_name";

        List<TrackBest> out = new ArrayList<>();

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, teamId);
            ps.setInt(2, driverUserId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    TrackBest b = new TrackBest();
                    b.setTrackId(rs.getInt("track_id"));
                    b.setTrackName(rs.getString("track_name"));
                    b.setBestLapSec(rs.getBigDecimal("best_lap_sec"));
                    b.setValidLaps(rs.getInt("valid_laps"));
                    b.setTeamPosition(rs.getInt("team_position"));
                    b.setTeamDrivers(rs.getInt("team_drivers"));
                    b.setTeamBestSec(rs.getBigDecimal("team_best_sec"));
                    out.add(b);
                }
            }
        }
        return out;
    }
}
