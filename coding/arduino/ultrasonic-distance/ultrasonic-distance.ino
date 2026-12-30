// ultrasonic-distance.ino — measure distance with sound, like a bat 🦇
// Sensor: HC-SR04. Wiring:
//   VCC -> 5V,  GND -> GND,  Trig -> pin 10,  Echo -> pin 11
// Point it at a wall or your hand and watch the numbers change.
// Open the serial monitor to see the readings.
//
// Try: light an LED when something comes closer than 20 cm
//      (combine this with button-led.ino).

const int TRIG_PIN = 10;
const int ECHO_PIN = 11;

void setup() {
  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
  Serial.begin(9600);
}

void loop() {
  // Send a tiny 10-microsecond "ping".
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  // How long until the echo comes back?
  long duration = pulseIn(ECHO_PIN, HIGH);      // microseconds
  long distanceCm = duration * 0.034 / 2;       // sound speed, there+back

  Serial.print("Distance: ");
  Serial.print(distanceCm);
  Serial.println(" cm");

  delay(200);  // 5 readings per second is plenty
}
