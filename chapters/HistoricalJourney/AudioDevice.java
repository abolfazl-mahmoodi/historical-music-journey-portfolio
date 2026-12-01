import javax.sound.sampled.AudioFormat;
import javax.sound.sampled.LineUnavailableException;
import javax.sound.sampled.SourceDataLine;

public final class AudioDevice {
  private AudioDevice() {}
  public static void openOutput(SourceDataLine output, AudioFormat format, int bufferBytes)
      throws LineUnavailableException {
    output.open(format, bufferBytes);
  }
}
