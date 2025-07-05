import argparse
import sys
import math

from patterns import PatternGenerator

parser = argparse.ArgumentParser()

parser.add_argument('-o', help="trace output file", dest='outputFile', default = 'trace.hex')
parser.add_argument('-n', help="number of packets to generate", dest='nPackets', default = 128)
parser.add_argument('--pattern', dest='pattern', default = 'random', choices = ['random', 'local_random', 'all_to_row', 'all_to_col', 'all_to_one', 'bit_rev', 'tornado', 'transpose'])
parser.add_argument('--sigma', dest='sigma', default = 1)
parser.add_argument('--xw', dest='x_w', default = 2)
parser.add_argument('--xy', dest='y_w', default = 2)
parser.add_argument('--dw', dest='d_w', default = 28)
parser.add_argument('-x', dest='x', default = 2)
parser.add_argument('-y', dest='y', default = 2)
parser.add_argument('--x_nodes', dest='x_nodes', default = 4)
parser.add_argument('--y_nodes', dest='y_nodes', default = 4)

args = parser.parse_args()
nPackets = args.nPackets
outFile = args.outputFile
pattern = args.pattern
x_w = args.x_w
y_w = args.y_w
d_w = args.d_w

generator = PatternGenerator(args.x_nodes, args.y_nodes, x_w, y_w)

kwargs = {
    'random': {},
    'local_random': {"x_sigma": args.sigma, "y_sigma": args.sigma },
    'all_to_row': {"row": 0},
    'all_to_col': {"col": 0},
    'all_to_one': {"x_targ": 0, "y_targ": 0},
    'bit_rev': {},
    'tornado': {},
    'transpose': {}
}

generator_function = getattr(generator, pattern)
with open(outFile, 'w') as f:
    
    for i in range(nPackets):
        x, y = generator_function(args.x, args.y, **kwargs[pattern])
        x = int(x)
        y = int(y)
        packet = (x << (y_w+d_w)) | (y << d_w) | i
        width = int(math.ceil((x_w+y_w+d_w)/4))
        f.write(f"{packet:0{width}x}\n")
