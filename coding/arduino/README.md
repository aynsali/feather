# Arduino starters (Stage 3)

Real Arduino code, edited in micro, compiled/uploaded with
**arduino-cli** from the sandboxed Code terminal. No Arduino IDE
(Electron — too heavy for this laptop) and no internet: a parent
preinstalls the core and libraries once, then everything works offline.

## The sketches (in order)

| Sketch | Wiring | Teaches |
|---|---|---|
| [blink/](blink/blink.ino) | none — built-in LED | `setup()`/`loop()`, `delay()` |
| [button-led/](button-led/button-led.ino) | LED + 220Ω resistor: pin 8 → resistor → LED long leg, short leg → GND. Button: pin 2 ↔ GND | digital input, `INPUT_PULLUP`, `Serial.println` |
| [ultrasonic-distance/](ultrasonic-distance/ultrasonic-distance.ino) | HC-SR04: VCC→5V, GND→GND, Trig→pin 10, Echo→pin 11 | timing, distance maths, serial monitor |
| [dht-sensor/](dht-sensor/dht-sensor.ino) | DHT module: VCC→5V, GND→GND, DATA→pin 4 (bare sensor: + 10kΩ DATA↔5V) | libraries, floats, error checks |
| [servo-sweep/](servo-sweep/servo-sweep.ino) | SG90: brown→GND, red→5V, orange→pin 9 | servo control, `for` loops |

Safety: unplug USB while wiring; LEDs always with a resistor; one small
SG90 from USB is fine, bigger motors need their own supply + a parent.

## Child flow (inside Code, Stage 3 unlocked, board plugged in first)

```sh
arduino-cli board list                       # find the port, e.g. /dev/ttyACM0
arduino-cli compile --fqbn arduino:avr:uno blink
arduino-cli upload -p /dev/ttyACM0 --fqbn arduino:avr:uno blink
arduino-cli monitor -p /dev/ttyACM0 --config baudrate=9600   # Ctrl+C stops
```

- Sketch path is the **folder** (folder and `.ino` share a name).
- FQBN = board ID: Uno `arduino:avr:uno`, Nano `arduino:avr:nano`
  (old-bootloader clones: `arduino:avr:nano:cpu=atmega328old`),
  Mega `arduino:avr:mega`, ESP32 (only if parent approved that core)
  `esp32:esp32:esp32`.
- Compile works with no board plugged in; upload/monitor need the board,
  and monitor + upload cannot share the port — stop one before the other.
- Serial alternatives (parent-installed): `tio -b 9600 /dev/ttyACM0` or
  `picocom -b 9600 /dev/ttyACM0`.
- Board not appearing? Wrong cable (charge-only cables carry no data),
  board plugged in after Code launched (relaunch Code), or Stage 3 not
  unlocked. `ls /dev/ttyACM* /dev/ttyUSB*` inside Code shows what the
  sandbox was given.

## Parent one-time setup (network, over SSH)

```sh
# 1. arduino-cli itself (Artix/Arch package if available, else official
#    release binary). Verify: arduino-cli version
sudo pacman -S arduino-cli        # or install the binary to /usr/local/bin

# 2. Serial permissions: uucp group + udev rules for known boards
sudo usermod -aG uucp <child-user>
sudo install -o root -g root -m 0644 99-feather-arduino.rules /etc/udev/rules.d/99-feather-arduino.rules
sudo udevadm control --reload-rules && sudo udevadm trigger
# child logs out/in once, replugs the board; check: ls -l /dev/ttyACM* /dev/ttyUSB*
# (expect crw-rw---- root uucp)

# 3. Preinstall core + libraries into the read-only shared dir the
#    launcher points arduino-cli at (fallback: ~/Code/arduino-data/)
sudo install -d -o root -g root -m 0755 /usr/local/share/feather/arduino/{data,user}
sudo env ARDUINO_DIRECTORIES_DATA=/usr/local/share/feather/arduino/data \
         ARDUINO_DIRECTORIES_USER=/usr/local/share/feather/arduino/user \
  arduino-cli core update-index
sudo env ARDUINO_DIRECTORIES_DATA=/usr/local/share/feather/arduino/data \
         ARDUINO_DIRECTORIES_USER=/usr/local/share/feather/arduino/user \
  arduino-cli core install arduino:avr
sudo env ARDUINO_DIRECTORIES_DATA=/usr/local/share/feather/arduino/data \
         ARDUINO_DIRECTORIES_USER=/usr/local/share/feather/arduino/user \
  arduino-cli lib install "DHT sensor library" "Adafruit Unified Sensor"
# (Servo is bundled with the AVR core. Add the ESP32 core only for an
#  approved ESP32 board — it is a large download and slower to compile.)

# 4. Offline docs/examples + starters into the child's folder
cp -r arduino ~/Code/arduino    # as the child user; sketches + this README
# also copy the AVR core's bundled examples next to them, e.g. from
# /usr/local/share/feather/arduino/data/packages/arduino/hardware/avr/*/libraries/*/examples
# into ~/Code/arduino/examples/ so the child can read them offline.

# 5. Unlock Stage 3 (agent/dashboard normally does this)
sudo install -d -o root -g root -m 0755 /etc/feather
sudo install -o root -g root -m 0644 /dev/null /etc/feather/code-arduino-approved
# and add --arduino to the Code desktop entry's Exec line.
# Revoke: sudo rm /etc/feather/code-arduino-approved (and drop --arduino).
```

Notes: `directories.data` holds cores/indexes, `directories.user` is
the sketchbook whose `libraries/` subdir holds Library Manager installs
(Arduino CLI configuration docs, cited in ../README.md). Keeping both
under `/usr/local/share/feather/arduino/` makes them read-only inside
the sandbox via the existing `/usr` bind — the child can compile and
upload but cannot modify the toolchain. New library needed later?
Same flow as Python packages: child asks (`please-install.txt`),
parent installs, child uses it next session.
