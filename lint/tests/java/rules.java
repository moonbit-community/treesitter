import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.List;
import java.util.Random;

public class RulesSample {
  void crypto() throws Exception {
    // ruleid: weak-digest-algorithm
    MessageDigest.getInstance("MD5");
    // ruleid: weak-digest-algorithm
    MessageDigest.getInstance("SHA-1");
    // ok: weak-digest-algorithm
    MessageDigest.getInstance("SHA-256");

    // ruleid: insecure-random
    Random rng = new Random();
    // ruleid: insecure-random
    double d = Math.random();
    // ok: insecure-random
    SecureRandom sec = new SecureRandom();
  }

  void execDemo(String cmd) throws Exception {
    // ruleid: runtime-exec
    Runtime.getRuntime().exec(cmd);
  }

  boolean checks(String s, List<String> items) {
    // ruleid: string-reference-equality
    boolean eq = s == "admin";
    // ok: string-reference-equality
    boolean eq2 = s.equals("admin");
    // ruleid: size-equals-zero
    boolean empty = items.size() == 0;
    // ok: size-equals-zero
    boolean empty2 = items.isEmpty();
    return eq && eq2 && empty && empty2;
  }

  void exceptions() {
    try {
      crypto();
    // ruleid: empty-catch-block
    } catch (Exception e) {}

    try {
      crypto();
    // ok: empty-catch-block
    } catch (Exception e) {
      e.printStackTrace();
    }
  }
}
