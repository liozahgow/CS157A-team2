package cs157a.model;

import java.math.BigDecimal;

/**
 * One row of the setup comparison: how setup A and setup B did at the same
 * track in the same weather. A side is null when that setup never ran there,
 * in which case there is no fair difference to show.
 */
public class SetupCompareRow {

    private String     trackName;
    private String     weather;

    private BigDecimal aBestSec, aAvgSec;
    private int        aLaps;
    private BigDecimal bBestSec, bAvgSec;
    private int        bLaps;

    /** True when both setups ran here, so the two can be compared directly. */
    public boolean isBoth() { return aBestSec != null && bBestSec != null; }

    /** B minus A on best lap: negative means B was quicker. "-" when not comparable. */
    public String getBestDeltaFormatted() { return delta(aBestSec, bBestSec); }
    public String getAvgDeltaFormatted()  { return delta(aAvgSec, bAvgSec); }

    /** Which side was quicker on best lap: "A", "B", "=" or null when not comparable. */
    public String getFaster() {
        if (!isBoth()) return null;
        int c = bBestSec.compareTo(aBestSec);
        return c < 0 ? "B" : c > 0 ? "A" : "=";
    }

    public String getABestFormatted() { return DriverStanding.formatLap(aBestSec); }
    public String getAAvgFormatted()  { return DriverStanding.formatLap(aAvgSec); }
    public String getBBestFormatted() { return DriverStanding.formatLap(bBestSec); }
    public String getBAvgFormatted()  { return DriverStanding.formatLap(bAvgSec); }

    private static String delta(BigDecimal a, BigDecimal b) {
        if (a == null || b == null) return "-";
        return String.format("%+.3f", b.subtract(a).doubleValue());
    }

    public String getTrackName()             { return trackName; }
    public void setTrackName(String v)       { this.trackName = v; }

    public String getWeather()               { return weather; }
    public void setWeather(String v)         { this.weather = v; }

    public BigDecimal getABestSec()          { return aBestSec; }
    public void setABestSec(BigDecimal v)    { this.aBestSec = v; }

    public BigDecimal getAAvgSec()           { return aAvgSec; }
    public void setAAvgSec(BigDecimal v)     { this.aAvgSec = v; }

    public int getALaps()                    { return aLaps; }
    public void setALaps(int v)              { this.aLaps = v; }

    public BigDecimal getBBestSec()          { return bBestSec; }
    public void setBBestSec(BigDecimal v)    { this.bBestSec = v; }

    public BigDecimal getBAvgSec()           { return bAvgSec; }
    public void setBAvgSec(BigDecimal v)     { this.bAvgSec = v; }

    public int getBLaps()                    { return bLaps; }
    public void setBLaps(int v)              { this.bLaps = v; }
}
