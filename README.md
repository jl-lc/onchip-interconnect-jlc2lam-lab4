## Lab 4: Design a token bucket regulator and a simple client
Deadline: July 19th 2025

## Getting Started
First, clone the git repository onto your home directory on the ECE lab server.

```zsh
mkdir -p $HOME/ece493t34-s25_onchip-interconnect/labs
cd $HOME/ece493t34-s25_onchip-interconnect/labs
git clone ist-git@git.uwaterloo.ca:ece493t34-s25_onchip-interconnect/labs/jlc2lam-lab4.git
cd jlc2lam-lab4
```

## Lab Objectives

The goal of this lab is to design (1) a statistical traffic packet generator (in Python), (2) a token bucket regulator (in Verilog), along with (3) a simple client to interact with this regulator and NoC interface (in Verilog).  Typically, there is a regulator per flow, however, in this lab, there will be a single regulator per client.

### Traffic Pattern Generation
The traffic generator creates packets obeying a pattern. A pattern captures the destination addresses of packets from each source in the network. Common workloads like matrix multiplication, graph analytics, etc will map to certain well-understood patterns. However, in general, an application may either be a combination of patterns, or just unstructured random. By testing our network under various patterns we can evaluate some worst-case behaviors and make predictions about how the network will behave under varying conditions. You must take care not to predict network resource cost by just looking at these synthetic workloads and eventually (not in this lab) use real workloads.

You will generate packets to simulate a few curated traffic patterns, defined in `patterns.py`.

`patterns.py` contains the following methods that must be filled in. These functions takes arguments `x` and `y`, referring to source x and source y, and should return the destination x and destination y. This assumes the network topology is a 2D torus or mesh such that each client has two co-ordinates.

1. `random($x_{src}$, $y_{src})`: Return a random destination that is uniformly distributed i.e. each destination in a $n\times n$ grid is equally likely. $x \sim Uniform(0, n), y \sim Uniform(0, n)$.
2. `local_random($x_{src}$, $y_{src}, $x_{sigma}$, $y_{sigma}$)`: Return a random destination such that the destination coordinates has following distribution $x \sim Normal(x_{src}, x_{\sigma}), y \sim Normal(y_{src}, y_{\sigma})$.
3. `all_to_row($x_{src}$, $y_{src}, $row$)`: Packets should be sent to the PE at row `row` in the same column as the source. $y_{dest}=row, x_{dest}=x_{src}$.
4. `all_to_row($x_{src}$, $y_{src}, $row$)`: Packets should be sent to the PE at col `col` in the same row as the source. $x_{dest}=col, y_{dest}=y_{src}$.
5. `all_to_one($x_{src}$, $y_{src}, $x_{targ}$, $y_{targ}$)`: All packets should be sent to destination `x_targ, y_targ`. $y_{dest}=y_{targ}, x_{dest}=x_{targ}$.
6. `bitrev($x_{src}$, $y_{src})`: Destination x and y are the bit reversal of the source x and source y. $y_{dest}=reverse(x_{src}), x_{dest}=reverse(x_{src})$.
7. `tornado($x_{src}$, $y_{src})`: Destination according to tornado pattern. Here $x_{dest}=[(x_{src}+(n/2-1)) \mod n, y_{dest}=(y_{src}+(n/2-1)) \mod n]$
8. `transpose($x_{src}$, $y_{src}$)`: Destination according to transpose pattern where x and y are swapped i.e. $y_{dest}$=$x_{src}$, $x_{dest}$=$y_{src}$.

Reference: https://github.com/abadp/tpzsimul/wiki/TrafficPatterns

For Python implementation, `x_w` - width in bits of x address, `y_w` - width in bits of y address, `x_nodes` - number of switches in X direction `(X_MAX+1)`, and `y_nodes` - number of switches in Y direction `(Y_MAX+1)` are available through `self.x_w`, `self.y_w`, `self.x_nodes`, and `self.y_nodes`.

### Token Bucket Regulator:
A token bucket regulator is used to control the rate at which packets are injected into the network. It has two parameters `SIGMA` $\sigma$ and `RATE` $\rho$, and works as follows:
1. Tokens are added to the bucket at a rate of 1 token every `RATE` cycles
2. Tokens accumulate in the bucket, up to the capactiy `SIGMA`. Additional tokens are discarded
3. When data is transmitted, a token should be "consumed" from the token bucket. Data should only be transmitted when a token is available and NoC is ready to accept packets. You can assume that the client hardware datapath is always willing to send packets and the only thing keeping it from sending packets in the regulator and the NoC.

`token_bucket.sv`
Inputs:
1. `consume`: 1 bit, indicating that a token was consumed by the client logic to send a packet over the network. This signal is used to decrement the count of tokens available in the regulator.

Outputs:
1. `token_available`: 1 bit, high there is a token available. This is an output from the regulator telling the client whether there is a token available in the token bucket. Client can only send packets if a token is available, and the network is ready.

### Client:
The client should use the token bucket regulator to determine when it is able to send a packet. The packets to send are provided as a variable `packets` which are ready from a file containing the list of packets.  Packets must be sent in order from `0` to `N_PACKETS-1` inclusive where `N_PACKETS` is the total number of packets to send.

Inputs:
1. `i_ack`: 1 bit, indicating that packet was accepted by the NoC.
2. `o_v`: 1 bit, indicating that the output link has data (unused)
3. `o_x`: X_W bits, x destination address of packet on output link (unused)
4. `o_y`: Y_W bits, y destination address of packet on output link (unused)
5. `o_data`: D_W bits, data of packet on output link (unused)

Outputs:
1. `i_v`: 1 bit output, indicating that PE wants to send a packet
2. `i_x`: X_W bit output, x destination address of the packet
3. `i_y`: Y_W bit output, y destination address of the packet
4. `i_data`: D_W bit output, packet data


## Testing


To test and debug the pattern generator:
```zsh
$ pytest pattern_gen
```

To test and debug the traffic regulator:
```zsh
$ make TEST=token_bucket DATA_FILE=delay_simple.hex VCD=1
```

To test and debug the client:
```zsh
$ make TEST=client DATA_FILE=delay_simple.hex VCD=1
```


## Submission

Finally, to run all tests and view your final grade, run `./grade.sh`. The grade
will be calculated and stored in `grade.csv`. The grade you see will be the
autograder output as well.

To submit your code please run the following.
```zsh
$ git commit -a -m 'the content of this message does not matter'
$ git push origin master
```
