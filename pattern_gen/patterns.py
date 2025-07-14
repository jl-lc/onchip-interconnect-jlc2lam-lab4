# Patterns to implement
import random
import math

random.seed(10)

class PatternGenerator:
    #x_nodes and y_nodes is x_max + 1, y_max + 1
    def __init__(self, x_nodes, y_nodes, x_w, y_w):
        self.x_nodes = x_nodes
        self.y_nodes = y_nodes

        self.x_w = x_w
        self.y_w = y_w

    # TODO: add all packet generation methods

    def random(self, x, y):
        x_dest = random.randint(0, self.x_nodes - 1)
        y_dest = random.randint(0, self.y_nodes - 1)
        return x_dest, y_dest

    def local_random(self, x, y, x_sigma, y_sigma):
        # Generate a random destination from a normal distribution
        x_dest_float = random.normalvariate(x, x_sigma)
        y_dest_float = random.normalvariate(y, y_sigma)

        # Round to the nearest integer and use modulo to wrap around the grid (torus)
        x_dest = int(round(x_dest_float)) % self.x_nodes
        y_dest = int(round(y_dest_float)) % self.y_nodes
        
        return x_dest, y_dest

    def all_to_row(self, x, y, row):
        x_dest = x 
        y_dest = row
        return x_dest, y_dest

    def all_to_col(self, x, y, col):
        x_dest = col
        y_dest = y
        return x_dest, y_dest

    def all_to_one(self, x, y, x_targ, y_targ):
        return x_targ, y_targ

    def bit_rev(self, x, y):
        # Reverse bits for x
        x_binary_str = bin(x)[2:].zfill(self.x_w)
        x_reversed_binary_str = x_binary_str[::-1]
        x_dest = int(x_reversed_binary_str, 2)

        # Reverse bits for y
        y_binary_str = bin(y)[2:].zfill(self.y_w)
        y_reversed_binary_str = y_binary_str[::-1]
        y_dest = int(y_reversed_binary_str, 2)
        
        return x_dest, y_dest

    def tornado(self, x, y):
        # The formula is applied separately for each dimension.
        # math.floor is used to handle the n/2 part correctly.
        x_shift = math.floor(self.x_nodes / 2) - 1
        y_shift = math.floor(self.y_nodes / 2) - 1
        
        x_dest = (x + x_shift) % self.x_nodes
        y_dest = (y + y_shift) % self.y_nodes

        return x_dest, y_dest

    def transpose(self, x, y):
        x_dest = y
        y_dest = x
        return x_dest, y_dest

