// servo-sweep.ino — a servo motor waves back and forth 👋
// Wiring (small SG90 servo):
//   brown/black wire -> GND,  red wire -> 5V,  orange/yellow wire -> pin 9
// Tape a paper flag or a cardboard arm to the servo horn to see it wave.
// Power note: one small servo from USB is fine; bigger motors need their
// own power supply (ask a parent — never power motors from a pin).
//
// Try: wave only between 45 and 135 degrees, or move in bigger steps.

#include <Servo.h>  // built into the Arduino AVR core, nothing to install

Servo myServo;

void setup() {
  myServo.attach(9);  // the signal wire is on pin 9
}

void loop() {
  for (int angle = 0; angle <= 180; angle++) {   // sweep one way...
    myServo.write(angle);
    delay(15);                                    // small pause = smooth
  }
  for (int angle = 180; angle >= 0; angle--) {   // ...and back again
    myServo.write(angle);
    delay(15);
  }
}
