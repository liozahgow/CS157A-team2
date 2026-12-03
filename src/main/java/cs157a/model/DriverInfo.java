package cs157a.model;

/**
 * One row of the drivers table: the columns the Driver subtype adds on top of
 * users (ISA specialization). user_id is both its key and its link to users.
 */
public class DriverInfo {

    private int    userId;
    private int    driverNumber;
    private String licenseClass;
    private int    yearsRacing;

    public int getUserId()                { return userId; }
    public void setUserId(int v)          { this.userId = v; }

    public int getDriverNumber()          { return driverNumber; }
    public void setDriverNumber(int v)    { this.driverNumber = v; }

    public String getLicenseClass()       { return licenseClass; }
    public void setLicenseClass(String v) { this.licenseClass = v; }

    public int getYearsRacing()           { return yearsRacing; }
    public void setYearsRacing(int v)     { this.yearsRacing = v; }
}
