package scratch;

import com.queuesmart.util.PasswordUtil;

public class TestHash {
    public static void main(String[] args) {
        String hash = "$2a$12$N3I9fM.oWjX1c9kXoGfQoOeK1Oq0/Zp60v0E.lTz1lI6A2v2x2u2u";
        String pass = "Admin@123";
        try {
            boolean match = PasswordUtil.verify(pass, hash);
            System.out.println("Match: " + match);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
