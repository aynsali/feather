// blink.ino — your very first Arduino program 🌱
// The little LED already on the board (pin 13 on an Uno) blinks forever.
// No wiring needed! Just upload and watch.
//
// Try: change 1000 to 200 (faster) or 3000 (slower), upload again.

void setup() {
  // setup() runs ONCE when the board starts.
  pinMode(LED_BUILTIN, OUTPUT);  // the built-in LED is something we control
}

void loop() {
  // loop() runs again and again, forever.
  digitalWrite(LED_BUILTIN, HIGH);  // LED on  (HIGH = 5 volts)
  delay(1000);                      // wait 1000 milliseconds = 1 second
  digitalWrite(LED_BUILTIN, LOW);   // LED off (LOW = 0 volts)
  delay(1000);                      // wait 1 more second, then repeat
}
