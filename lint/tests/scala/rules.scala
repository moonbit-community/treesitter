// ruleid: predictable-random-import
import scala.util.Random

// ok: predictable-random-import
import java.security.SecureRandom

object Example {
  def hasItem(xs: List[String], target: String): Boolean = {
    // ruleid: index-of-greater-than-zero
    val bad = xs.indexOf(target) > 0
    // ok: index-of-greater-than-zero
    val good = xs.indexOf(target) >= 0
    // ruleid: redundant-boolean-if
    if (bad && good) true else false
  }

  def runCmd(userArg: String): Seq[String] = {
    // ruleid: dynamic-shell-command
    val a = Seq("bash", "-c", userArg)
    // ok: dynamic-shell-command
    val b = Seq("bash", "-c", "echo ok")
    // ok: dynamic-shell-command
    val c = Seq("ls", "-la", userArg)
    a ++ b ++ c
  }

  def check(x: Int, y: Int): Boolean = {
    // ruleid: self-equality
    val same = x == x
    // ok: self-equality
    val diff = x == y
    same || diff
  }
}
