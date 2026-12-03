package cs157a.model;

import java.math.BigDecimal;

/**
 * One row of the driver leaderboard.
 *
 * Like SetupResult this is not a table: it is the answer to a question that
 * spans laps, sessions, events, cars, users and drivers. Every time is in
 * seconds and counts valid laps only; totalLaps also counts the invalid ones,
 * so the page can show how many laps a driver threw away.
 */
public class DriverStanding {

    private int        position;
    private int        userId;
    private String     displayName;
    private int        driverNumber;
    private BigDecimal bestLapSec;
    private BigDecimal avgLapSec;
    private BigDecimal stddevSec;     // null when the driver has only one valid lap
    private BigDecimal gapSec;        // behind the fastest driver in the list
    private int        validLaps;
    private int        totalLaps;
    private int        sessionCount;

    public String getBestLapFormatted() { return formatLap(bestLapSec); }
    public String getAvgLapFormatted()  { return formatLap(avgLapSec); }

    /** Spread of the valid laps, "-" when one lap is not enough to measure it. */
    public String getStddevFormatted() {
        return stddevSec == null ? "-" : String.format("%.3f", stddevSec.doubleValue());
    }

    /** "+0.287" for everyone behind the leader, "Leader" for P1. */
    public String getGapFormatted() {
        if (gapSec == null || gapSec.signum() == 0) {
            return "Leader";
        }
        return String.format("+%.3f", gapSec.doubleValue());
    }

    /** Share of laps that counted, as a whole percentage. */
    public int getValidPercent() {
        return totalLaps == 0 ? 0 : Math.round(validLaps * 100f / totalLaps);
    }

    /** A lap time written the way a timing screen shows it: 1:39.701 */
    static String formatLap(BigDecimal sec) {
        if (sec == null) {
            return "-";
        }
        int    minutes = sec.intValue() / 60;
        double seconds = sec.doubleValue() - minutes * 60;
        return minutes > 0 ? String.format("%d:%06.3f", minutes, seconds)
                           : String.format("%.3f", seconds);
    }

    public int getPosition()                  { return position; }
    public void setPosition(int v)            { this.position = v; }

    public int getUserId()                    { return userId; }
    public void setUserId(int v)              { this.userId = v; }

    public String getDisplayName()            { return displayName; }
    public void setDisplayName(String v)      { this.displayName = v; }

    public int getDriverNumber()              { return driverNumber; }
    public void setDriverNumber(int v)        { this.driverNumber = v; }

    public BigDecimal getBestLapSec()         { return bestLapSec; }
    public void setBestLapSec(BigDecimal v)   { this.bestLapSec = v; }

    public BigDecimal getAvgLapSec()          { return avgLapSec; }
    public void setAvgLapSec(BigDecimal v)    { this.avgLapSec = v; }

    public BigDecimal getStddevSec()          { return stddevSec; }
    public void setStddevSec(BigDecimal v)    { this.stddevSec = v; }

    public BigDecimal getGapSec()             { return gapSec; }
    public void setGapSec(BigDecimal v)       { this.gapSec = v; }

    public int getValidLaps()                 { return validLaps; }
    public void setValidLaps(int v)           { this.validLaps = v; }

    public int getTotalLaps()                 { return totalLaps; }
    public void setTotalLaps(int v)           { this.totalLaps = v; }

    public int getSessionCount()              { return sessionCount; }
    public void setSessionCount(int v)        { this.sessionCount = v; }
}
