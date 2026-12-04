package cs157a.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import cs157a.model.RosterMember;
import cs157a.util.Db;

/** FR3 - the SQL for the team roster. */
public class RosterDAO {

    /**
     * Everyone on one team. LEFT JOIN keeps every user, even though each
     * user only has a row in ONE of the three role tables.
     * Members who left the team (active = 0) are skipped unless showInactive is true.
     */
    public List<RosterMember> findByTeam(int teamId, boolean showInactive) throws SQLException {

        String sql = "SELECT u.user_id, u.display_name, u.email, u.role, u.active, "
                   + "       d.driver_number, re.specialty, tm.office_phone "
                   + "FROM users u "
                   + "LEFT JOIN drivers d         ON u.user_id = d.user_id "
                   + "LEFT JOIN race_engineers re ON u.user_id = re.user_id "
                   + "LEFT JOIN team_managers tm  ON u.user_id = tm.user_id "
                   + "WHERE u.team_id = ? ";

        if (!showInactive) {
            sql = sql + "AND u.active = 1 ";
        }

        sql = sql + "ORDER BY u.role, u.display_name";

        List<RosterMember> members = new ArrayList<>();

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, teamId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    RosterMember m = new RosterMember();
                    m.setUserId(rs.getInt("user_id"));
                    m.setDisplayName(rs.getString("display_name"));
                    m.setEmail(rs.getString("email"));
                    m.setRole(rs.getString("role"));
                    m.setActive(rs.getBoolean("active"));

                    // getObject(..., Integer.class) gives null for a NULL column
                    m.setDriverNumber(rs.getObject("driver_number", Integer.class));
                    m.setSpecialty(rs.getString("specialty"));
                    m.setOfficePhone(rs.getString("office_phone"));

                    members.add(m);
                }
            }
        }
        return members;
    }

    /**
     * Marks a member as having left the team (active = 0), or brings them back
     * (active = 1). Soft delete: the row stays, so their sessions and laps
     * still point at a real user.
     *
     * team_id is in the WHERE clause, so a manager cannot change a member of
     * another team by editing the user id in the form. Returns the number of
     * rows changed: 0 means there is no such member on this team.
     */
    public int setActive(int teamId, int userId, boolean active) throws SQLException {

        String sql = "UPDATE users SET active = ? WHERE user_id = ? AND team_id = ?";

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setBoolean(1, active);
            ps.setInt(2, userId);
            ps.setInt(3, teamId);
            return ps.executeUpdate();
        }
    }
}
