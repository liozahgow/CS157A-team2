<%--
    A weather value shown with a small icon in front of it.

    Weather is stored as text, so the icon is picked by looking at the words
    in the value. Anything the list does not recognise is still printed, just
    without an icon, so a new value can never make the cell disappear.

    Pull it in with a static include, then call it from the page:

      <%@ include file="/WEB-INF/views/fragments/weather.jsp" %>
      <%= weatherTag(session.getWeather()) %>
--%>
<%!
    static String weatherTag(String weather) {
        if (weather == null || weather.trim().length() == 0) {
            return "<span class=\"muted\">-</span>";
        }
        String value = weather.trim();
        String text  = cs157a.util.Html.escape(value);
        String look  = value.toLowerCase();
        String kind  = null;

        if (look.indexOf("rain") >= 0 || look.indexOf("wet") >= 0)      { kind = "rain";   }
        else if (look.indexOf("sun") >= 0)                              { kind = "sunny";  }
        else if (look.indexOf("overcast") >= 0
              || look.indexOf("cloud") >= 0)                            { kind = "cloudy"; }
        else if (look.indexOf("hot") >= 0 || look.indexOf("warm") >= 0) { kind = "hot";    }
        else if (look.indexOf("humid") >= 0)                            { kind = "humid";  }
        else if (look.indexOf("clear") >= 0 || look.indexOf("dry") >= 0){ kind = "clear";  }

        if (kind == null) {
            return text;
        }
        return "<span class=\"wx\"><span class=\"ico ico-wx-" + kind + "\"></span>" + text + "</span>";
    }
%>
