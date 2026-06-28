import com.queuesmart.util.PasswordUtil;

public class Test {
    public static void main(String[] args) {
        System.out.println("HASH: " + PasswordUtil.hash("Admin@123"));
        System.out.println("VERIFY: " + PasswordUtil.verify("Admin@123", "$2a$12$N3I9fM.oWjX1c9kXoGfQoOeK1Oq0/Zp60v0E.lTz1lI6A2v2x2u2u"));
    }
}
