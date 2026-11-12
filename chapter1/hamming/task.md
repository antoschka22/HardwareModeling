
# Hamming(7,4) Code

**Points:** 1 `|` **Keywords**: behavioral modeling, concurrent statements, exhaustive testing

[[_TOC_]]

Your task is to implement a Hamming(7,4) encoder and decoder in two different modeling styles, and to verify both with a single testbench that simulates a noisy transmission channel.



## Background

When data is transmitted over a noisy channel or stored in memory, individual bits may flip.
[Hamming codes](https://en.wikipedia.org/wiki/Hamming(7,4)) add redundant *parity bits* to the data such that a single flipped bit can not only be detected, but also be **corrected**.
The Hamming(7,4) code encodes 4 data bits into a 7-bit *codeword*.

The bits of a codeword are numbered from 1 to 7.
The parity bits are located at the positions that are powers of 2, the data bits fill the remaining positions:

| Position | 1     | 2     | 3         | 4     | 5         | 6         | 7         |
|----------|-------|-------|-----------|-------|-----------|-----------|-----------|
| Content  | `p1`  | `p2`  | `data(0)` | `p4`  | `data(1)` | `data(2)` | `data(3)` |

Each parity bit `pX` covers all positions whose binary representation has the bit with value `X` set, and is chosen such that the number of ones among its covered positions is even (*even parity*):

| Parity bit | Covered positions |
|------------|-------------------|
| `p1`       | 1, 3, 5, 7        |
| `p2`       | 2, 3, 6, 7        |
| `p4`       | 4, 5, 6, 7        |

To decode a (possibly corrupted) codeword, the decoder recomputes the parity of each of the three groups.
The three results form the *syndrome* `s4 s2 s1`, where `s1` is the parity of the positions covered by `p1` and so on.
If no bit was flipped, the syndrome is `000`.
Otherwise, interpreted as an unsigned number, the syndrome is exactly the **position** of the flipped bit, which hence can be corrected by flipping it back.




## Description

Implement the encoder in the architecture `arch` in [hamming_enc.vhd](src/hamming_enc.vhd) and the decoder in the architecture `arch` in [hamming_dec.vhd](src/hamming_dec.vhd) (do not rename the architectures).
Both components are also declared in the package [`hamming_pkg`](src/hamming_pkg.vhd).

The **encoder** computes the codeword `code` for the input `data` as described above.
Note that the index range of `code` is `1 to 7`, i.e., `code(i)` is the bit at position `i`.


```vhdl
entity hamming_enc is
	port (
		data : in  std_ulogic_vector(3 downto 0);
		code : out std_ulogic_vector(1 to 7)
	);
end entity;
```


The **decoder** receives a (possibly corrupted) codeword `code`.
It outputs the syndrome at `err_pos` (`"000"` if no error occurred, otherwise the position of the flipped bit), and the four data bits of the **corrected** codeword at `data`.
Note that an error in a parity bit (position 1, 2 or 4) does not affect the data bits, but must nevertheless be reported at `err_pos`.


```vhdl
entity hamming_dec is
	port (
		code    : in  std_ulogic_vector(1 to 7);
		data    : out std_ulogic_vector(3 downto 0);
		err_pos : out std_ulogic_vector(2 downto 0)
	);
end entity;
```


The two units must be described in different **modeling styles**:

- The encoder must be modeled **behaviorally**, i.e., `code` must be computed in a process (no concurrent signal assignments).
  Think about how the parity rule for each parity bit `pX` can be expressed with loops, instead of writing down each parity equation by hand.
- The decoder must be modeled using **concurrent statements only**, i.e., it must not contain any process.
  Think about how you can flip the erroneous bit using a concurrent signal assignment (i.e., without making use of the control flow structures available in behavioral modeling).




## Testbench

Implement a single testbench for both units in [hamming_tb.vhd](tb/hamming_tb.vhd).
It already contains an instance of the encoder (the *sender*) and of the decoder (the *receiver*).
Do **not** change these instances.
Note that the encoder's output `code_tx` is not connected to the decoder's input `code_rx`.
Instead, your testbench plays the role of the noisy **transmission channel** between them: it passes the codeword on, possibly with a flipped bit.

Your testbench must

- apply every possible data word to the encoder and check that the resulting codeword is correct,
- transmit each of these codewords to the decoder without any error, as well as with every possible single-bit error, and check that the decoder outputs the original data word and the correct error position.

Determine the expected values on your own, i.e., do not use one unit to check the other.
In particular, do not assume that the encoder is correct just because the decoder recovers the original data word.
Why would such a *round-trip* test alone be insufficient to detect all bugs? You might want to think about it.


**Requirements**:

- Apply each input value for a non-zero amount of time (e.g., `wait for 10 ns;`) before checking the outputs.
- Report every mismatch with an assertion of severity `error`, and do not terminate the testbench early when you detect an error.
- Your testbench must not report any errors (or warnings) for a correct encoder and decoder.

After the submission, we will simulate your testbench with our correct encoder and decoder, and with a set of faulty encoders and decoders (each paired with a correct partner).
Your testbench must pass for the correct units and report at least one error for every faulty one.
Furthermore, we will check that it applies all possible inputs to both units.
Note that we will also test your encoder and decoder with our own testbench.



## Deliverables

- **Implement**: [`hamming_dec.vhd`](src/hamming_dec.vhd)

- **Implement**: [`hamming_enc.vhd`](src/hamming_enc.vhd)

- **Implement**: [`hamming_tb.vhd`](tb/hamming_tb.vhd)


[Return to main page](../../README.md)