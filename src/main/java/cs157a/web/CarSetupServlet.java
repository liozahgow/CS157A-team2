package cs157a.web;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import cs157a.dao.CarDAO;
import cs157a.dao.CarSetupDAO;
import cs157a.model.Car;
import cs157a.model.CarSetup;
import cs157a.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * FR6 - the team's saved car setups, and the form to write a new one down.
 *
 *   GET  /app/car-setups             every setup, with how often it has run
 *   GET  /app/car-setups?copy=12     the form pre-filled from setup 12
 *   POST /app/car-setups             save a new setup
 *
 * There is no edit and no delete on purpose. Sessions point at a setup by id,
 * so changing a setup's numbers would silently rewrite what every old session
 * says was on the car. To change a setup, copy it and save it under a new name.
 *
 * EngineerFilter lets engineers and managers in; setups are not for drivers.
 */
@WebServlet("/app/car-setups")
public class CarSetupServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final int MAX_NAME  = 100;    // car_setups.setup_name VARCHAR(100)
    private static final int MAX_NOTES = 2000;

    /**
     * The five numeric settings: { form field, label, min, max }.
     * The limits keep each value inside its DECIMAL column, and within
     * what makes physical sense for the setting.
     */
    private static final String[][] NUMBERS = {
        { "frontWing", "Front wing angle",  "-90", "90"        },   // DECIMAL(5,2)
        { "rearWing",  "Rear wing angle",   "-90", "90"        },   // DECIMAL(5,2)
        { "rideHeight","Ride height",       "0",   "500"       },   // DECIMAL(6,2), mm
        { "pressure",  "Tire pressure",     "0",   "100"       },   // DECIMAL(5,2), psi
        { "springRate","Spring rate",       "0",   "999999.99" },   // DECIMAL(8,2)
    };

    private final CarSetupDAO setupDao = new CarSetupDAO();
    private final CarDAO      carDao   = new CarDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");

        Map<String, String> form = new HashMap<>();
        String copyText = trim(request.getParameter("copy"));

        try {
            if (!copyText.isEmpty()) {
                // findByIdForTeam carries the team id, so another team's setup cannot be copied.
                CarSetup source = setupDao.findByIdForTeam(Integer.parseInt(copyText), user.getTeamId());
                if (source == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "No such setup for your team.");
                    return;
                }
                form.put("carId",      String.valueOf(source.getCarId()));
                form.put("setupName",  source.getSetupName() + " (copy)");
                form.put("frontWing",  plain(source.getFrontWingAngle()));
                form.put("rearWing",   plain(source.getRearWingAngle()));
                form.put("rideHeight", plain(source.getRideHeightMm()));
                form.put("pressure",   plain(source.getTirePressurePsi()));
                form.put("springRate", plain(source.getSpringRate()));
                form.put("notes",      source.getNotes() == null ? "" : source.getNotes());
                request.setAttribute("copiedFrom", source);
            }

            String created = trim(request.getParameter("created"));
            if (!created.isEmpty()) {
                request.setAttribute("createdId", Integer.parseInt(created));
                request.setAttribute("notice", "Setup saved. It can now be picked when recording a session.");
            }

            show(request, response, form, null);

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "That setup id is not a number.");
        } catch (SQLException e) {
            throw new ServletException("Could not load the car setups", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");

        // Everything typed comes back in the form if something is wrong.
        Map<String, String> form = new HashMap<>();
        form.put("carId",     trim(request.getParameter("carId")));
        form.put("setupName", trim(request.getParameter("setupName")));
        form.put("notes",     trim(request.getParameter("notes")));
        for (String[] n : NUMBERS) {
            form.put(n[0], trim(request.getParameter(n[0])));
        }

        try {
            // ---- the car: must be one of this team's cars still in service ----
            int carId;
            try {
                carId = Integer.parseInt(form.get("carId"));
            } catch (NumberFormatException e) {
                show(request, response, form, "Choose the car this setup is for.");
                return;
            }
            boolean ownCar = false;
            for (Car c : carDao.findByTeam(user.getTeamId(), false)) {
                if (c.getCarId() == carId) {
                    ownCar = true;
                }
            }
            if (!ownCar) {
                show(request, response, form, "That car is not one of your team's cars in service.");
                return;
            }

            // ---- name and notes ----
            String name = form.get("setupName");
            if (name.isEmpty()) {
                show(request, response, form, "Give the setup a name.");
                return;
            }
            if (name.length() > MAX_NAME) {
                show(request, response, form, "The name can be at most " + MAX_NAME + " characters.");
                return;
            }
            if (form.get("notes").length() > MAX_NOTES) {
                show(request, response, form, "Notes can be at most " + MAX_NOTES + " characters.");
                return;
            }
            if (setupDao.nameExistsForCar(carId, name)) {
                show(request, response, form, "This car already has a setup called \"" + name + "\".");
                return;
            }

            // ---- the five settings: each optional, but a number in range when given ----
            BigDecimal[] values = new BigDecimal[NUMBERS.length];
            for (int i = 0; i < NUMBERS.length; i++) {
                String[] n   = NUMBERS[i];
                String   raw = form.get(n[0]);
                if (raw.isEmpty()) {
                    continue;                   // not written down: stored as NULL
                }
                BigDecimal v;
                try {
                    v = new BigDecimal(raw);
                } catch (NumberFormatException e) {
                    show(request, response, form, n[1] + " must be a number.");
                    return;
                }
                if (v.compareTo(new BigDecimal(n[2])) < 0 || v.compareTo(new BigDecimal(n[3])) > 0) {
                    show(request, response, form, n[1] + " must be between " + n[2] + " and " + n[3] + ".");
                    return;
                }
                if (v.stripTrailingZeros().scale() > 2) {
                    show(request, response, form, n[1] + " can have at most two decimal places.");
                    return;
                }
                values[i] = v;
            }

            CarSetup setup = new CarSetup();
            setup.setCarId(carId);
            setup.setSetupName(name);
            setup.setFrontWingAngle(values[0]);
            setup.setRearWingAngle(values[1]);
            setup.setRideHeightMm(values[2]);
            setup.setTirePressurePsi(values[3]);
            setup.setSpringRate(values[4]);
            setup.setNotes(form.get("notes").isEmpty() ? null : form.get("notes"));

            int newId = setupDao.insert(setup);

            // Post/Redirect/Get, so a refresh does not save the setup twice.
            response.sendRedirect(request.getContextPath() + "/app/car-setups?created=" + newId);

        } catch (SQLException e) {
            throw new ServletException("Could not save the setup", e);
        }
    }

    /** Loads the lists the page always needs, then renders it. */
    private void show(HttpServletRequest request, HttpServletResponse response,
                      Map<String, String> form, String error)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");

        try {
            List<Car>      cars   = carDao.findByTeam(user.getTeamId(), false);
            List<CarSetup> setups = setupDao.findByTeamWithUsage(user.getTeamId());

            request.setAttribute("cars", cars);
            request.setAttribute("setups", setups);
            request.setAttribute("form", form);
            request.setAttribute("error", error);
            request.getRequestDispatcher("/WEB-INF/views/car-setups.jsp").forward(request, response);

        } catch (SQLException e) {
            throw new ServletException("Could not load the car setups", e);
        }
    }

    private static String plain(BigDecimal v) {
        return v == null ? "" : v.stripTrailingZeros().toPlainString();
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
