# Project 1: Tinkercad Visual Wiring Skeleton

Open [`project1_tinkercad_skeleton.png`](file:///C:/Users/HP/Downloads/project1_tinkercad_skeleton.png) side-by-side in Windows Photos to zoom in cleanly while dragging wires inside Tinkercad.

![Project 1 Tinkercad Wiring Skeleton](C:/Users/HP/.gemini/antigravity-cli/brain/6584e820-d349-4c1e-8375-8bf611d2232a/project1_tinkercad_skeleton.png)

---

## 4-Step Build Order in Tinkercad

1. **Wire the Breadboard Power Rails First:**
   - Connect Arduino `5V` -> breadboard red `+` rail.
   - Connect Arduino `GND` -> breadboard blue/black `-` rail.
   - (If components straddle both halves of the breadboard, jumper top `+` to bottom `+` and top `-` to bottom `-`.)
2. **Place and Wire the 10k Potentiometer + 16x2 LCD (Left to Right):**
   - Potentiometer outer legs -> `+` (`5V`) and `-` (`GND`); middle wiper -> LCD Pin 3 (`V0`).
   - LCD `GND (1)` -> `-` rail, `VCC (2)` -> `+` rail, `RW (5)` -> `-` rail.
   - LCD `RS (4)` -> `D12`, `E (6)` -> `D11`.
   - Leave `DB0..DB3 (7..10)` empty.
   - LCD `DB4 (11)` -> `D5`, `DB5 (12)` -> `D4`, `DB6 (13)` -> `D3`, `DB7 (14)` -> `D2`.
   - LCD `LED+ (15)` -> `220 Ohm` resistor -> `+` rail; LCD `LED- (16)` -> `-` rail.
3. **Wire Entry (`D8`) and Exit (`D9`) Push Buttons:**
   - Place each button straddling the breadboard center gap.
   - Left leg -> red wire to `+` rail (`+5V`).
   - Right leg -> two wires from the same vertical breadboard column: one orange/amber wire to `D8` (Entry) or `D9` (Exit), and one `10 kOhm` resistor to `-` rail (`GND`).
4. **Wire Green (`D10`) and Red (`D13`) Status LEDs:**
   - Long bent leg (`+` Anode) -> `220 Ohm` resistor -> `D10` (Green) or `D13` (Red).
   - Short straight leg (`-` Cathode) -> black wire to `-` rail (`GND`).
   - Paste [`smart_occupancy.ino`](file:///C:/Users/HP/Programming_C_Summative/Project1_Smart_Occupancy/smart_occupancy.ino) into Tinkercad Code (Blocks -> Text), open Serial Monitor (`9600` baud), and click **Start Simulation**.
