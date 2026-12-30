# Real projects — gradual builds (Stage 4, some start earlier)

One folder per project in `~/Code`, copied from
[_template/README.md](_template/README.md). Each project below lists the
hardware it needs, what it teaches, and the stage gate. **Costs:** no
prices are quoted here — prices and availability in Bangladesh vary and
were not verified; treat every parts list as "parent checks current
local price/availability before promising". Prefer buying one shared
starter kit (board, breadboard, wires, resistors, LEDs, buttons) and
reusing parts across projects over per-project kits.

| Project | Stage gate | Hardware needed (beyond starter kit) | Skills learned |
|---|---|---|---|
| Room weather station | 3 → 4 | DHT11/DHT22 sensor; optional small LCD/OLED display | Sensor reading, serial logging, Python reading a log file, averages/min/max |
| Plant monitor | 4 | Capacitive soil-moisture sensor, DHT sensor; optional buzzer | Analog input, calibration (dry vs wet), thresholds, "remind me" logic; no auto-watering pump until a parent approves water+electricity together |
| Parking / distance alarm | 3 | HC-SR04 ultrasonic, buzzer, LEDs | Distance maths, mapping distance → beep rate/colour, `map()` |
| Light-reactive night light | 3 | LDR (light sensor) + resistor, LED strip or bright LED + transistor (parent helps) | Analog input, PWM brightness, hysteresis (no flicker at dusk) |
| Servo pointer / weather dial | 3 → 4 | SG90 servo, cardboard dial | Servo control, mapping a sensor value to an angle, combining two starters |
| Line-following robot car | 4 | Robot chassis + 2 DC motors + wheels, motor driver (e.g. L298N/TB6612 class), battery pack, 2–3 IR line sensors | Motor control, differential steering, sensor feedback loop, power budgeting; parent supervises batteries/motors |
| Reaction-time game | 3 | Button, LEDs, buzzer | Timing with `millis()`, randomness, score keeping, two-player turns |
| Data logger + Python graph | 4 | Any sensor above; optional RTC module | CSV logging over serial into `~/Code`, Python `csv` + simple text/ASCII graph (no extra libs needed) |

## How a project runs

1. Child writes the goal + parts list in the project README (template).
2. Parent approves hardware/cost and preinstalls any new library.
3. Build in small steps: one sensor/actuator working before combining.
4. Finish with "What I learned" in the README — that section is the
   real product; the gadget is the excuse.

## Safety rules that never relax

- Power off (unplug USB) while wiring; double-check 5V/GND before power.
- LEDs always with a resistor; motors/servos bigger than an SG90 get
  their own power supply, never a pin, parent present.
- No mains electricity, no lithium battery experiments, no water pumps
  near the laptop — ever, at any stage.
- The sandbox fence stays: projects talk to the board over serial and
  to files in `~/Code`; no project gets network or home access.
