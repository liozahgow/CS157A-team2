package cs157a.model;

import java.math.BigDecimal;

/**
 * One row of "my personal bests" on the driver dashboard: a driver's best
 * valid lap at one track, and where that lap places them inside their team.
 * Not a table, the answer to a query over laps, sessions, events and tracks.
 */
public class TrackBest {

    private int        trackId;
    private String     trackName;
    private BigDecimal bestLapSec;     // this driver's best valid lap here
    private int        validLaps;      // this driver's valid laps here
    private int        teamPosition;   // 1 = fastest driver on the team at this track
    private int        teamDrivers;    // how many team drivers have a valid lap here
    private BigDecimal teamBestSec;    // the team's fastest valid lap here

    public String getBestLapFormatted()  { return DriverStanding.formatLap(bestLapSec); }
    public String getTeamBestFormatted() { return DriverStanding.formatLap(teamBestSec); }

    /** "+0.287" behind the team's best, or "Team best" when it is this driver's lap. */
    public String getGapFormatted() {
        if (bestLapSec == null || teamBestSec == null) {
            return "-";
        }
        BigDecimal gap = bestLapSec.subtract(teamBestSec);
        return gap.signum() == 0 ? "Team best" : String.format("+%.3f", gap.doubleValue());
    }

    public boolean isTeamBest() { return teamPosition == 1; }

    public int getTrackId()                   { return trackId; }
    public void setTrackId(int v)             { this.trackId = v; }

    public String getTrackName()              { return trackName; }
    public void setTrackName(String v)        { this.trackName = v; }

    public BigDecimal getBestLapSec()         { return bestLapSec; }
    public void setBestLapSec(BigDecimal v)   { this.bestLapSec = v; }

    public int getValidLaps()                 { return validLaps; }
    public void setValidLaps(int v)           { this.validLaps = v; }

    public int getTeamPosition()              { return teamPosition; }
    public void setTeamPosition(int v)        { this.teamPosition = v; }

    public int getTeamDrivers()               { return teamDrivers; }
    public void setTeamDrivers(int v)         { this.teamDrivers = v; }

    public BigDecimal getTeamBestSec()        { return teamBestSec; }
    public void setTeamBestSec(BigDecimal v)  { this.teamBestSec = v; }
}
