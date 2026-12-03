<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works
This project is a one button dinosaur runner game run on an 8x2 LED matrix driven with 4x4 multiplexing (you might have to use your imagination a little bit). 
"Cacti" approach the "dinosaur" from the right and a button press is used to make the dinosaur jump over them. The game steps once a second. 

- Jump: A rising edge on the `jump` input moves the player to the upper row for three game ticks. The input goes through a two-flip-flop synchronizer and an edge detector.

- Obstacles: Obstacles are spawned when the right two pixels of the lower row are empty and the two LSB of a 8-bit LFSR (linear feedback shift register) are both 1. The `seed` input determines the initial state of the LFSR on reset, so different seeds give different obstacle patterns. The obstacle row is shifted left once every game tick.

- Game Over: The game is over when an obstacle reaches the dinosaur while the dinosaur is not in the air. The top row lights up, and a press of the jump button resets the game.

- Display: a 2-bit scan counter increments through rows of the multiplexing matrix in a one hot pattern at 1kHz. Each pin of `rows` corresponds to a quadrant of the 2x8 LED matrix. The `columns` displays the various game objects, such as the dinosaur, obstacles, and game over screen. 

## How to test

1. Set up hardware and required external hardware
2. Initialize the reset input as low 
3. Initilaize the seed input with a four bit number of your choosing (except for a seed of 0b1111, which will result in no obstacles spawning!) 
4. Set reset high and observe the game starting
5. Press the button to trigger a jump and observe the second to left most LED (the character) switch from the bottom row to the top row 
6. Intentionally collide the player with an obstacle to observe the game over state
7. Once in the game over state, presss the jump button again to start up the game.
8. Have fun!

## External hardware

- Button with pulldown resistor: this is used as the jump input for the game. A pulldown resistor is used to put the output into a determined state.
- 16 LEDs: These LEDs are used as the main display for the game.
- 16 Resistors: These are used to limit the current used to drive the LEDs
- 16 Transistors: These transistors are used to drive the LEDs from the TinyTapeout GPIOs
- (Optional) Four switches: Used to set the seed more easily, but not necessary
- Extra wires and breadboards to hook everything up together