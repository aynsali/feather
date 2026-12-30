// button-led.ino — press a button, light an LED 💡
// Wiring (see ../README.md for the full picture):
//   LED:    pin 8 -> 220 ohm resistor -> LED long leg (+), LED short leg -> GND
//   Button: one side -> pin 2, other side -> GND
//           (no resistor needed: INPUT_PULLUP does that job inside the chip)
//
// Try: make the LED stay on after one press and off after the next
//      (hint: remember a true/false variable).

const int LED_PIN = 8;
const int BUTTON_PIN = 2;

void setup() {
  pinMode(LED_PIN, OUTPUT);
  pinMode(BUTTON_PIN, INPUT_PULLUP);  // button reads LOW when pressed
  Serial.begin(9600);                 // so we can print messages to the computer
}

void loop() {
  int pressed = digitalRead(BUTTON_PIN) == LOW;

  if (pressed) {
    digitalWrite(LED_PIN, HIGH);
    Serial.println("Button pressed!");
  } else {
    digitalWrite(LED_PIN, LOW);
  }
  delay(20);  // tiny pause so one press is not read many times
}
