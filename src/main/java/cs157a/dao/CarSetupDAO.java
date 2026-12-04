package cs157a.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import cs157a.model.CarSetup;
import cs157a.util.Db;

/** FR6 and FR7 - the SQL for saved car setups. */
public class CarSetupDAO {

    /**
     * Every saved setup belonging to one team.
     *
     * car_setups has no team_id of its own: a setup belongs to a car, and the
     * car belongs to the team. The JOIN is what connects the two, and it is
     * also what keeps one team's setups away from another team.
     */
    public List<CarSetup> findByTeam(int teamId) throws SQLException {

        String sql = "SELECT cs.setup_id, cs.car_id, c.chassis_no, cs.setup_name, "
                   + "       cs.front_wing_angle, cs.rear_wing_angle, cs.ride_height_mm, "
                   + "       cs.tire_pressure_psi, cs.spring_rate, cs.notes "
                   + "FROM car_setups cs "
                   + "JOIN cars c ON cs.car_id = c.car_id "
                   + "WHERE c.team_id = ? "
                   + "ORDER BY c.chassis_no, cs.setup_name";

        List<CarSetup> setups = new ArrayList<>();

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, teamId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    setups.add(mapRow(rs));
                }
            }
        }
        return setups;
    }

    /**
     * One setup, but only if its car belongs to this team. Returns null
     * otherwise, so typing another team's setup id into the address bar of
     * the comparison page finds nothing.
     */
    public CarSetup findByIdForTeam(int setupId, int teamId) throws SQLException {

        String sql = "SELECT cs.setup_id, cs.car_id, c.chassis_no, cs.setup_name, "
                   + "       cs.front_wing_angle, cs.rear_wing_angle, cs.ride_height_mm, "
                   + "       cs.tire_pressure_psi, cs.spring_rate, cs.notes "
                   + "FROM car_setups cs "
                   + "JOIN cars c ON cs.car_id = c.car_id "
                   + "WHERE cs.setup_id = ? AND c.team_id = ?";

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, setupId);
            ps.setInt(2, teamId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    /**
     * Every setup of one team, each with how often it has been run and the
     * best valid lap it produced. For the car setups page.
     *
     * Both joins are LEFT JOINs, so a setup nobody has run yet still comes
     * back, with 0 sessions and a NULL best lap. A plain JOIN would silently
     * drop every brand-new setup from the list.
     */
    public List<CarSetup> findByTeamWithUsage(int teamId) throws SQLException {

        String sql = "SELECT cs.setup_id, cs.car_id, c.chassis_no, cs.setup_name, "
                   + "       cs.front_wing_angle, cs.rear_wing_angle, cs.ride_height_mm, "
                   + "       cs.tire_pressure_psi, cs.spring_rate, cs.notes, "
                   + "       COUNT(DISTINCT s.session_id) AS session_count, "
                   + "       MIN(CASE WHEN l.is_valid = 1 THEN l.lap_time_sec END) AS best_lap_sec "
                   + "FROM car_setups cs "
                   + "JOIN cars c          ON cs.car_id = c.car_id "
                   + "LEFT JOIN sessions s ON s.setup_id = cs.setup_id "
                   + "LEFT JOIN laps l     ON l.session_id = s.session_id "
                   + "WHERE c.team_id = ? "
                   + "GROUP BY cs.setup_id, cs.car_id, c.chassis_no, cs.setup_name, "
                   + "         cs.front_wing_angle, cs.rear_wing_angle, cs.ride_height_mm, "
                   + "         cs.tire_pressure_psi, cs.spring_rate, cs.notes "
                   + "ORDER BY c.chassis_no, cs.setup_name";

        List<CarSetup> setups = new ArrayList<>();

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, teamId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CarSetup s = mapRow(rs);
                    s.setSessionCount(rs.getInt("session_count"));
                    s.setBestLapSec(rs.getBigDecimal("best_lap_sec"));
                    setups.add(s);
                }
            }
        }
        return setups;
    }

    /**
     * True when this car already has a setup with this name. The schema has
     * no UNIQUE constraint for it (see db/README.md), so the application
     * checks, otherwise two "Laguna Wet" setups on one car could not be told
     * apart in the session drop-down. MySQL's default collation compares
     * without case, so "laguna wet" counts as the same name.
     */
    public boolean nameExistsForCar(int carId, String setupName) throws SQLException {

        String sql = "SELECT 1 FROM car_setups WHERE car_id = ? AND setup_name = ?";

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, carId);
            ps.setString(2, setupName);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Saves a new setup for one car and returns its new setup_id. The caller
     * must already have checked that the car belongs to the user's team:
     * car_setups has no team_id of its own to check here.
     */
    public int insert(CarSetup setup) throws SQLException {

        String sql = "INSERT INTO car_setups "
                   + "(car_id, setup_name, front_wing_angle, rear_wing_angle, "
                   + " ride_height_mm, tire_pressure_psi, spring_rate, notes) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, setup.getCarId());
            ps.setString(2, setup.getSetupName());
            ps.setBigDecimal(3, setup.getFrontWingAngle());
            ps.setBigDecimal(4, setup.getRearWingAngle());
            ps.setBigDecimal(5, setup.getRideHeightMm());
            ps.setBigDecimal(6, setup.getTirePressurePsi());
            ps.setBigDecimal(7, setup.getSpringRate());
            ps.setString(8, setup.getNotes());
            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                keys.next();
                return keys.getInt(1);
            }
        }
    }

    private CarSetup mapRow(ResultSet rs) throws SQLException {
        CarSetup s = new CarSetup();
        s.setSetupId(rs.getInt("setup_id"));
        s.setCarId(rs.getInt("car_id"));
        s.setChassisNo(rs.getString("chassis_no"));
        s.setSetupName(rs.getString("setup_name"));
        s.setFrontWingAngle(rs.getBigDecimal("front_wing_angle"));
        s.setRearWingAngle(rs.getBigDecimal("rear_wing_angle"));
        s.setRideHeightMm(rs.getBigDecimal("ride_height_mm"));
        s.setTirePressurePsi(rs.getBigDecimal("tire_pressure_psi"));
        s.setSpringRate(rs.getBigDecimal("spring_rate"));
        s.setNotes(rs.getString("notes"));
        return s;
    }
}
