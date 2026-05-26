import com.kosherjava.zmanim.ComprehensiveZmanimCalendar;
import com.kosherjava.zmanim.util.GeoLocation;
import java.lang.reflect.Method;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.TimeZone;

public class JavaAdapter {
    public static void main(String[] args) {
        try {
            if (args.length < 6) {
                System.err.println("Usage: java JavaAdapter <lat> <lon> <elev> <tz> <date> <method1,method2,...>");
                System.exit(1);
            }

            double lat = Double.parseDouble(args[0]);
            double lon = Double.parseDouble(args[1]);
            double elev = Double.parseDouble(args[2]);
            ZoneId zoneId = ZoneId.of(args[3]);
            LocalDate date = LocalDate.parse(args[4]);
            String[] methodNames = args[5].split(",");

            GeoLocation loc = new GeoLocation("Test", lat, lon, elev, zoneId);
            ComprehensiveZmanimCalendar czc = new ComprehensiveZmanimCalendar(loc);

            czc.setLocalDate(date);

            DateTimeFormatter isoFormat = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss'Z'").withZone(ZoneId.of("UTC"));

            for (String methodName : methodNames) {
                try {
                    Method method = ComprehensiveZmanimCalendar.class.getMethod(methodName);
                    Object result = method.invoke(czc);

                    if (result == null) {
                        System.out.println("null");
                    } else if (result instanceof Instant) {
                        System.out.println(isoFormat.format(((Instant) result).truncatedTo(ChronoUnit.SECONDS)));
                    } else if (result instanceof java.time.Duration) {
                        System.out.println(((java.time.Duration) result).toMillis());
                    } else if (result instanceof Long && ((Long) result == Long.MIN_VALUE || (Long) result == Long.MAX_VALUE)) {
                        System.out.println("null");
                    } else {
                        System.out.println(result.toString());
                    }
                } catch (NoSuchMethodException e) {
                    System.err.println("Method not found: " + methodName);
                    System.out.println("null"); // Or handle as error
                }
            }
        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
            e.printStackTrace();
            System.exit(1);
        }
    }
}
