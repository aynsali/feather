// dht-sensor.ino — measure temperature and humidity 🌡️
// Sensor: DHT11 (blue) or DHT22 (white). Wiring (3-pin module version):
//   VCC -> 5V,  GND -> GND,  DATA (OUT) -> pin 4
// A bare 4-pin sensor also needs a 10k ohm resistor between DATA and 5V.
//
// Needs the "DHT sensor library" by Adafruit (plus "Adafruit Unified
// Sensor"), preinstalled by a parent — see ../README.md. No internet here.
//
// Try: print a warning when it gets hotter than 30 degrees.

#include <DHT.h>

#define DHT_PIN 4
#define DHT_TYPE DHT11   // change to DHT22 if your sensor is the white one

DHT dht(DHT_PIN, DHT_TYPE);

void setup() {
  Serial.begin(9600);
  dht.begin();
  Serial.println("DHT sensor starting...");
}

void loop() {
  delay(2000);  // this sensor is slow: one reading every 2 seconds

  float humidity = dht.readHumidity();        // percent
  float temperature = dht.readTemperature();  // degrees Celsius

  if (isnan(humidity) || isnan(temperature)) {
    Serial.println("Could not read the sensor — check the wiring!");
    return;  // skip the rest and try again next loop
  }

  Serial.print("Temperature: ");
  Serial.print(temperature);
  Serial.print(" C   Humidity: ");
  Serial.print(humidity);
  Serial.println(" %");
}
